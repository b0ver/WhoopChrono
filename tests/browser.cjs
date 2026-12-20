const {chromium}=require('playwright'),assert=require('node:assert/strict'),fs=require('fs');
(async()=>{
const b=await chromium.launch({channel:'chrome'});try{
for(let en of [false,true])for(let width of [320,390,1280]){
const p=await b.newPage({viewport:{width,height:width===320?568:850},acceptDownloads:true});
let errors=[],offline=false;
p.on('pageerror',e=>errors.push(String(e)));
let v={version:1,boot:55,id:0,rev:0,running:0,ready:1,error:0,elapsed:0,count:0,mode:0,limit:0,heap:150000,gaps:0,start:0,profile:[5658,163,154,13000,0],raced:[0,0,0,0,0],results:[],seq:0,samples:[]};
await p.route('http://fpvz.test/**',async r=>{
 let req=r.request(),url=new URL(req.url());
 if(url.pathname==='/')return r.fulfill({contentType:'text/html; charset=utf-8',body:fs.readFileSync(en?'webui/en.html':'webui/index.html')});
 if(offline)return r.abort();
 if(url.pathname==='/api/control'){
 let [boot,id,rev,cmd,...cfg]=JSON.parse(req.headers()['x-fpvz']);assert.equal(boot,55);assert.equal(id,v.id);assert.equal(rev,v.rev);
 if(cmd===1){v.running=1;v.id++;v.raced=v.profile;v.mode=cfg[5];v.limit=cfg[6]}
 if(cmd===2)v.running=0;
 if(cmd===3){v.rev++;v.profile=cfg.slice(0,5)}
 return r.fulfill({status:202,body:'queued'});
 }
 if(url.pathname!=='/api/state')return r.fulfill({status:404});
 v.samples=Array.from({length:50},()=>[++v.seq*10,800,100+Math.round(8*Math.sin(v.seq/10)),1,v.id,v.rev,v.profile[0]]);
 return r.fulfill({json:v});
});
p.setDefaultTimeout(5000);await p.goto('http://fpvz.test');
const click=t=>p.getByRole('button',{name:t,exact:true}).click(),fit=async()=>assert(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
await click(en?'Signal':'Сигнал');await p.locator('#freq').fill('5695');await click(en?'Apply to device':'Применить на плате');await p.getByText(en?'Profile saved':'Профиль сохранен').waitFor();await fit();
await click(en?'Race':'Заезд');await p.locator('#format').selectOption({index:2});await click(en?'Start':'Старт');await p.locator('#go.red').waitFor();
v.results=[[0,1000,1000],[1,14500,13500],[2,28000,13500],[3,42000,14000]];v.count=4;v.elapsed=42500;
await p.getByText(en?/3 consecutive 41.000/:/3 подряд 41.000/).waitFor();await fit();
await p.screenshot({path:'output/playwright/mock-'+(en?'en':'ru')+width+'.png',fullPage:true});
offline=true;await p.getByText(en?'○ Offline':'○ Нет связи').waitFor();assert(await p.locator('#go').isDisabled());offline=false;
await click(en?'Finish':'Завершить');await p.locator('#stop').click();await p.locator('#phase').getByText(en?'Finish':'Финиш').waitFor();await click(en?'History':'История');await fit();
let dl=p.waitForEvent('download');await click('CSV');assert(fs.readFileSync(await (await dl).path(),'utf8').includes('hole_shot'));
await p.reload();await click(en?'History':'История');await p.getByText(en?/Laps · 3/:/Круги · 3/).waitFor();await click(en?'Device':'Плата');await fit();assert.deepEqual(errors,[]);await p.close();console.log(en,width,'passed')
}
}finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
