#pragma once
#include <stdint.h>
struct Profile {
    uint32_t freq,enter,exit,minMs,video;
    bool valid() const {
        return freq>=5645 && freq<=5945 && exit>0 && exit<enter && enter<=255 &&
            minMs>=100 && minMs<=25500 && video<=1;
    }
};
enum Mode { Practice, Trial, RaceGOW, Laps, Timed };
struct Plan {
    uint32_t mode,limit;
    bool valid() const {
        return mode<=Timed && (mode==Laps ? limit>=1 && limit<=127 :
            mode==Timed ? limit>=1 && limit<=7200 : limit==0);
    }
};
struct Result { uint32_t time, duration; };
struct Engine {
    Profile p{};
    Plan plan{};
    uint32_t start=0,last=0,count=0,peakAt=0,end=0;
    uint8_t peak=0;
    bool running=false,armed=false;
    Result result{};
    void begin(Profile cfg, Plan format, uint32_t now){
        *this=Engine{};
        p=cfg;plan=format;start=last=now;running=true;
    }
    bool sample(uint32_t now,uint8_t signal){
        if(!running)return false;
        // Timed races end at the deadline. Only complete windows count.
        if(plan.mode==Timed && now-start>=plan.limit*1000){
            running=false;end=start+plan.limit*1000;return false;
        }
        if(signal<p.exit){
            armed=true;
            if(!peak)return false;
            peak=0;
            result={peakAt-start,peakAt-last};
            last=peakAt;
            ++count;
            if(plan.mode==Laps && count>plan.limit){running=false;end=peakAt;}
            return true;
        }
        if(signal>=p.enter && armed){
            if(count && now-last<p.minMs){armed=false;return false;}
            if(signal>peak){peak=signal;peakAt=now;}
        }
        return false;
    }
};
