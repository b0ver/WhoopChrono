#pragma once
#include "RX5808.h"
#include "buzzer.h"
#include "config.h"
#include "kalman.h"
#include "led.h"
#include "engine.h"
constexpr unsigned HISTORY=128, SAMPLES=3072;
struct Sample {uint32_t ms;uint16_t adc;uint8_t filtered,valid; uint32_t id,revision,freq;};
struct View {
    uint32_t id,revision,start,elapsed,count,seq,gaps,adcReads,saveError;
    bool running,ready;
    Profile profile;
    Plan plan;
    Result results[HISTORY];
    Profile raced,profiles[2];
};
class LapTimer {
 public:
    void init(Config*,RX5808*,Buzzer*,Led*);
    void handleLapTimerUpdate(uint32_t);
    bool queue(int cmd,uint32_t id,uint32_t rev,Profile p,Plan plan);
    void snapshot(View& v);
    bool sampleAt(uint32_t seq,Sample& s);
 private:
    portMUX_TYPE mux=portMUX_INITIALIZER_UNLOCKED;
    View view{};
    Sample *ring=new Sample[SAMPLES]{};
    uint32_t reads=0;
    Engine engine;
    KalmanFilter filter;
    RX5808 *rx;
    Buzzer *buz;
    Led *led;
    int pending=0;
    Profile next{};
    Plan format{};
    uint32_t last=0,tuned=0;
    void configure(Profile);
};
