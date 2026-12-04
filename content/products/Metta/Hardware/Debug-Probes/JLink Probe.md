+++
title "JLink Probe"
+++
* Connected to J-Link with S/N `583648125`
* Firmware: J-Link V9 compiled Oct 25 2018 11:46:07
* Hardware version: V9.60

```
SEGGER J-Link Commander V7.94b (Compiled Dec 13 2023 17:01:30)
DLL version V7.94b, compiled Dec 13 2023 17:01:20

Connecting to J-Link via USB...O.K.
Firmware: J-Link V9 compiled May  7 2021 16:26:12
Hardware version: V9.60
J-Link uptime (since boot): N/A (Not supported by this model)
S/N: 583648125
License(s): GDB, RDI, FlashBP, FlashDL, JFlash, RDDI
VTref=3.241V
```

-  [JLink firmware upgrade for clones](https://uglyduck.vajn.icu/ep/archive/2019/05/Unbricking_a_SEGGER_J_Link_v9_debug_probe.html)


#jlink #jtag

```
       +-----------------+
VTRef  |  1 *       * 2  | NC
nTRST  |  3 *       * 4  | GND
TDI    |  5 *       * 6  | GND
TMS    |  7 *       * 8  | GND
TCK   ||  9 *       * 10 | GND
RTCK  || 11 *       * 12 | GND
TDO    | 13 *       * 14 | *
RESET  | 15 *       * 16 | *
DBGRQ  | 17 *       * 18 | *
+5V    | 19 *       * 20 | *
       +-----------------+
```

```
Func  |  J-Link Pin  | Wire color  | Target pin | Target GPIO | Target Func
------+--------------+-------------+------------+-------------+-------------
VTref |       1      | white       |  1         |             |
nTRST |       3      | red         | 15         | GPIO22      | Alt4
TDI   |       5      | green       | 37         | GPIO26      | Alt4
TMS   |       7      | brown       | 13         | GPIO27      | Alt4
TCK   |       9      | yellow      | 22         | GPIO25      | Alt4
RTCK  |      11      | magenta     | 16         | GPIO23      | Alt4
TDO   |      13      | orange      | 18         | GPIO24      | Alt4
GND   |    4,10      | black       | 20, 09     |             |
```

Good [Raspi4 gpio pinout diagrams](https://linuxhint.com/gpio-pinout-raspberry-pi/)

> NB: 04/06 are DC power/GND for CPU coolers
Move ground connection from 14 to 09 for JTAG, and connect serial to 02 for DC, 08/10 for RX/TX and to 14 for GND.

Serial pinout for Silabs board:
```
yellow - 5V
brown - GND
green - RXD
red - TXD
```

![JTAg RasPi4 pinout](../../image/JTAG-RasPi4-pinout.png)

# SWD connection

**NB: RasPi does NOT support SWD until RPi5 which is SWD-only**

(from [here](https://gist.github.com/urish/4d002caa3311986552b11a363a2ddd61#file-raspberrypi4-native-cfg-L16))

```
# Each of the SWD lines need a gpio number set: swclk swdio
# Header pin numbers: 23 22 # pin nums
bcm2835gpio_swd_nums 11 25 # gpio nums
```

```
Func  |  J-Link Pin  | Wire color  | Target pin | Target GPIO | Target Func
------+--------------+-------------+------------+-------------+-------------
SWCLK |              | orange      | 23         | GPIO11      | ??
SWDIO |              | yellow      | 22         | GPIO25      | ??
```

JLink pins for swd from [here](https://wiki.seeedstudio.com/Software-SWD/#:~:text=SWD%2C%20also%20known%20as%20Serial,in%20the%20ARM%20Debug%20programmer.) are mapped to pins TMS (SWDIO) and TCK (SWDCK)
(But it doesn't mean it goes to the same pins on RasPi board, but anyway - possible mapping).

RasPi probe wirings:

```
-------+-------+------
Orange | SWDCK | or TX
Black  | GND
Yellow | SWDIO | or RX
```
