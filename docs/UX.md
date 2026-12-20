# WhoopChrono • UX study / Исследование интерфейса

## Scope / Метод

Desk research, interface inspection, task walkthroughs, three responsive viewports, a device bench and two native clients. No pilot interviews or competitive field scores were collected. Decisions below are hypotheses until tested at a gate.

Проверены документация, сценарии, шесть сочетаний языка и ширины, физическая плата и два приложения. Сравнение основано на открытых описаниях. Время выполнения заданий пилотами пока не измерено.

## References / Аналоги

| Source | Interaction | Design consequence |
|---|---|---|
| [PhobosLT](https://github.com/phobos-/PhobosLT) | Standalone browser timer, voice, enter/exit calibration and consecutive laps | Keep one-button timing and show the first pass separately. |
| [RotorHazard](https://github.com/RotorHazard/RotorHazard/blob/main/doc/User%20Guide.md) | Race management and operator workflow | Separate race controls, receiver configuration and completed runs. Avoid requiring event setup for a solo session. |
| [FPVGateC5MK](https://github.com/LouisHitchcock/FPVGateC5MK) | Multi-pilot USB receiver and browser timer | Keep the connection state visible. Do not assume its ESP32-C5 sampling rate applies to RX5808. |
| [Apple design principles](https://developer.apple.com/design/human-interface-guidelines/design-principles/) | Clear hierarchy | Give the timer and primary control precedence over tuning. Keep the same tab order on phone and Mac. |
| [W3C target size](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html) and [use of color](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html) | Pointer size and redundant cues | Web buttons use at least 44 CSS px height. Online/offline, threshold values and missing data are visible in text. A full accessibility audit remains open. |

## Tasks and failure cases / Сценарии

| Ситуация | Решение | Проверка и остаточный риск |
|---|---|---|
| Пилот в очках | Голос по запросу, крупное время, отдельный первый проход | Сравнить момент звука и метку платы. Задержка голоса зависит от сети и ОС. |
| Старт с телефона, финиш с Mac | Плата хранит состояние. Команды содержат идентификатор загрузки, номер заезда и ревизию | Проверены отказы устаревшей команды. Повтор ручной команды после тайм-аута требует сверки состояния. |
| Настройка перед заездом | Отдельный профиль, явное применение, блокировка во время заезда | Автоподбор в веб-версии. Нужны независимые пролеты. |
| Обрыв связи | Показ недоступности, запрет старта, дозагрузка пропущенных номеров | В тесте с паузой 11 с догружено 330 точек после первого пакета. Проверить сон телефона дольше 30 с. |
| Разбор после финиша | Время круга, серии 2/3, экспорт и локальная история | Архив устройства ограничен текущим заездом. История клиентов не синхронизируется целиком. |

## Localization and verification / Языки и проверка

Russian and English use the same device protocol, race IDs and CSV units. Web routes are / and /en. Native clients retain language preference locally. Hole Shot means the initial crossing, excluded from lap records. Finish requires a confirmation. Signal drafts must remain distinct from applied values.

Chrome пройден на ширинах 320, 390 и 1280 px в обоих языках. Сценарии охватывают старт, сохранение настроек, имитацию потери сети, финиш, историю после обновления, выгрузку CSV и отсутствие горизонтальной прокрутки. Это автоматизированный тест с моделью устройства. Проверка в Safari, VoiceOver, на ярком свету, в перчатках и с крупным системным шрифтом остается открытой.

## Next field study / Полевой протокол

Recruit novice and experienced pilots using both languages. Ask each to find the timer, choose a channel, record three laps, recover after closing the app, finish from another device and export results. Record completion without help, wrong taps, missed confirmations, elapsed time and any uncertainty about which settings are active. Observe first, then ask for an explanation. Repeat after turning off audio. Keep interview results separate from hardware accuracy.

Для каждого типа видео отдельно собрать 30 размеченных проходов и 20 обходов. Зафиксировать погрешность привязки видео к часам платы. Сначала разметить видео, затем сравнивать с CSV. Любая лишняя отсечка или пропуск требует разбора. Не менять пороги на контрольной серии.
