+++
title "SWD Adapters"
+++
Maker: Adafruit - [Design](https://github.com/adafruit/Adafruit-ISP-SWD-and-JTAG-Breakout-PCBs) - [Fritzing Library](https://github.com/adafruit/Fritzing-Library)
Purchase Link: [Digikey](https://www.digikey.ee/en/products/detail/adafruit-industries-llc/2094/6618718)

# Pinouts

## SWD side

RustyProbe side and SWD side on adapter (standard ARM pinout):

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

## JTAG side

```
       +-----------------+
VRef   |  1 *       * 2  | NC
NC     |  3 *       * 4  | GND
TDI    |  5 *       * 6  | GND
TMS    |  7 *       * 8  | GND
TCK   ||  9 *       * 10 | GND
NC    || 11 *       * 12 | GND
TDO    | 13 *       * 14 | GND
nRESET | 15 *       * 16 | GND
NC     | 17 *       * 18 | GND
NC     | 19 *       * 20 | GND
       +-----------------+
```

Wiring:

| Func  | Probe pin | Adapter pin | Wire color | Pi Pin |
| ----- | --------- | ----------- | ---------- | ------ |
| VCC   | 1         | 1           | white      | 1      |
| RESET | 10        | 15          | red        | 15     |
| TDI   | 8         | 37          | green      | 37     |
| TMS   | 2         | 13          | brown      | 13     |
| JCLK  | 4         | 22          | yellow     | 22     |
| TDO   | 6         | 18          | orange     | 18     |
| GND   | 3,5       | 4           | black      | 20     |
