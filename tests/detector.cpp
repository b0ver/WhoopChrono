#include "../lib/LAPTIMER/engine.h"
#include <cassert>
#include <cstdio>
int main(int argc,char**){
    Profile p={5658,163,154,13000,0};
    Engine e;
    if(argc>1){
        unsigned t,v;
        e.begin(p,{Practice,0},0);
        while(scanf("%u %u",&t,&v)==2)if(e.sample(t,v))printf("%u %u %u\n",e.count,e.result.time,e.result.duration);
        return 0;
    }
    assert(p.valid());p.exit=163;assert(!p.valid());p.exit=154;
    for(Plan f: (Plan[5]){{Practice,0},{Trial,0},{RaceGOW,0},{Laps,1},{Timed,30}}){
        assert(f.valid());e.begin(p,f,0);
        assert(!e.sample(5,190));assert(!e.sample(10,130));
        assert(!e.sample(100,163));assert(!e.sample(150,180));assert(!e.sample(160,180));
        assert(!e.sample(170,154));assert(e.sample(200,153));assert(e.result.duration==150);
        assert(!e.sample(10000,170));assert(!e.sample(13200,190));assert(!e.sample(13400,132));
        assert(!e.sample(14000,170));assert(e.sample(14100,120));
        assert(e.result.duration==13850 && e.count==2);
        assert(e.running==(f.mode!=Laps));
        e.sample(29999,180);assert(!e.sample(30000,120) || f.mode<Timed);
        assert(e.running==(f.mode<Laps));
    }
    e.begin(p,{Practice,0},UINT32_MAX-10);e.sample(UINT32_MAX-5,10);
    e.sample(9,170);assert(e.sample(10,2)&&e.result.time==20);
    puts("5 modes, arming, thresholds, peak, debounce, deadline, rollover OK");
}
