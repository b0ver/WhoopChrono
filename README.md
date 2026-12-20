# WhoopChrono

[Русский](#русский) · [UX study](docs/UX.md) · [PhobosLT source project](https://github.com/phobos-/PhobosLT)

Single-pilot lap timing for a classic ESP32 and RX5808-compatible RSSI receiver. This experimental fork builds on PhobosLT by Paweł Stefański and the Trackside changes. The original MIT notice remains in LICENSE. The upstream reference is in PHOBOSLT.md. Use the whoopchrono branch for the new timer.

Timing runs on the device. The browser and SwiftUI clients retrieve consecutive samples at about 100 Hz. A 3072-entry RAM buffer allows a client to catch up for about 30 seconds. Connection loss can still delay display and commands. A full buffer overwrites the oldest data. Archive your results before rebooting. A bench test cannot establish real gate accuracy.

## Build

Use Python 3.12, PlatformIO, and an isolated development board. Run these commands at the repository root.

```sh
python3 tools/embed.py
pio run -e PhobosLT
```

The app image includes both pages. No filesystem upload is needed. Confirm the exact board, wiring, power, partitions and backup before flashing. The firmware uses the original PhobosLT Wi-Fi configuration and a separate profile namespace. A blank configuration can start the original setup AP. Use a trusted isolated network. Control is unauthenticated. The static AP password in the original project is public. Do not expose the device to the internet.

Use / for Russian and /en for English. In apps run xcodegen generate, then open WhoopChrono.xcodeproj. Select your signing team and a unique bundle identifier. The sample clients use plt.local. Change the host in Info.plist and Timer.swift if needed. The example uses HTTP on the local network. Keep private device files, signing keys, dumps and real profiles out of Git.

CI runs host tests, browser tests and ESP32 and unsigned Apple builds. Tags matching whoop-v* stage a draft firmware release after both jobs pass. No automated device writes or App Store submission.

## Русский

Автономная засечка для одного пилота. Прошивка сохраняет время пересечения на ESP32. График показывает все полученные измерения. При потере связи клиент догружает данные из памяти примерно за 30 с. Долгий разрыв может привести к потере старых точек. Нужна проверка реальными пролетами.

Выполни команды сборки выше. Интерфейс уже включен в прошивку. Перед записью проверь плату, распиновку, питание, разметку и резервную копию. Используй доверенную локальную сеть. Команды не защищены паролем. Для приложений создай проект через XcodeGen и выбери свою команду подписи. Основной адрес в примере — plt.local. Язык приложений переключается кнопкой RU/EN.
