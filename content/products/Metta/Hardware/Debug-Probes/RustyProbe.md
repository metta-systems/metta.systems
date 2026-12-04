+++
title "RustyProbe"
+++

```
                   +-----------------+
VCC       (white)  |  1 *       * 2  | (brown)  SWDIO  /TMS
GND       (black)  |  3 *       * 4  | (yellow) SWDCLK /JCLK
GND       (black) ||  5 *       * 6  | (orange) SWO    /TDO
5V/Key             |  7 *       * 8  | (green)         /TDI
GNDDetect          |  9 *       * 10 | (red)    nRESET
                   +-----------------+

< Edge of the probe
```

(from RustyProbe KiCad schematic)

```
Func  |  Probe Pin  | Wire color  | Target pin | Target GPIO | Target Func
------+-------------+-------------+------------+-------------+-------------
VCC   |       1     | white       |  1         |             |
RESET |      10     | red         | 15         | GPIO22      | Alt4
TDI   |       8     | green       | 37         | GPIO26      | Alt4
TMS   |       2     | brown       | 13         | GPIO27      | Alt4
JCLK  |       4     | yellow      | 22         | GPIO25      | Alt4
TDO   |       6     | orange      | 18         | GPIO24      | Alt4
GND   |     3,5     | black       | 20, 09     |             |
```

The [FreeNove GPIO HAT](https://github.com/Freenove/Freenove_Breakout_Board_for_Raspberry_Pi) makes connections easier:

![JTAG RasPi4 pinout](../../image/JTAG-RasPi4-pinout.png)


#todo 

Need to build a 10 pin 1mm header to 10 pin 2.5mm header translation PCB, should be simple 1-1 wire translation.
- Use KiCAD?
- Print on JLCPCB?
- Bought a [Cortex SWD Adapter](Cortex-SWD-Adapter.md) instead.
