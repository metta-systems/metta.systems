+++
title "RPi3 and 4 Audio"
+++
# RPi3 and 4 have a bunch of audio options 

Both the **Raspberry Pi 3 (BCM2837)** and **Raspberry Pi 4 (BCM2711)** offer several ways to output audio, but they differ significantly in how accessible they are from a custom operating system.

For OS development, the most interesting interfaces are **PWM, PCM/I²S, HDMI, and USB Audio**.

## 1. Hardware overview

| Interface           | Raspberry Pi 3 | Raspberry Pi 4   | Bare-metal complexity |
| ------------------- | -------------- | ---------------- | --------------------- |
| PWM audio           | Yes            | Yes              | Low                   |
| PCM / I²S           | Yes            | Yes              | Low–medium            |
| HDMI audio          | Yes            | Yes              | High                  |
| USB Audio           | Yes, USB 2.0   | Yes, USB 2.0/3.0 | High                  |
| Analog 3.5 mm jack  | Yes, via PWM   | Yes, via PWM     | Low–medium            |
| SPI audio DAC       | Yes            | Yes              | Medium                |
| Bluetooth audio     | Yes            | Yes              | Very high             |
| Dedicated audio DAC | No             | No               | —                     |

## PWM

- [x] Done

Easiest to do; supports 3.5mm audio jack output.

Both Pi 3 and Pi 4 have a hardware PWM controller with two channels.

The built-in 3.5 mm analog audio output uses PWM-based audio generation, rather than a dedicated DAC.

### Hardware

| Property          | Details                                          |
| ----------------- | ------------------------------------------------ |
| Controller        | BCM2835-compatible PWM                           |
| Channels          | 2                                                |
| Output            | Analog through onboard filtering, or PWM on GPIO |
| DMA               | Supported                                        |
| FIFO              | Supported                                        |
| Input             | No                                               |
| Registers         | Memory-mapped                                    |
| Firmware required | No, for direct PWM control                       |

The PWM peripheral can operate in serialized mode, FIFO mode, and conventional PWM modes.

For audio, you can use DMA to continuously feed samples into its FIFO.

The output is a high-frequency digital waveform whose average voltage represents the audio signal.

