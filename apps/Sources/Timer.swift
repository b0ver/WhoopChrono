import SwiftUI
import AVFoundation
struct Frame: Codable {
    let boot,id,rev,running,ready,error,elapsed,count,mode,limit,seq,heap,gaps:Int
    let profile,raced,analog,hd:[Int]
    let results:[[Int]]
    var samples:[[Int]]
    var head:Int?
    var blocks:[Packet]?
    struct Packet: Codable {
        let rows:[[Int]]
        init(from decoder:Decoder)throws{
            var c=try decoder.unkeyedContainer()
            var t=try c.decode(Int.self)
            let id=try c.decode(Int.self),rev=try c.decode(Int.self),freq=try c.decode(Int.self)
            let text=try c.decode(String.self)
            guard text.count%8==0 && text.count<=6144 else{throw URLError(.cannotParseResponse)}
            var a=[[Int]](),word=0
            for (index,b) in text.utf8.enumerated(){
                let digit:Int
                switch b{case 48...57:digit=Int(b)-48
                case 97...102:digit=Int(b)-87
                default:throw URLError(.cannotParseResponse)}
                word=word*16+digit
                if index%8==7{
                    t=(t+(word>>21)) & 0xffffffff
                    a.append([t,(word>>8)&4095,word&255,(word>>20)&1,id,rev,freq])
                    word=0
                }
            }
            rows=a
        }
    }
    var key:String { "\(boot)-\(id)" }
    var laps:[Int] { results.filter{$0[0]>0}.map{$0[2]} }
    func best(_ n:Int)->String {
        let a=laps
        guard a.count>=n else{return "—"}
        return seconds((0...a.count-n).map{a[$0..<$0+n].reduce(0,+)}.min()!)
    }
    var csv:String {
        "boot,race,mode,seq,elapsed_ms,duration_ms\n"+results.map{ ([boot,id,mode]+$0).map(String.init).joined(separator:",") }.joined(separator:"\n")
    }
}
func seconds(_ n:Int)->String{String(format:"%.3f",Double(n)/1000)}
var englishUI:Bool {UserDefaults.standard.bool(forKey:"english")}
func L(_ ru:String,_ en:String)->String {englishUI ? en:ru}
var formats:[String]{[L("Тренировка","Practice"),L("Лучший круг","Time trial"),"RaceGOW",L("Число кругов","Fixed laps"),L("По времени","Timed")]}
let lime=Color(red:0.78,green:0.97,blue:0.38)
struct Record: Codable,Identifiable {
    let date:Date
    let race:Frame
    var id:String{race.key}
}
@MainActor final class TimerModel: ObservableObject {
    @Published var frame:Frame?
    @Published var online=false; @Published var busy=false; @Published var voice=false
    @Published var note=""
    @Published var history:[Record]=(try? JSONDecoder().decode([Record].self,from:UserDefaults.standard.data(forKey:"history") ?? Data())) ?? []
    @Published var mode=0; @Published var limit=5; @Published var profile=[5658,163,154,13000,0]
    @Published var trace=[[Int]]()
    @Published var missed=0
    @Published var backlog=0
    var received=0,retries=0
    var logged=Date.distantPast
    var seen=Date.distantPast
    let base="http://plt.local/api/"
    let speech=AVSpeechSynthesizer()
    let session=URLSession(configuration:.ephemeral)
    func speak(_ text:String){
        guard voice else{return}
        let u=AVSpeechUtterance(string:text)
        u.voice=AVSpeechSynthesisVoice(language:englishUI ? "en-US":"ru-RU")
        speech.speak(u)
    }
    func poll() async {
        while !Task.isCancelled {
            do {
                let req=URLRequest(url:URL(string:base+"state?packed=1&boot=\(frame?.boot ?? 0)&since=\(frame?.seq ?? 0)")!,cachePolicy:.reloadIgnoringLocalCacheData,timeoutInterval:5)
                let (data,_)=try await session.data(for:req)
                var f=try JSONDecoder().decode(Frame.self,from:data)
                try Task.checkCancellation()
                if let packets=f.blocks{
                    f.samples=packets.flatMap{$0.rows}
                    f.blocks=nil
                }
                guard f.profile.count==5 && f.analog.count==5 && f.hd.count==5 && formats.indices.contains(f.mode) && f.results.allSatisfy({$0.count==3}) && f.samples.allSatisfy({$0.count>=4}) else{throw URLError(.cannotParseResponse)}
                if let old=frame,old.boot==f.boot{
                    let delta=f.seq-old.seq-f.samples.count
                    guard delta>=0 else{throw URLError(.cannotParseResponse)}
                    missed+=delta
                }else{missed=0;received=0;retries=0}
                backlog=max(0,(f.head ?? f.seq)-f.seq)
                received+=f.samples.count
                if Date().timeIntervalSince(logged)>3{
                    UserDefaults.standard.set([f.boot,f.seq,received,missed,backlog,retries],forKey:"streamStats")
                    logged=Date()
                }
                if frame?.boot != f.boot || frame?.rev != f.rev {profile=f.profile;trace=[]}
                if frame?.key != f.key && f.running==1 {mode=f.mode;limit=max(1,f.limit);speak(L("Старт","Start"))}
                if online,let old=frame,old.key==f.key,old.count<f.count,let lap=f.laps.last{speak(L("Круг \(f.count-1). ","Lap \(f.count-1). ")+seconds(lap).replacingOccurrences(of:".",with:englishUI ? ".":","))}
                trace=Array((trace+f.samples).suffix(1500));f.samples=[]
                if f.running==0 && f.id>0 && !history.contains(where:{$0.id==f.key}){
                    history=Array(([Record(date:Date(),race:f)]+history).prefix(100))
                    UserDefaults.standard.set(try JSONEncoder().encode(history),forKey:"history")
                    if frame?.running==1{speak(L("Финиш","Finish"))}
                }
                seen=Date();frame=f;online=true
            } catch {if Task.isCancelled{return};retries+=1;online=false}
            try? await Task.sleep(for:.milliseconds(online && backlog>0 ? 5:240))
        }
    }
    func command(_ cmd:Int,expected:String?=nil) async {
        guard let f=frame,online,!busy,Date().timeIntervalSince(seen)<3,expected==nil || expected==f.key else{return}
        busy=true;defer{busy=false}
        let a=[f.boot,f.id,f.rev,cmd]+(cmd==3 ? profile:f.profile)+[mode,mode<3 ? 0:limit]
        var r=URLRequest(url:URL(string:base+"control")!,timeoutInterval:4)
        r.httpMethod="POST"
        r.setValue(String(data:try! JSONEncoder().encode(a),encoding:.utf8),forHTTPHeaderField:"X-FPVZ")
        do{
            note=L("Проверяю выполнение…","Waiting for confirmation…")
            let (_,response)=try await session.data(for:r)
            guard (response as? HTTPURLResponse)?.statusCode==202 else{throw URLError(.badServerResponse)}
            for _ in 0..<45{
                try await Task.sleep(for:.milliseconds(200))
                guard let n=frame,n.boot==f.boot else{break}
                if cmd==1 ? n.id==f.id+1 : cmd==2 ? n.id==f.id && n.running==0 : n.rev==f.rev+1 && n.profile==profile{
                    note=cmd==3 ? L("Профиль сохранен","Profile saved"):"";return
                }
            }
        }catch{
            for _ in 0..<24 {
                try? await Task.sleep(for:.milliseconds(250))
                guard let n=frame,n.boot==f.boot else{break}
                if cmd==1 ? n.id==f.id+1 : cmd==2 ? n.id==f.id && n.running==0 : n.rev==f.rev+1 && n.profile==profile{
                    note="";return
                }
            }
        }
        note=L("Команда не подтверждена. Проверь связь и настройки.","Command unconfirmed. Check connection and settings.")
    }
}
