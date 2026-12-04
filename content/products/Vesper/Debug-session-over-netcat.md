+++
draft #true
title "Merge me"
+++

```
$ nc localhost 4444

reset init
targets bcm2711.a72.0
halt
load_image /Users/berkus/Hobby/Metta/vesper/target/nucleus.bin 0x80000 bin
reg pc 0x80000
step
> bp ADDR SIZE [hw]
resume

bp 0x81760 4 hw # kmain
bp 0x8008c 4 hw # reset

$ gdb

target extended-remote :5555
monitor reset 0x80000
load
x 0x8d000 (WAIT_FLAG)


// After some isb/dsb and tlbi stuff added:

Page Descriptor  511 at 0x001ff000 -> 0x001ff000, C   RW PXN
[!] KERNEL synchronous exception happened.
      ESR_EL1: 0x02000000 (syndrome)
           EC: 0b0000 (cause) -- Unknown
      FAR_EL1: 0x00000000000000 (location)
        Stack: 0x000000600003c5
      ELR_EL1: 0x0008205c
      x00: 0000000000000000    x01: 0000000000000000
      x02: 000000000008c06c    x03: 0000000000000001
      x04: 0000000000086d4c    x05: 000000000007fbba
      x06: 0000000000000006    x07: 0000000000000000
      x08: 0000000000000000    x09: 0000000000001124
      x10: 00000064b59f351f    x11: 0000000000000300
      x12: 0000000000000001    x13: 0000000000000080
      x14: 000000000000000a    x15: 0000000000000030
      x16: 000000000007fb3b    x17: 4c071701adc9ab97
      x18: 678c4ea7175abef6    x19: 56800e610b008002
      x20: 000000000008a4e8    x21: 00000000000885e8
      x22: 000000000007fcf8    x23: 0000000000200000
      x24: 000000000007fd60    x25: 000000000008c140
      x26: 000000000007ff00    x27: 0000000000000200
      x28: 000000000008c170    x29: 0000000000000002
      x30: 0000000000090000    x31: 0000000000081fa0
      Incrementing ELR_EL1 by 4 to continue with the first instruction after the exception!
      ELR_EL1 modified: 0x00082060
      Returning from exception...
```
