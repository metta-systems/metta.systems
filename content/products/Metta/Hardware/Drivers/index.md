+++
title "Drivers"
+++
##  RPi3 hardware support

- [x] [EMMC/SD driver](https://github.com/bztsrc/raspi3-tutorial/tree/master/0B_readsector)
- [x] dwc usb otg
- [ ] VC4
    - [ ] 3D accel
        - [ ] GLES on RPi3: https://github.com/LdB-ECM/Raspberry-Pi/blob/master/GLES2_Rotate/rpi-GLES.c
- [x] [Audio]
- [ ] Wired Network
- [ ] Wifi
- [ ] Bluetooth
- [ ] HDMI
    - [ ] this is fun, needs HVS+PV+other work - see ChatGPT chat

## USB

(this classification is based on [CSUD](https://github.com/Chadderz121/csud))

```
usb-core        -- generic USB driver
+--hub          -- USB Hub driver
+--hid          -- Human-Interface Device driver
   +--kbd       -- Keyboard driver
   +--mouse     -- Mouse driver
hcd             -- Host Controller Driver, hardware-specific
|                  HCD implements an interface from usbd to hardware.
+--dwc          -- DesignWare Core, RPi-specific USB OTG implementation
```

CSUD lacks interrupt transfers, but [Circle USB](https://github.com/rsta2/circle/tree/master/lib/usb) and uspi support interrupts.

## PC99


  - [ ] PC hardware support
    - [ ] PCI
      - [ ] PCI bus enumeration
      - [ ] assigning PCI irqs and handlers
    - [ ] ACPI (using [ACPI Component Architecture](http://www.acpica.org/) port?)
    - [ ] APIC
    - [ ] IO APIC
    - [ ] x2APIC
    - [ ] display
      - [ ] BGA driver
      - [ ] Intel GMA driver (http://www.x.org/docs/intel/)
    - [ ] network
      - [ ] ne2000 driver
      * Scan pcibus
        * This needs access interface
      * Find netdev
      * Start netdev driver
        * needs irq assignment
        * needs irq handler installation
      * Send and receive packets
        * needs io fbufs
        * needs synchro events
        * needs client QoS
      * Use ipv6 packets
        * needs network stacking/layering

![pl011_impls](../../image/pl011_impls.png)


# Completed

- [x] USB bus
    - [x] See Circle OS (Pascal) for a good design (below), Ben's (?) book on USB impl
        - [x] keyboard (needs usb support)
- [x] power mgmt
- [x] Framebuffer
  - [x] Device trees
        Perform scanning of the system buses and build a device tree which describes machine configuration.
        A prerequisite for device driver loading and probing.
    - [-] Device tree can be represented as a `naming_context`, mapping various information about devices from arc-names.
