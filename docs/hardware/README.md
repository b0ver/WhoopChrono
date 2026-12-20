# WhoopChrono • ESP32 and FS5808M assembly

[Русский](README.ru.md) · [Three A4 sheets](bench-en.pdf) · [Board map](boards-en.png) · [Wiring](wiring-en.png) · [Soldering](solder-en.png)

**One USB-C cable powers both boards.** In this build the red wire connects VIN to +5V and the black wire joins the grounds. A second supply on VIN or +5V could feed power back into USB. Never add one with this link in place.

![Six matching ESP32 and FS5808M solder points](boards-en.png)

## 1. Locate the pins

Place the ESP32 shield up with USB-C facing you. The photographed board has two rows of 15 pins. ESP32-C3 and S3 use different assignments.

Turn the blue board label side up with ANT at bottom right. RX5808 20241009 reads upside down and the nine pad labels on the left read upright. Use GND between +5V and CH3/CLK. Leave the top GND by VIDEO, VIDEO and AUDIO open.

| No. | ESP32 | Position from top | FS5808M | Function |
|---|---|---|---|---|
| 1 | GND | left 14 | GND | Common ground |
| 2 | VIN | left 15 | +5V | Receiver supply |
| 3 | D33 | left 7 | RSSI | Signal strength from receiver |
| 4 | D19 | right 6 | CH1/DATA | Write and read |
| 5 | D22 | right 2 | CH2/LE | Latch enable |
| 6 | D23 | right 1 | CH3/CLK | Clock |

The photos show the solder points. The builder confirmed both power connections. The four white signal wires are partly hidden. The table follows the firmware. Check each wire for continuity with power disconnected.

## 2. Check power

1. Prepare a multimeter, thin insulated wire, flux, solder and an iron. Secure the boards on an insulating surface.
2. Check your board schematic for USB power at VIN and sufficient current capacity for both boards. Stop if these are unknown.
3. Connect USB-C to the ESP32 alone. Measure VIN against GND.
4. Unplug USB-C. Tin the wire ends. Solder wire 1 first, then 2. Heat the pad and wire together. Hold still until the solder sets.
5. Verify polarity and check for a short between +5V and GND. Leave wires 3–6 disconnected.
6. Apply USB-C power. Measure +5V against GND at the receiver under load. Check the reading against the requirements for your revision. Disconnect USB-C if the voltage sags or either board overheats.

Early bench readings were 4.67 V at unloaded VIN and, in a separate test with an independent supply, 4.85 V at the receiver, 0.56 V at RSSI and about 0.02 V each at DATA, LE and CLK. These measurements do not establish the loaded voltage of the completed build. This build does not use the 3V3 receiver supply described in the legacy PhobosLT guide.

![Signal directions and USB power via VIN](wiring-en.png)

## 3. Connect RSSI and control wires

1. Measure RSSI, DATA, LE and CLK against GND. Check the receiver specifications for logic levels including DATA readback. A meter can miss brief peaks. Keep direct GPIO signals within 0–3.3 V. Avoid direct connections if levels are unknown.
2. Unplug USB-C. Solder wire 3. Check for shorts from D33 to D32 or D25.
3. Power up. Compare the RSSI plot with a video transmitter off and on at the receive frequency. Fit its antenna before powering it. Remove propellers if using a drone.
4. Disconnect USB-C. Confirm the mode of this particular module. The manufacturer lists 8CH or SPI. Dual labels do not identify the selected mode. Do not move jumpers or remove resistors based on these labels.
5. For a confirmed SPI module with compatible levels, solder wires 4, 5 and 6 individually. Label both ends of each wire. Avoid bridging adjacent D22 and D23.
6. Check continuity across each of the six pairs. Check adjacent pins for shorts. Secure the wires without tension. Isolate exposed headers from the case and receiver shield.

![Orientation, joint inspection and voltage checks](solder-en.png)

## 4. Test tuning

Keep the transmitter at a fixed distance on a known frequency. In WhoopChrono select that frequency, then a distant frequency within the supported band, then the original frequency. Wait for a stable plot each time. Look for a repeatable RSSI drop and recovery. Increase distance if the receiver saturates. If there is no change, check mode and wires 4–6. The bench test confirmed an RSSI rise when the transmitter turned on. Successful frequency register readback on this build remains unverified.

### References and editable drawings

The [pin definitions](../../lib/CONFIG/config.h) apply to [esp32dev](../../targets/PhobosLT.ini). The [driver](../../lib/RX5808/RX5808.cpp) switches DATA to input for frequency verification, hence the two arrows. [FPVspeed](https://www.fpvspeed.com/product/showproduct.php?id=252) lists the receiver modes. [Espressif](https://docs.espressif.com/projects/esp-faq/en/latest/hardware-related/hardware-design.html) documents GPIO limits.

Editable SVG · [Boards](boards-en.svg) · [Wiring](wiring-en.svg) · [Soldering](solder-en.svg)
