    server.on("/api/state",HTTP_GET,[this](AsyncWebServerRequest *q){
        View v;
        timer->snapshot(v);
        auto *out=q->beginResponseStream("application/json");
        out->addHeader("Cache-Control","no-store");
        out->printf("{\"version\":1,\"boot\":%u,\"id\":%u,\"rev\":%u,\"running\":%d,\"ready\":%d,\"error\":%u,\"elapsed\":%u,\"count\":%u,\"mode\":%u,\"limit\":%u,\"heap\":%u,\"gaps\":%u,\"start\":%u,",
          tracksideBootId,v.id,v.revision,v.running,v.ready,v.saveError,v.elapsed,v.count,v.plan.mode,v.plan.limit,ESP.getFreeHeap(),v.gaps,v.start);
        auto profile=[out](const char *name,Profile p){
            out->printf("\"%s\":[%u,%u,%u,%u,%u],",name,p.freq,p.enter,p.exit,p.minMs,p.video);
        };
        profile("profile",v.profile);profile("raced",v.raced);profile("hd",v.profiles[1]);profile("analog",v.profiles[0]);
        out->print("\"results\":[");
        uint32_t first=v.count>HISTORY?v.count-HISTORY:0;
        for(uint32_t i=first;i<v.count;i++){
            auto r=v.results[i%HISTORY];
            out->printf("%s[%u,%u,%u]",i==first?"":",",i,r.time,r.duration);
        }
        uint32_t since=q->hasParam("since")?strtoul(q->getParam("since")->value().c_str(),nullptr,10):0;
        const bool packed=q->hasParam("packed");
        const bool preview=!packed && q->hasParam("preview");
        bool reset=!since || since>v.seq || (q->hasParam("boot") &&
            strtoul(q->getParam("boot")->value().c_str(),nullptr,10)!=tracksideBootId);
        const unsigned window=SAMPLES-72;
        if(reset)since=v.seq>120?v.seq-120:0;
        if(v.seq-since>window)since=v.seq-window;
        const uint32_t end=since+min(v.seq-since,packed?768U:preview?500U:160U);
        out->printf("],\"seq\":%u,\"head\":%u,\"adcReads\":%u,\"samples\":[",end,v.seq,v.adcReads);
        bool emitted=false;
        Sample prev{};
        // Each packet starts with an absolute sample. Subsequent words encode
        // 11-bit dt, validity, 12-bit ADC and 8-bit RSSI, without loss.
        if(packed)out->print("],\"blocks\":[");
        const char hex[]="0123456789abcdef";
        for(uint32_t i=since;i<end;i++){
            if(preview && (i+1)%5!=0)continue;
            Sample s;
            if(!timer->sampleAt(i+1,s)){delete out;q->send(503);return;}
            if(packed){
                if(!emitted || prev.id!=s.id || prev.revision!=s.revision || prev.freq!=s.freq || s.ms-prev.ms>2047){
                    if(emitted)out->print("\"] ,");
                    out->printf("[%u,%u,%u,%u,\"",s.ms,s.id,s.revision,s.freq);
                    prev=s;
                }
                uint32_t word=((s.ms-prev.ms)<<21)|(uint32_t(s.valid)<<20)|(uint32_t(s.adc)<<8)|s.filtered;
                char buf[8];
                for(int j=7;j>=0;--j){buf[j]=hex[word&15];word>>=4;}
                out->write((const uint8_t*)buf,8);prev=s;
            }else out->printf("%s[%u,%u,%u,%u,%u,%u,%u]",emitted?",":"",s.ms,s.adc,s.filtered,s.valid,s.id,s.revision,s.freq);
            emitted=true;
        }
        if(packed && emitted)out->print("\"]");
        out->print("]}");
        q->send(out);
    });
    server.on("/api/control",HTTP_POST,[this](AsyncWebServerRequest *q){
        if(!q->hasHeader("X-FPVZ") || (q->hasHeader("Origin") && q->getHeader("Origin")->value()!="http://"+q->host())){
            q->send(403);return;
        }
        JsonDocument j;
        auto &value=q->getHeader("X-FPVZ")->value();
        if(value.length()>190 || deserializeJson(j,value) || !j.is<JsonArray>() || j.size()!=11){
            q->send(400);return;
        }
        for(auto n:j.as<JsonArray>())if(!n.is<uint32_t>()){q->send(400);return;}
        if(j[0].as<uint32_t>()!=tracksideBootId || j[3].as<uint32_t>()>3 ||
           !timer->queue(j[3],j[1],j[2],{j[4],j[5],j[6],j[7],j[8]},{j[9],j[10]})){
            q->send(409);return;
        }
        q->send(202,"text/plain","queued");
    });
