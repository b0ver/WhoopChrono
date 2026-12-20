#include "debug.h"
#include "led.h"
#include "webserver.h"

static RX5808 rx(PIN_RX5808_RSSI, PIN_RX5808_DATA, PIN_RX5808_SELECT, PIN_RX5808_CLOCK);
static Config config;
static Webserver ws;
static Buzzer buzzer;
static Led led;
static LapTimer timer;
static BatteryMonitor monitor;

static TaskHandle_t xTimerTask = NULL;

static void parallelTask(void *pvArgs) {
    for (;;) {
        uint32_t currentTimeMs = millis();
        buzzer.handleBuzzer(currentTimeMs);
        led.handleLed(currentTimeMs);
        ws.handleWebUpdate(currentTimeMs);
        config.handleEeprom(currentTimeMs);
        monitor.checkBatteryState(currentTimeMs, config.getAlarmThreshold());
        buzzer.handleBuzzer(currentTimeMs);
        led.handleLed(currentTimeMs);
    }
}

static void initParallelTask() {
    disableCore0WDT();
    xTaskCreatePinnedToCore(parallelTask, "parallelTask", 3000, NULL, 0, &xTimerTask, 0);
}

// Physical USB only, during a short startup window. Never echo the payload.
static void provisionOverUsb() {
    Serial.println("PLT_USB_READY");
    char line[180] = {};
    size_t len = 0;
    const uint32_t start = millis();
    while (millis() - start < 3500) {
        if (!Serial.available()) {
            delay(5);
            continue;
        }
        const char c = (char)Serial.read();
        if (c == '\r') continue;
        if (c == '\n' || len >= sizeof(line)-1) {
            const char prefix[] = "PLT_WIFI ";
            StaticJsonDocument<256> payload;
            if (c == '\n' && strncmp(line, prefix, sizeof(prefix)-1) == 0 &&
                !deserializeJson(payload, line + sizeof(prefix)-1) &&
                config.provisionWiFi(payload["ssid"] | (const char*)nullptr, payload["pass"] | (const char*)nullptr)) {
                Serial.println("PLT_WIFI_SAVED");
                return;
            }
            memset(line, 0, sizeof(line));
            len = 0;
        } else {
            line[len++] = c;
        }
    }
}

void setup() {
    DEBUG_INIT;
    config.init();
    provisionOverUsb();
    rx.init();
    buzzer.init(PIN_BUZZER, BUZZER_INVERTED);
    led.init(PIN_LED, false);
    timer.init(&config, &rx, &buzzer, &led);
    monitor.init(PIN_VBAT, VBAT_SCALE, VBAT_ADD, &buzzer, &led);
    ws.init(&config, &timer, &monitor, &buzzer, &led);
    led.on(400);
    buzzer.beep(200);
    initParallelTask();
}

void loop() {
    uint32_t currentTimeMs = millis();
    timer.handleLapTimerUpdate(currentTimeMs);

}
