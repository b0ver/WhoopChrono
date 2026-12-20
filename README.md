# <img src="docs/images/icon.png" width="44" alt=""> WhoopChrono

**English** · [Русский](README.ru.md)　|　[Solder pad map](#solder-pad-map) · [First lap](#first-lap) · [Build](#build) · [Field tests](docs/UX.md)

An experimental **FPV lap timer for one pilot**. A classic ESP32 detects gate crossings from the signal strength (RSSI) of an RX5808-compatible receiver. Follow the race in a browser, on iPhone or on Mac.

![RaceGOW in the English web UI. Three laps, a best time of 13.500 s and the signal trace.](docs/images/race-en.png)

*Browser test with simulated readings. The three laps total 41.000 s. The initial crossing (Hole Shot) is separate. Timing accuracy at a real gate still needs validation.*

## First lap

With WhoopChrono running on the board, open its local address in a browser. Use `/en` for English or `/` for Russian.

> [!WARNING]
> Use a trusted, isolated network. Anyone with network access can control the timer over HTTP. A blank configuration may start the original setup access point with a publicly known password. Keep the timer off the public internet.

1. In **Signal**, match the receiver frequency to your video transmitter. Select **Apply to device**.
2. Under **Auto thresholds**, record three passes beside the gate and three through it. Keep antenna position and transmitter power constant. Apply the thresholds and check them on fresh passes.
3. In **Race**, choose **Practice** and press **Start**. The first crossing starts lap timing. After a full circuit, look for **Lap 1** above **Hole Shot**.
4. Press **Finish** and confirm. Open **History** and export **CSV** before starting another race or rebooting.

| What you want to do | Where to look |
| --- | --- |
| Compare back-to-back laps | **RaceGOW** shows the fastest consecutive pairs and triples. |
| Investigate an extra crossing | Compare the RSSI trace with the entry and exit thresholds. Use **Download RSSI** for the samples. |
| Recover after a disconnect | The ESP32 keeps timing. Reconnect to catch up. The oldest samples roll off after about 30 s (3,072 samples at roughly 100 Hz). |

The board retains the latest 128 crossings of the current race in RAM. Completed races in browser history stay in that browser. Commands and live updates can lag during a connection loss.

## Solder pad map

[![ESP32 and FS5808M boards with six numbered pairs of solder points](docs/hardware/boards-en.png)](docs/hardware/README.md)

[Pin map and assembly guide](docs/hardware/README.md) · [Printable PDF](docs/hardware/bench-en.pdf)

## Build

Use the `whoopchrono` branch, Python 3.12 and PlatformIO. From the repository root run

```sh
python3 tools/embed.py
pio run -e PhobosLT
```

The [ESP32 target](targets/PhobosLT.ini) embeds both pages in the firmware. No separate filesystem upload is needed. Before flashing a development board, verify the exact board, wiring, power supply, partition layout and backup. The fork retains PhobosLT Wi-Fi settings and stores timer profiles separately.

**iPhone and Mac** · Run `xcodegen generate` in [apps](apps). Open `WhoopChrono.xcodeproj` in Xcode. Select your signing team and unique bundle identifiers. The clients default to `plt.local`. For another host, review [Info.plist](apps/Info.plist) and [Timer.swift](apps/Sources/Timer.swift). Switch languages with **RU/EN**.

[CI](.github/workflows/verify.yml) tests the detector and browser, then builds firmware and unsigned Apple clients. Tags matching `whoop-v*` prepare a draft firmware release after checks pass. CI neither flashes devices nor submits apps.

## Origins

Based on [PhobosLT](https://github.com/phobos-/PhobosLT) by Paweł Stefański and the Trackside changes. [Original documentation](PHOBOSLT.md) · [MIT license](LICENSE) · [README research](docs/README-research.md)
