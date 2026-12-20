#include "laptimer.h"
#include <Preferences.h>
static Preferences prefs;
void LapTimer::configure(Profile p){
    rx->setFrequency(p.freq);
    tuned=millis();
    filter=KalmanFilter();
    filter.setMeasurementNoise(20.f);
    filter.setProcessNoise(.004f);
}
void LapTimer::init(Config* c,RX5808* r,Buzzer* b,Led* l){
    rx=r;buz=b;led=l;
    Profile p={c->getFrequency(),c->getEnterRssi(),c->getExitRssi(),c->getMinLapMs(),0};
    if(prefs.begin("fpvz1",true)){
        Profile saved{};
        if(prefs.getBytes("active",&saved,sizeof saved)==sizeof saved && saved.valid())p=saved;
        for(int i=0;i<2;i++){
            Profile q{};
            if(prefs.getBytes(i?"hd":"analog",&q,sizeof q)==sizeof q && q.valid() && q.video==unsigned(i))
                view.profiles[i]=q;
        }
        prefs.end();
    }
    if(!p.valid())p={5658,163,154,13000,0};
    view.profile=p;view.profiles[p.video]=p;
    configure(p);
}
bool LapTimer::queue(int cmd,uint32_t id,uint32_t rev,Profile p,Plan plan){
    portENTER_CRITICAL(&mux);
    bool ok=!pending && view.id==id && view.revision==rev &&
        ((cmd==1 && !view.running && view.ready && plan.valid()) ||
         (cmd==2 && view.running) || (cmd==3 && !view.running && p.valid()));
    if(ok){pending=cmd;next=p;format=plan;}
    portEXIT_CRITICAL(&mux);
    return ok;
}
void LapTimer::snapshot(View& v){
    portENTER_CRITICAL(&mux);
    v=view;
    if(v.running)v.elapsed=millis()-v.start;
    portEXIT_CRITICAL(&mux);
}
bool LapTimer::sampleAt(uint32_t seq,Sample& s){
    portENTER_CRITICAL(&mux);
    bool ok=view.seq-seq<SAMPLES;
    if(ok)s=ring[seq%SAMPLES];
    portEXIT_CRITICAL(&mux);
    return ok;
}
void LapTimer::handleLapTimerUpdate(uint32_t now){
    portENTER_CRITICAL(&mux);
    int cmd=pending;
    portEXIT_CRITICAL(&mux);
    if(cmd){
        bool saved=false;
        if(cmd==3){
            if(prefs.begin("fpvz1",false)){
                saved=prefs.putBytes(next.video?"hd":"analog",&next,sizeof next)==sizeof next &&
                      prefs.putBytes("active",&next,sizeof next)==sizeof next;
                prefs.end();
            }
            if(saved)configure(next);
        }
        now=millis();
        portENTER_CRITICAL(&mux);
        if(cmd==3){
            view.saveError=!saved;
            if(saved){view.profile=next;view.profiles[next.video]=next;view.ready=false;++view.revision;}
        }else if(cmd==1){
            engine.begin(view.profile,format,now);
            view.plan=format;view.raced=view.profile;view.start=now;
            view.running=true;view.count=view.elapsed=0;++view.id;
        }else{
            view.running=engine.running=false;view.elapsed=now-view.start;
        }
        pending=0;
        portEXIT_CRITICAL(&mux);
        if(cmd!=3){buz->beep(200);led->on(200);}
    }
    rx->handleFrequencyChange(now,view.profile.freq);
    ++reads;
    uint8_t signal=round(filter.filter(rx->readRssi(),0));
    now=millis();
    bool ready=now-tuned>500;
    bool log=now-last>=10;
    bool crossing=log && engine.sample(now,signal);
    if(log || crossing || (view.running&&!engine.running)){
        portENTER_CRITICAL(&mux);
        if(log){
            if(last && now-last>15)++view.gaps;
            last=now;view.adcReads=reads;
            view.ready=ready;
            ring[++view.seq%SAMPLES]={now,rx->adc,signal,uint8_t(ready),view.running?view.id:0,view.revision,view.profile.freq};
        }
        if(crossing)view.results[view.count++%HISTORY]=engine.result;
        if(view.running&&!engine.running){view.running=false;view.elapsed=engine.end-view.start;}
        portEXIT_CRITICAL(&mux);
        if(crossing){buz->beep(120);led->on(120);}
    }
}
