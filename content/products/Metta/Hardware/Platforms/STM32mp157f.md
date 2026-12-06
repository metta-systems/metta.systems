+++
title "stm32mp157f"
+++

This board has open specs for _everything_, _except_ the 3D core. The cpus are 32 bit arm though.

- the demo board has built-in STLink v3 JTAG debugger

- USB driver close to stm32f4 so perhaps can be ported.

- 3D core comes from VeriSilicon (Vivante 3D GPU)

> The Etnaviv DRM driver started out in the Linux kernel providing reverse-engineered kernel graphics driver support for Vivante graphics IP developed by VeriSilicon and found within various SoCs.

https://www.phoronix.com/search/Etnaviv

![stm32mp157ad_block_diagram](../../image/stm32mp157ad_block_diagram.jpg)
