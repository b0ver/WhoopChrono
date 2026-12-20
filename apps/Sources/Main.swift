import SwiftUI
@main struct Zasechka:App {
    var body:some Scene{
        WindowGroup{
            MainView()
                .preferredColorScheme(.dark)
                .tint(lime)
                #if os(macOS)
                .frame(minWidth:510,minHeight:610)
                #endif
        }
        #if os(macOS)
        .defaultSize(width:680,height:810)
        #endif
    }
}
extension View{
    func panel()->some View { self.padding().frame(maxWidth:.infinity,alignment:.leading).background(Color.white.opacity(0.05),in:RoundedRectangle(cornerRadius:18)) }
}
struct MainView: View {
    @StateObject var m=TimerModel()
    @State var tab=0; @State var stopping=false
    @AppStorage("english") var english=false
    @State var stopKey=""
    @Environment(\.scenePhase) var phase
    var body:some View{
        VStack(spacing:14){
            HStack{
                (Text("Whoop").foregroundColor(lime)+Text("Chrono")).font(.title2.bold())
                Spacer()
                Button(english ? "RU":"EN"){english.toggle();m.note=""}.buttonStyle(.borderless)
                Text(m.online ? L("● На связи","● Online"):L("○ Нет связи","○ Offline")).foregroundStyle(m.online ? lime:.orange).font(.subheadline)
            }
            Picker("",selection:$tab){
                Text(L("Заезд","Race")).tag(0);Text(L("Сигнал","Signal")).tag(1);Text(L("История","History")).tag(2)
            }.pickerStyle(.segmented).labelsHidden()
            if !m.online {Text(L("Wi-Fi  ·  plt.local\nПроверь доступ к локальной сети и питание таймера.","Wi-Fi  ·  plt.local\nCheck local network access and timer power.")).font(.callout).foregroundStyle(.secondary)}
            if !m.note.isEmpty{Text(m.note).font(.caption).foregroundStyle(.orange)}
            ScrollView{
                VStack(spacing:14){
                    if tab==2{archive}
                    else if let f=m.frame{
                        if tab==0 {race(f)}else{settings(f)}
                        signal(f)
                        if tab==0{results(f)}
                    }else{ProgressView().padding()}
                }
            }
        }
        .padding().background(Color(red:0.045,green:0.06,blue:0.08).ignoresSafeArea())
        .task(id:phase == .background){if phase != .background{await m.poll()}else{m.online=false}}
        .confirmationDialog(L("Завершить заезд?","Finish race?"),isPresented:$stopping,titleVisibility:.visible){
            Button(L("Финиш","Finish"),role:.destructive){Task{await m.command(2,expected:stopKey)}}
            Button(L("Продолжить","Continue"),role:.cancel){}
        }
    }
    func stat(_ title:String,_ value:String)->some View{
        VStack(alignment:.leading){Text(title).font(.caption).foregroundStyle(.secondary);Text(value).font(.headline.monospacedDigit())}.frame(maxWidth:.infinity,alignment:.leading)
    }
    func race(_ f:Frame)->some View{
        VStack(alignment:.leading,spacing:14){
            HStack{Text(f.running==1 ? (f.count==0 ? L("До первого прохода","Waiting for first pass"):L("На дистанции","Racing")):(f.id==0 ? L("Готов к старту","Ready"):L("Финиш","Finish")));Spacer();Text("\(f.profile[4]==1 ? "HDZero":"Analog") · \(String(f.profile[0])) MHz")}.font(.caption).foregroundStyle(.secondary)
            TimelineView(.periodic(from:.now,by:0.1)){ctx in
                let extra=f.running==1 && m.online ? max(0,Int(ctx.date.timeIntervalSince(m.seen)*1000)):0
                let t=f.elapsed+extra
                Text(String(format:"%02d:%02d.%03d",t/60000,t/1000%60,t%1000)).font(.system(size:62,weight:.bold,design:.rounded)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.48)
            }
            HStack{stat(L("Круги","Laps"),String(max(0,f.count-1)));stat(L("Последний","Last"),f.laps.last.map(seconds) ?? "—");stat(L("Лучший","Best"),f.best(1))}
            Button{
                if f.running==1{stopKey=f.key;stopping=true}else{Task{await m.command(1)}}
            }label:{Text(f.running==1 ? L("Завершить","Finish"):L("Старт","Start")).bold().foregroundStyle(.black).frame(maxWidth:.infinity).padding(.vertical,7)}
                .buttonStyle(.borderedProminent).tint(f.running==1 ? .orange:lime).controlSize(.large).disabled(!m.online || m.busy || f.ready==0)
            Picker(L("Формат","Format"),selection:$m.mode){ForEach(formats.indices,id:\.self){Text(formats[$0]).tag($0)}}.disabled(f.running==1 || m.busy)
                .onChange(of:m.mode){_,v in if f.running==0{m.limit=v==4 ? 60:5}}
            if m.mode>=3{Stepper("\(m.limit) \(m.mode==3 ? L("кр.","laps"):L("с","s"))",value:$m.limit,in:1...(m.mode==3 ? 127:7200)).disabled(f.running==1)}
            Toggle(L("Голос","Voice"),isOn:$m.voice).toggleStyle(.switch).onChange(of:m.voice){_,_ in m.speak(L("Готов","Ready"))}
        }.panel()
    }
    func results(_ f:Frame)->some View{
        VStack(alignment:.leading,spacing:10){
            HStack{Text(L("Отсечки","Crossings")).bold();Spacer();ShareLink(item:f.csv){Label("CSV",systemImage:"square.and.arrow.up")}}
            Text(L("2 подряд  \(f.best(2))     3 подряд  \(f.best(3))","Best 2  \(f.best(2))     Best 3  \(f.best(3))")).font(.subheadline).foregroundStyle(.secondary)
            if f.count==0{Text(L("Первый проход запускает отсчет кругов.","The first pass starts lap timing.")).font(.caption)}
            if f.count>128{Text(L("Последние 128 отсечек","Last 128 crossings")).foregroundStyle(.orange)}
            ForEach(f.results.indices.reversed().map{$0},id:\.self){i in
                let r=f.results[i]
                HStack{Text(r[0]==0 ? "Hole Shot":L("Круг \(r[0])","Lap \(r[0])"));Spacer();Text(seconds(r[2])+L(" с"," s")).monospacedDigit()};Divider()
            }
        }.panel()
    }
    func settings(_ f:Frame)->some View{
        VStack(alignment:.leading,spacing:16){
            Picker(L("Профиль","Profile"),selection:$m.profile[4]){Text("Analog").tag(0);Text("HDZero").tag(1)}.pickerStyle(.segmented)
            .onChange(of:m.profile[4]){_,v in let p=v==1 ? f.hd:f.analog;if p[0]>0{m.profile=p}}
            HStack{Text(L("Частота, МГц","Frequency, MHz"));TextField(L("МГц","MHz"),value:$m.profile[0],format:.number.grouping(.never)).textFieldStyle(.roundedBorder).frame(width:94)}
            HStack{ForEach([5658,5695,5732,5769,5806,5843,5880,5917].indices,id:\.self){i in
                Button("R\(i+1)"){m.profile[0]=5658+37*i}.buttonStyle(.plain).foregroundStyle(lime).frame(maxWidth:.infinity)
            }}
            ForEach([1,2],id:\.self){i in
                Text((i==1 ? L("Вход ","Enter "):L("Выход ","Exit "))+String(m.profile[i]))
                Slider(value:Binding(get:{Double(m.profile[i])},set:{m.profile[i]=Int($0)}),in:1...255,step:1)
            }
            Stepper(L("Минимум ","Minimum ")+seconds(m.profile[3])+L(" с"," s"),value:$m.profile[3],in:100...25500,step:100)
            HStack{
                Button(L("Применить","Apply")){Task{await m.command(3)}}.buttonStyle(.borderedProminent).disabled(m.profile[1]<=m.profile[2] || !(5645...5945).contains(m.profile[0]))
                Button(L("Сбросить пробу","Reset")){m.profile=f.profile}
            }
            Text(L("Настройки меняются только вне заезда.","Settings are locked during a race.")).font(.caption)
        }.panel().disabled(!m.online || f.running==1 || m.busy)
    }
    func signal(_ f:Frame)->some View{
        VStack(alignment:.leading,spacing:10){
            HStack{Text("RSSI").bold();Spacer();Text(m.online ? String(m.trace.last?[2] ?? 0):"—").foregroundStyle(.cyan)}
            Canvas{ctx,size in
                let t=m.trace.last?[0] ?? 0
                func y(_ v:Int)->CGFloat{size.height*(1-CGFloat(v)/255)}
                for i in [1,2]{
                    let h=y((tab==1 ? m.profile:f.profile)[i])
                    var p=Path();p.move(to:.init(x:0,y:h));p.addLine(to:.init(x:size.width,y:h))
                    ctx.stroke(p,with:.color(i==1 ? lime:.orange))
                }
                var p=Path(),last = -100
                for a in m.trace where a[3]==1{
                    let point=CGPoint(x:size.width*(1-CGFloat(t-a[0])/15000),y:y(a[2]))
                    if a[0]-last>30 || a[0]<last{p.move(to:point)}else{p.addLine(to:point)}
                    last=a[0]
                }
                ctx.stroke(p,with:.color(.cyan),lineWidth:1.5)
            }.frame(height:120)
            Text(L("≈100 Гц · Пропущено \(m.missed) · Осталось получить \(m.backlog)","≈100 Hz · Missing \(m.missed) · Queued \(m.backlog)")).font(.caption).foregroundStyle(m.missed>0 ? Color.orange:Color.secondary)
            Text(L("15 с · На плате \(f.profile[1]) / \(f.profile[2]) · Минимум ","15 s · Device \(f.profile[1]) / \(f.profile[2]) · Min ")+seconds(f.profile[3])+L(" с"," s")).font(.caption).foregroundStyle(.secondary)
        }.panel()
    }
    var archive:some View{
        VStack(alignment:.leading){
            if m.history.isEmpty{Text(L("Здесь появятся завершенные заезды.","Completed races will appear here."))}
            ForEach(m.history){item in
                Text(formats[item.race.mode]+" · "+item.date.formatted()).font(.headline)
                results(item.race)
            }
        }
    }
}