**Important:** Raspberry Pi's higher-quality analog audio mode involves VideoCore firmware processing. You can generate audio entirely from ARM-side bare-metal code, but don't expect identical sound quality to the official firmware implementation. [GitHub](https://github.com/raspberrypi/documentation/blob/master/documentation/asciidoc/computers/config_txt/audio.adoc)

### Register addresses

| |Pi 3|Pi 4|
|---|---|---|
|Peripheral base|`0x3F000000`|`0xFE000000`|
|PWM base|`0x3F20C000`|`0xFE20C000`|
|Clock manager base|`0x3F101000`|`0xFE101000`|

The PWM registers include:

```
PWM_CTL   = 0x00
PWM_STA   = 0x04
PWM_DMAC  = 0x08
PWM_RNG1  = 0x10
PWM_DAT1  = 0x14
PWM_FIF1  = 0x18
PWM_RNG2  = 0x20
PWM_DAT2  = 0x24
```

A basic driver would:

1. Configure the PWM clock.
2. Set the PWM range.
3. Enable FIFO mode.
4. Configure DMA or feed the FIFO manually.
5. Enable PWM output.

This is probably the shortest path to hearing a generated sine wave from your OS.

## 3. PCM / I²S — best native digital audio interface

This is the interface I'd prioritize for a proper audio subsystem.

Both chips expose a PCM controller that supports I²S and related serial audio formats.

Unlike PWM, this is a proper synchronous digital audio interface.

### Hardware capabilities

|Property|Pi 3|Pi 4|
|---|---|---|
|I²S controller|1|1|
|Playback|Yes|Yes|
|Recording|Yes|Yes|
|Full duplex|Yes|Yes|
|Channels|2 TX + 2 RX|2 TX + 2 RX|
|Sample width|8–32 bits|8–32 bits|
|Master mode|Yes|Yes|
|Slave mode|Yes|Yes|
|DMA|Yes|Yes|
|FIFO|Yes|Yes|
|PDM microphone support|Yes|Yes|

The controller supports independently configured transmit and receive channels, programmable frame lengths, and clock polarity.

See the official peripheral documentation. [Raspberry Pi Data Sheets](https://datasheets.raspberrypi.com/bcm2835/bcm2835-peripherals.pdf)

### GPIO pins

The standard 40-pin header exposes:

|GPIO|Function|Physical pin|
|---|---|---|
|GPIO18|PCM_CLK|12|
|GPIO19|PCM_FS|35|
|GPIO20|PCM_DIN|38|
|GPIO21|PCM_DOUT|40|

Select **ALT0** for these pins.

These are the same on Pi 3 and Pi 4.

You can connect an external I²S DAC, ADC, codec, or digital microphone to these signals.

One caveat: I²S does not provide a dedicated master-clock (MCLK) signal through these four pins. Some codecs require MCLK, so you'll need to supply it separately or choose a codec that doesn't require it.

### MMIO registers

The PCM controller is at:

| |Pi 3|Pi 4|
|---|---|---|
|PCM base|`0x3F203000`|`0xFE203000`|

Registers:

```
PCM_CS_A      = 0x00
PCM_FIFO_A    = 0x04
PCM_MODE_A    = 0x08
PCM_RXC_A     = 0x0C
PCM_TXC_A     = 0x10
PCM_DREQ_A    = 0x14
PCM_INTEN_A   = 0x18
PCM_INTSTC_A  = 0x1C
PCM_GRAY      = 0x20
```

The interface is quite straightforward:

```
               Your OS
                  |
                  v
            PCM samples
                  |
                  v
               DMA
                  |
                  v
             PCM FIFO
                  |
                  v
          I²S serializer
                  |
          +-------+-------+
          |       |       |
         BCLK    LRCLK   DATA
                  |
                  v
              I²S DAC
                  |
                  v
               Speakers
```

You can initially avoid DMA and write directly to `PCM_FIFO_A`, polling the FIFO status bits.

Once basic playback works, enable DMA.

Linux's driver is an excellent implementation reference:

[Linux bcm2835-i2s.c](https://github.com/torvalds/linux/blob/master/sound/soc/bcm/bcm2835-i2s.c)

The driver uses the same controller on both generations.

---

## 4. HDMI audio — considerably more complicated

Both boards support HDMI audio.

However, the implementation is substantially different from I²S.

### Raspberry Pi 3

HDMI audio is associated with the VideoCore display subsystem.

Historically, Linux accessed audio through the VideoCore firmware using VCHIQ.

This means that implementing HDMI audio independently involves understanding the GPU-side HDMI and audio pipeline, or communicating with the firmware.

It isn't simply a matter of filling a documented PCM FIFO.

### Raspberry Pi 4

The Pi 4 has a newer display architecture with two HDMI outputs.

Linux supports HDMI audio through its VC4 DRM/KMS driver infrastructure.

You can implement it without relying on the legacy firmware audio service, but you'll need to handle considerably more hardware:

- HDMI controller configuration.
- Display pipeline and audio integration.
- HDMI audio packet generation.
- Audio clock configuration.
- EDID and ELD information.
- DMA and interrupt handling.

For a custom OS, HDMI audio is a significant undertaking, especially if you don't already have a functioning HDMI display driver.

**Interesting reference:** the Circle bare-metal framework implements HDMI audio support.

[Circle audio device documentation](https://circle-rpi.readthedocs.io/en/51.1/devices/audio-devices.html)

---

## 5. USB Audio — best for external devices

USB audio is attractive because USB Audio Class devices follow standardized protocols.

The downside is that you first need a working USB host stack.

### Raspberry Pi 3

USB is provided through the Synopsys DesignWare USB 2.0 controller (DWC2).

For USB audio you'll need:

- USB host controller driver.
- USB enumeration.
- USB Audio Class support.
- Isochronous transfers.
- Audio endpoint configuration.

### Raspberry Pi 4

USB is different.

The external USB-A ports are handled through the VL805 xHCI controller, connected via PCIe.

Consequently, you'll need:

1. PCIe initialization.
2. xHCI host controller driver.
3. USB enumeration.
4. USB Audio Class driver.
5. Isochronous transfer support.

USB audio is therefore significantly more involved than I²S.

However, once you've implemented a general USB stack, USB Audio Class 1 devices are a reasonable next target.

One advantage is that USB audio interfaces often provide both playback and capture, without requiring a separate I²S codec.

---

## 6. SPI audio DACs

Both boards expose SPI controllers.

You can attach an SPI DAC and send audio samples directly.

This is technically simple, but it has limitations:

- Sample timing must be managed explicitly.
- You may need a timer or DMA.
- Standard SPI does not provide the framing and synchronization features of I²S.
- Many SPI DACs are intended for control signals rather than high-quality audio.

Nevertheless, an SPI DAC can be useful for experimenting with your audio subsystem.

---

## 7. Bluetooth audio

Both boards have Bluetooth hardware, but Bluetooth audio is not a simple hardware interface.

You'd need a substantial Bluetooth software stack:

- HCI transport.
- L2CAP.
- SDP.
- AVDTP.
- A2DP.
- Audio codecs such as SBC.

This is probably something to implement much later.

---

## 8. Important architectural differences

The Pi 3 and Pi 4 have similar legacy peripheral blocks, but different ARM-side address mappings.

For the peripherals discussed here:

|Peripheral|Pi 3|Pi 4|
|---|---|---|
|Peripheral base|`0x3F000000`|`0xFE000000`|
|GPIO|`0x3F200000`|`0xFE200000`|
|PWM|`0x3F20C000`|`0xFE20C000`|
|PCM/I²S|`0x3F203000`|`0xFE203000`|
|Clock manager|`0x3F101000`|`0xFE101000`|

The register layouts for PWM and PCM are largely compatible.

This makes it practical to implement a common driver with a configurable MMIO base address.

However, **DMA addressing differs from ARM MMIO addressing**. In particular, the peripheral bus addresses documented in the BCM manuals are not necessarily the addresses that ARM code uses to access registers.

For example, the PCM FIFO's peripheral bus address is:

```
0x7E203004
```

Whereas the ARM accesses it at:

```
Pi 3: 0x3F203004
Pi 4: 0xFE203004
```

When configuring DMA, you must use the appropriate DMA-visible bus addresses and memory aliases, not blindly reuse ARM physical addresses. The exact translation depends on the controller and memory mapping.

This distinction is particularly important on the Pi 4.

---

## 9. Documentation and implementation references

These are the resources I'd use when writing drivers.

| Resource                                                                                           | Description                                           |
| -------------------------------------------------------------------------------------------------- | ----------------------------------------------------- |
| [BCM2835 ARM Peripherals](https://datasheets.raspberrypi.com/bcm2835/bcm2835-peripherals.pdf)      | PWM, PCM, DMA, GPIO, clock registers; useful for Pi 3 |
| [BCM2711 ARM Peripherals](https://datasheets.raspberrypi.com/bcm2711/bcm2711-peripherals.pdf)      | Pi 4 peripheral documentation                         |
| [Linux I²S driver](https://github.com/torvalds/linux/blob/master/sound/soc/bcm/bcm2835-i2s.c)      | Reference implementation for PCM/I²S                  |
| [Circle bare-metal framework](https://github.com/rsta2/circle)                                     | Bare-metal drivers for PWM, I²S, HDMI, and USB audio  |
| [Circle audio documentation](https://circle-rpi.readthedocs.io/en/51.1/devices/audio-devices.html) | Supported audio devices and interfaces                |

Circle is especially interesting for your project because it implements these interfaces without Linux.

## 10. What I'd implement in your OS

Given that you're building a general-purpose OS rather than a single-purpose firmware application, I'd approach audio in three stages.

**Stage 1 — PWM**

Implement a minimal PWM driver and generate a sine wave through the analog jack. This validates your clocks, MMIO, and sample timing.

**Stage 2 — PCM/I²S**

Implement the PCM controller, initially using polling, then add DMA-backed circular buffers.

This provides the foundation for a proper audio device abstraction, including playback and capture.

**Stage 3 — USB Audio**

Once your USB stack supports isochronous transfers, implement USB Audio Class devices.

This gives your OS support for standard USB DACs, headphones, and microphones.

### One particularly useful distinction

There are really two different categories of audio hardware here:

**Hardware that consumes PCM samples directly:**

- PCM/I²S
- USB Audio
- HDMI audio (through its more complex display/audio subsystem)

**Hardware that requires converting samples into a waveform:**

- PWM
- SPI DACs (depending on the DAC)

For an OS-level audio subsystem, I would design around PCM sample streams and let individual device drivers handle transport and conversion.

That architecture can eventually support all of these devices without exposing Raspberry Pi-specific details to applications.

**One final consideration:** if your immediate goal is to produce sound through the Pi's existing 3.5 mm jack without external hardware, PWM is the practical starting point. If you want both recording and playback with reliable sample timing, I²S plus an external codec is the better foundation.

# Raspberry Pi 5: audio hardware changes

The **Raspberry Pi 5 is substantially different from the Pi 3 and Pi 4**, particularly for bare-metal OS development.

The biggest change is that most peripheral I/O has moved from the Broadcom SoC to a separate **RP1 south bridge**, connected over PCIe.

For audio, this means:

- **No built-in 3.5 mm analog audio jack.** The Pi 5 removed the analog output available on Pi 3 and Pi 4.
- **I²S is still available**, but its controller is in RP1 rather than the BCM2835-compatible peripheral block.
- **PWM is still available**, but it no longer provides a convenient onboard analog audio output.
- **HDMI audio is available** through the BCM2712 display subsystem.
- **USB Audio is available** through the RP1 USB controllers.

The practical consequence is that **you need PCIe and RP1 initialization to access I²S, PWM, or the external USB ports on a Pi 5**.

That is a considerably larger prerequisite than on Pi 3/4, where you can start writing to the PCM or PWM registers almost immediately.

## 1. I²S: a significant upgrade

The Pi 5 has **three Synopsys DesignWare I²S controllers**, replacing the single Broadcom PCM/I²S controller.

|Feature|Pi 3/4|Pi 5|
|---|---|---|
|Controller IP|Broadcom PCM|Synopsys DesignWare I²S|
|Controllers|1|3|
|Clock master|Yes|I²S0|
|Clock slave|Yes|I²S1, I²S2|
|Stereo data lanes|1|Up to 4|
|Maximum channels|2 playback + 2 capture|Up to 8 playback + 8 capture|
|DMA|Broadcom DMA|RP1 DMA|
|FIFO|Yes|16 entries per channel FIFO|
|Register compatibility|BCM2835 family|Completely different|

The distinction between clock master and slave is important: unlike Pi 3/4, you cannot switch the same controller between the two roles. RP1 has separate instances for them.

The multiple data lanes are particularly interesting: you can connect an 8-channel DAC using four parallel stereo I²S streams sharing the same clocks.

Sources: [RP1 datasheet](https://datasheets.raspberrypi.com/rp1/rp1-peripherals.pdf), [Raspberry Pi I²S guide](https://pip-assets.raspberrypi.com/categories/1259-audio-camera-and-display/documents/RP-009699-WP-1-Using%20the%20I2S%20peripherals%20on%20Raspberry%20Pi%20SBCs.pdf). [Raspberry Pi Data Sheets](https://datasheets.raspberrypi.com/rp1/rp1-peripherals.pdf)

### Register addresses

These are **RP1 internal bus addresses**, not directly usable ARM physical addresses:

|Controller|RP1 address|
|---|---|
|I²S0|`0x400A0000`|
|I²S1|`0x400A4000`|
|I²S2|`0x400A8000`|

In the standard Pi 5 Linux mapping, I²S0 appears at:

```
0x1F000A0000
```

However, for your OS, the proper approach is to discover the RP1 PCIe BAR mapping and derive peripheral addresses from it.

The Linux device tree describes I²S0 using:

```
i2s@a0000 {
    compatible = "snps,designware-i2s";
    reg = <0xc0 0x400a0000 0x0 0x1000>;

    clocks = <&rp1_clocks RP1_CLK_I2S>;
    clock-names = "i2sclk";

    dmas = <&rp1_dma RP1_DMA_I2S0_TX>,
           <&rp1_dma RP1_DMA_I2S0_RX>;
    dma-names = "tx", "rx";
};
```

See [rp1.dtsi](https://github.com/raspberrypi/linux/blob/rpi-6.18.y/arch/arm64/boot/dts/broadcom/rp1.dtsi). [GitHub](https://github.com/raspberrypi/linux/blob/rpi-6.18.y/arch/arm64/boot/dts/broadcom/rp1.dtsi)

## 2. PWM and analog audio

The Pi 5 retains PWM functionality, but there are two distinct facilities worth distinguishing:

**General-purpose PWM:** RP1 provides PWM controllers for GPIO waveforms. These are not register-compatible with the old Broadcom PWM block.

**Audio-specific hardware:** RP1 also contains a delta-sigma PWM audio output block.

That second facility is easy to overlook. It means the Pi 5 does have dedicated hardware for generating analog-style audio waveforms, even though the board has no analog audio jack.

RP1 additionally provides a **PDM microphone clock generator and stereo bitstream input**, which is another interesting option for recording without an external I²S codec. [Raspberry Pi](https://www.raspberrypi.com/documentation/computers/io-controllers.html)

For bare-metal development, though, I²S is better documented and has a more established driver implementation.

## 3. HDMI audio

The Pi 5 has two micro-HDMI outputs supporting audio.

HDMI is handled by the BCM2712 display subsystem, not by RP1's I²S controllers.

This makes HDMI audio a separate driver problem from the RP1 peripherals.

The complexity remains comparable to Pi 4: you need to initialize the display/audio pipeline and configure the HDMI audio transport.

Unlike I²S, this isn't an interface I'd implement before the rest of the display subsystem.

## 4. USB audio

Pi 5's external USB ports are managed by RP1, which contains two USB host controllers.

Each controller provides one USB 2.0 and one USB 3.0 port.

These are xHCI-based interfaces, so a reasonably generic xHCI driver is useful here.

The important difference from Pi 4 is their location:

| |Pi 4|Pi 5|
|---|---|---|
|External USB host|VL805|RP1|
|Connection|PCIe|RP1 over PCIe|
|Host interface|xHCI|xHCI|
|USB audio class|Standard USB|Standard USB|

The USB Audio Class driver itself can be shared between Pi 3, 4, and 5. The host-controller and bus-enumeration layers differ.

## 5. What this means for your OS architecture

I'd separate audio into three layers:

```
                    Audio subsystem
                           |
                 PCM stream abstraction
                           |
            +--------------+--------------+
            |              |              |
          I²S             PWM           USB Audio
            |              |              |
     +------+------+       |       +------+------+
     |             |       |       |             |
 BCM2835 PCM   RP1 I²S   PWM     DWC2          xHCI
   Pi 3/4       Pi 5    Pi 3/4/5  Pi 3       Pi 4/5
                   |       |
                   +---+---+
                       |
                  RP1 / PCIe
```

For Pi 5 specifically, your dependency chain for I²S looks approximately like:

```
BCM2712 PCIe root complex
    |
    +-- PCIe link initialization
    |
    +-- RP1 discovery and BAR mapping
            |
            +-- RP1 clock controller
            |
            +-- RP1 GPIO / pinmux
            |
            +-- RP1 DMA controller
            |
            +-- Synopsys DesignWare I²S
                    |
                    +-- Audio codec
```

You can initially skip DMA and use FIFO interrupts or polling to reduce the implementation effort.

### Useful implementation references

The two most relevant drivers are:

- [Linux DesignWare I²S](https://github.com/torvalds/linux/blob/master/sound/soc/dwc/dwc-i2s.c) — the controller driver.
- [RP1 peripheral definitions](https://github.com/raspberrypi/linux/blob/rpi-6.18.y/arch/arm64/boot/dts/broadcom/rp1.dtsi) — addresses, DMA channels, clocks, and interrupts.

The [RP1 peripheral datasheet](https://datasheets.raspberrypi.com/rp1/rp1-peripherals.pdf) is also unusually useful for bare-metal development: it documents the I²S instances and their configurations.

**Bottom line:** Pi 5 is a better platform for sophisticated I²S audio, especially multichannel playback and capture. But Pi 3/4 are substantially easier if your immediate goal is to generate sound directly from a kernel without first implementing PCIe and a southbridge driver.

# alsa parameters reference

#skype  #work #alsa

## Setting parameters
We mentioned above that there are number of parameters that need to be set in order for an audio interface to do its job. However, because your program will not actually be interacting with the hardware directly, but instead with a device driver that controls the hardware, there are really two distinct sets of parameters:

## Hardware Parameters
These are parameters that directly affect the hardware of the audio interface.

### Sample rate
This controls the rate at which either A/D/D/A conversion is done, if the interface has analog I/O. For fully digital interfaces, it controls the speed of the clock used to move digital audio data to/from the outside world. On some interfaces, other device-specific configuration may mean that your program cannot control this value (for example, when the interface has been told to use an external word clock source to determine the sample rate).

### Sample format
This controls the sample format used to transfer data to and from the interface. It may or may not correspond with a format directly supported by the hardware.

### Number of channels
Hopefully, this is fairly self-explanatory.

### Data access and layout
This controls the way that the program will deliver/receive data from the interface. There are two parameters controlled by 4 possible settings. One parameter is whether or not a "read/write" model will be used, in which explicit function calls are used to transfer data. The other option here is to use "mmap mode" in which data is transferred by copying between areas of memory, and API calls are only necessary to note when it has started and finished.

The other parameter is whether the data layout will be interleaved or non-interleaved.

### Interrupt interval
This determines how many interrupts the interface will generate per complete traversal of its hardware buffer. It can be set either by specifying a number of periods, of the size of a period. Since this determines the number of frames of space/data that have to accumulate before the interface will interrupt the computer. It is central in controlling latency.

### Buffer size
This determines how large the hardware buffer is. It can be specified in units of time or frames.

## Software Parameters
These are parameters that control the operation of the device driver rather than the hardware itself. Most programs that use the ALSA Audio API will not need to set any of these; a few will need set a subset of them.

### When to start the device
When you open the audio interface, ALSA ensures that it is not active - no data is being moved to or from its external connectors. Presumably, at some point you want this data transfer to begin. There are several options for how to make this happen.

The control point here the **start threshold**, which defines the number of frames of space/data necessary to start the device automatically. If set to some value other than zero for playback, it is necessary to prefill the playback buffer before the device will start. If set to zero, the first data written to the device (or first attempt to read from a capture stream) will start the device.

You can also start the device explicitly using snd_pcm_start, but this **requires buffer prefilling** in the case of the playback stream. If you attempt to start the stream without doing this, you will get -EPIPE (\==xrun) as a return code, indicating that there is no data waiting to deliver to the playback hardware buffer.

### What to do about xruns
If an xrun occurs, the device driver may, if requested, take certain steps to handle it. Options include stopping the device, or silencing all or part of the hardware buffer used for playback.

**the stop threshold**
if the number of frames of data/space available meets or exceeds this value, the driver will stop the interface.
**the silence threshold**
if the number of frames of space available for a playback stream meets or exceeds this value, the driver will fill part of the playback hardware buffer with silence.
**silence size**
when the silence threshold level is met, this determines how many frames of silence are written into the playback hardware buffer

### Available minimum space/data for wakeup
Programs that use `poll(2)` or `select(2)` to determine when audio data may be transferred to/from the interface may set this to control at what point relative to the state of the hardware buffer, they wish to be woken up.
*(avail_min)*

### Transfer chunk size
this determines the number of frames used when transferring data to/from the device hardware buffer.

There are a couple of other software parameters.
