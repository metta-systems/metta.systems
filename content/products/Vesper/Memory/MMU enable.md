+++
draft #true
title "Merge me"
+++

#todo sort and cleanup this file…

- [x] need device data map to skip MMIO areas

- [x] MMU tables - because we need separate memspaces for kernel and userspace
	- [x] Map over available RAM sensibly
    - [ ] 16Kb granule sizes support

# MMU init

- rpi3 arm64 kernel is loaded to 0x80000
- kernel stack (at first) is between 0x0 and 0x80000
- everything after kernel load end until the framebuffer’s start is fair game

phys mem is just 1..8Gb (this should be in DTB)
- can't be simply tested because phys mem is patched in the DTB by the bootloader. Verify.

 - [ ] Condense all structures for MMU into mmu.rs at first, then we'll split as needed.

 - [ ] NB: MUST map fault tables! (as code)
 - [ ] detect maximum supported "negative" VA - use TCR_EL1.T1SZ for this
   - [ ] lets hardcode TxSZ to 16, this gives full 48-bit VA as we want.
 - [ ] calculate VA range to cover entire RAM
 - [ ] remember offset in PHYSICAL_MEMORY_OFFSET
 - [ ] Better: map ram at the beginning of kernel va, with a randomized offset? ttt will write offset into the kernel elf, the init thread will read dtb and allocate enough ram mappings. This shall happen after kernel is mapped high by the boot code. Kernel is mapped to the END of high VA, because we know the kernel size. 
   - [ ] Map entire physical memory to `0xffff_f000_0000_0000 + small random offset = 0xffff_f000_0000_f000`
     - [ ] Take virtual address space bitness into account
     - [ ] Use huge pages (2MiB) to make this mapping efficient (512 pages should map entire RPi RAM)
     - [ ] Make this accessible only in EL1
 - [ ] detect maximum granule size
 - [ ] calculate phys map table size
   - [ ] presumably, we can't just map two 512Mb pages because we also need to have correct physical memory attributes! i.e. this area includes MMIO and GPU framebuffer, too. As well as DMA-allocator memory that needs non-caching access. So, kernel side view of this should actually match user-side view and have the same mapping attributes...
   - [x] #todo play an experiment in building an actual kernel memory map from the DTB and kernel location
   - [ ] map all non-kernel-code space as Execute Never for safety
 - [x] Implement paging subsystem (`static MMU: NullLock<...>`)
   - [x] Page control system, initial page allocator, pages for kernel and userspace
   - [x] Map all available memory in kernel (?), but nothing in EL0 by default.
   - [ ] MappedPageTable - see Mapper traits in x86_64 crate

 - [x] introduce special type for kernel-side access to phys mem?
   - [ ] privileged code that doesn't manipulate other processes phys mem should work as usual
   - [ ] privileged code that manipulates page tables and other things should use this Mapped type
   - [ ] let v = KernelVirtAddr(phys.as_u64()) = VirtAddr(phys.as_u64() + PHYSICAL_MEMORY_OFFSET);
   - [ ] disallow dereferencing PhysAddr's at all?

   - [ ] TCR_EL1.T0SZ for lower VA range "size"
   - [ ] TCR_EL1.T1SZ for upper VA range "size"

The Translation Control Register TCR_EL1 defines the exact number of most significant bits that are checked. TCR_EL1 contains the size fields T0SZ\[5:0] and T1SZ\[5:0]. The integer in the field gives the number of the most significant bits that must be either all 0s or all 1s

 - [ ] D5.1.4 Address tagging for top 8 bits of VA (ARMv8.3)
 - [ ] Possible errors in programming the translation table registers (page D5-2432)
 - [ ] https://stackoverflow.com/questions/14460752/linux-kernel-arm-translation-table-base-ttb0-and-ttb1#16680638
 - [ ] ? PA sizes - When the value of ID_AA64MMFR0_EL1.PARange indicates that the implementation does not support a 52 bit PA size...

---

# Completed

- [x] map entire RAM through TTBR1 - @sa [[Memory translation tables]]
- [x] ttt doesnt know target machine ram size so we need to do it from init thread on start??
- [x] read and parse device tree data - also init thread’s job
- [x] map only kickstart and boot_info structures through TTBR0
- [x] ttt should know about init thread and userspace processes area to set up lower tables too. 
- [x] Allocate initial page tables
- [x] Create kernel's own mapping (TTBR_EL1)
- [x] Map kernel to higher-half
 - [x] allocate phys map table
   - [x] need bump_allocator for frames?
   - [x] need initial memory map - from dtbs? in the future
 - [x] fill in mappings for RAM
 - [x] activate TTBR1
 - [x] TTBR0_EL1 - for lower VA range
 - [x] TTBR1_EL1 - for upper VA range (negative space, kernel space)
