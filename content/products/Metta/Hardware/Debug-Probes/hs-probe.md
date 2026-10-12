+++
title "hs probe"
+++
hs-probe-adapter from Disasm

SWD bridge header:

(UART side, 3 pin side connector)
```
3V3    white
CLK    yellow
GND    black
TMS    brown
nRST   red
TDO    orange
```
(BluePill side, 4 pin side connector)

missing TDI:  on J2 between CLK and GND (green)

NB: missing RTCK pin T_JRCLK pin 9 marked ×


UART pin:
1 gnd brown
2 tx green
3 rx red

#todo 

Wire it up properly?
