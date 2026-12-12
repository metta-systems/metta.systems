+++
title "Translation Tables"
weight 62
+++

Topic: How to achieve "universal" translation tables management.



Need to devise a good abstraction for flexible memory translation tables.

Need to support AArch64 and x86-64 at the very least and be flexible enough for other format of tables.

- [ ] Adaptive to page (granule) size.
    - [ ] Possible to use different granules in different AS halves.
- [ ] Adaptive to multiple levels of translation.
- [ ] Type-safe.

```mermaid
graph TD;
A(Kernel mapping);
B(Process memory);
C(Kernel view);
D(Physical memory);
A-->D;
B-->D;
C-->D;
```

Lower half:
Process memory: separate mapping for each process, but using single-address-space (non-repeating addresses).

Upper half:
Kernel mapping: kernel code and r/o data ONLY.
Kernel view: entire physical memory is mapped read/write for the kernel to access and manipulate.

## ARMv8 mappings

[Useful articles](https://github.com/codingbelief/arm-architecture-reference-manual-for-armv8-a/blob/master/en/chapter_d4/d42_6_the_vmsav8-64_translation_table_format.md)

Granule size _and_ VA space size play role; e.g. Granule size 64kb and 42 bit address space give only 1 translation table.
- In all cases, the first level of table (Stage1) is omitted if the VA input range is restricted to 39 bits.

In 64k granule there is no Level 0 translation, but we need to start somewhere, so Stage 1 exists and we skip Stage 4 instead.

L0 = S1
L1 = S2
L2 = S3
L3 = S4

| Granule size | 4k                                      | 16k                                       | 64k                                        |
| ------------ | --------------------------------------- | ----------------------------------------- | ------------------------------------------ |
| Stage 1      | MASK=9,SHIFT=39<br><br>S2 table only    | MASK=1,SHIFT=47<br><br>S2 table only      | MASK=5,SHIFT=42<br><br>S2 \|\| 4T block    |
| Stage 2      | MASK=9,SHIFT=30<br><br>S3 \|\| 1G block | MASK=11,SHIFT=36<br><br>S3 table only     | MASK=13,SHIFT=29<br><br>S3 \|\| 512M block |
| Stage 3      | MASK=9,SHIFT=21<br><br>S4 \|\| 2M block | MASK=11,SHIFT=25<br><br>S4 \|\| 32M block | MASK=13,SHIFT=16<br><br>64K block only     |
| Stage 4      | MASK=9,SHIFT=12<br><br>4K block only    | MASK=11,SHIFT=14<br><br>16K block only    | --N/A--                                    |
| Final page   | MASK=12,SHIFT=0                         | MASK=14,SHIFT=0                           | MASK=16,SHIFT=0                            |

> i might want to `impl Stage1<Granule16k> for [u64;2]`
> which shall yield also `impl TableOnly for [u64;2]` (or maybe impl that too manually?) -- because on mips Stage1 can has a Block too

_Level 0_ (Stage 1) descriptors can only output the address of a Level 1 table.
_Level 3_ (Stage 4) descriptors cannot point to another table and can only output block addresses.

Descriptors:
`________x0` = invalid
`________01` = block entry (level 1 and level 2)
`________11` = next level table (level 0, 1, 2)
`________11` = block entry (level 3) - _is `___01` invalid at level 3?_ 

```
trait TableOnly {
    type NextTable;
    fn next_table(&self, virt: VirtAddr) -> Self::NextTable;
}

trait BlockOnly {
    type Block;
    fn block(&self, virt: VirtAddr) -> Self::Block;
}

trait TableOrBlock: TableOnly, BlockOnly {}
```

![ARM VMSAv8 32](../image/ARM-VMSAv8-32.png)

![ARM VMSAv8 64](../image/ARM-VMSAv8-64.png)

![ARM 4-level paging](../image/ARM-4-level-paging.png)

![ARM 3-level paging](../image/ARM-3-level-paging.png)

## x86_64 mappings

PML4 in 64 bits -- 48 bit VA -> 52 bit PA (256TB VA)
PML5 if enabled (5 stages!) -- 57 bit VA -> 52 bit PA (128PB VA)

PML5 -> Stage1
PML4 -> Stage2
PDPT -> Stage3
PD -> Stage4
PT -> Stage5

PML4 -> Stage1
PDPT -> Stage2
PD -> Stage3
PT -> Stage4

1GB blocks from PDPT
2MB blocks from PD
4KB blocks from PT


| Paging scheme | 4-level paging                          | 5-level paging                            |
| ------------- | --------------------------------------- | ----------------------------------------- |
| Stage1        | MASK=9,SHIFT=39<br><br>S2 table only    | MASK=9,SHIFT=48<br><br>S2 table only      |
| Stage2        | MASK=9,SHIFT=30<br><br>S3 \|\| 1G block | MASK=9,SHIFT=39<br><br>S3 \|\| 512G block |
| Stage3        | MASK=9,SHIFT=21<br><br>S4 \|\| 2M block | MASK=9,SHIFT=30<br><br>S4 \|\| 1G block   |
| Stage4        | MASK=9,SHIFT=12<br><br>4K block only    | MASK=9,SHIFT=21<br><br>S5 \|\| 2M block   |
| Stage5        | -- N/A --                               | MASK=9,SHIFT=12<br><br>4K block only      |
| Final page    | MASK=12,SHIFT=0                         | MASK=12,SHIFT=0                           |

![Intel 4-level paging](../image/Intel-4-level-paging.png)

## RISC-V mappings

[Some descriptions together with a Rust OS](https://osblog.stephenmarz.com/ch3.2.html)

There are always 3 translation levels above page level.
Any level can contain block pointers!
Index size is 9 bits for each level.

Level2 (or higher) -> Stage1
Level1 -> Stage2
Level0 -> Stage3

(VPN - virtual page number)

VPN[0] = vaddr[20:12]
VPN[1] = vaddr[29:21]
VPN[2] = vaddr[38:30]

physical addresses in the table entries:

PPN[0] = paddr[20:12]
PPN[1] = paddr[29:21]
PPN[2] = paddr[55:30] // 26 bits

> The memory management has different modes. HiFive Unleashed uses the `Sv39` mode, which means the virtual addresses are 39-bits. Virtual addresses in this case cannot explore all 64-bits of memory space. Others are `Sv32` for 32-bit virtual addresses and `Sv48` for 48-bit virtual addresses.

Sv32 has 2 stages, Sv39 has 3 stages, Sv48 has 4 stages:

![RISC-V Sv32 memory mode](../image/RISC-V-Sv32-memory-mode.png)

![RISC-V Sv39 memory mode](../image/RISC-V-Sv39-memory-mode.png)

![RISC-V Sv48 memory mode](../image/RISC-V-Sv48-memory-mode.png)

| Mode       | Sv32                                     | Sv39                                    | Sv48                                      |
| ---------- | ---------------------------------------- | --------------------------------------- | ----------------------------------------- |
| Stage1     | MASK=10,SHIFT=22<br><br>S2 \|\| 4M block | MASK=9,SHIFT=30<br><br>S2 \|\| 1G block | MASK=9,SHIFT=39<br><br>S2 \|\| 512G block |
| Stage2     | MASK=10,SHIFT=12<br><br>4K block only    | MASK=9,SHIFT=21<br><br>S3 \|\| 2M block | MASK=9,SHIFT=30<br><br>S3 \|\| 1G block   |
| Stage3     | -- N/A --                                | MASK=9,SHIFT=12<br><br>4K block only    | MASK=9,SHIFT=21<br><br>S4 \|\| 2M block   |
| Stage4     | -- N/A --                                | -- N/A --                               | MASK=9,SHIFT=12<br><br>4K block only      |
| Final page | MASK=12,SHIFT=0                          | MASK=12,SHIFT=0                         | MASK=12,SHIFT=0                           |

## MIPS mappings

<https://docs.rs/mips/0.2.1/mips/paging/index.html>

@sa [Mapper trait](https://docs.rs/mips/0.2.1/mips/paging/trait.Mapper.html)

## Some more esoteric mapping?

PowerMac with PowerPC!

![PowerPC MMU diagram](../image/PowerPC-MMU-diagram.png)
