# README design notes / Как устроен README

Two independent reviews covered embedded projects and documentation UX. Star counts are a GitHub API snapshot on 2026-12-20. They describe reach, not the effect of any design choice. RotorHazard is included for its close match to the task.

Два независимых обзора охватили проекты для микроконтроллеров и оформление документации. Число звезд по данным GitHub на 20 декабря 2026 года показывает масштаб аудитории. Влияние оформления на популярность не измеряли. RotorHazard включен как близкий по назначению таймер.

| Project / Проект | ★ | Pattern applied / Что использовали |
| --- | ---: | --- |
| [Betaflight](https://github.com/betaflight/betaflight) | 11,927 | Separate pilot and developer paths. Первый круг до инструкций по сборке. |
| [Meshtastic](https://github.com/meshtastic/firmware) | 8,766 | Short navigation near the title. Переход к нужному разделу из шапки. |
| [ExpressLRS](https://github.com/ExpressLRS/ExpressLRS) | 5,581 | Identify hardware early. Плата и приемник в первом абзаце. |
| [RotorHazard](https://github.com/RotorHazard/RotorHazard) | 278 | Explain component roles. Где идет отсчет и что происходит при обрыве связи. |
| [Immich](https://github.com/immich-app/immich) | 122,837 | Localized entry points. Одинаковая навигация и отдельные снимки для двух языков. |
| [Uptime Kuma](https://github.com/louislam/uptime-kuma) | 95,754 | Show the product first. Пример результата до установки. |
| [Mermaid](https://github.com/mermaid-js/mermaid) | 91,598 | Distinguish versions. Явно указаны ветка, статус и условия создания релиза. |

## Evidence / Источники

The [English](../README.md) and [Russian](../README.ru.md) pages use the existing [app icon](../apps/Sources/Assets.xcassets/AppIcon.appiconset/mac128x1.png) and Chrome captures of the [web client](../webui/index.html) at 1280 px. The [browser test](../tests/browser.cjs) supplied the race results. A simulated peak illustrates the RSSI chart. The example does not measure detection accuracy.

Снимки сделаны в Chrome на ширине 1280 пикселей. Время кругов взято из браузерного теста. Пик сигнала смоделирован отдельно для иллюстрации графика. По этим данным нельзя оценить точность засечки. План проверки на трассе приведен в [исследовании интерфейса](UX.md).
