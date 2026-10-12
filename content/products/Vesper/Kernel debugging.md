+++
draft #true
title "Merge me"
+++

- [ ] Read about openocd AHB-AP configuration on cortex_a, for doing side reads on memory (for RTT)
   - [ ] JLink should be able to do this for sure?
   - [ ] They also mentioned slow-mode where target is halted, memory is read and target is resumed
     - [ ] Should work -- quick one did NOT work, need to investigate.
	 - [ ] try this with hs-probe over swd?
- [ ] Test all new ideas with ProbeRS over RustyProbe and possible RTT/defmt support there.

- GDB issues may be caused by invalid ELF files - is LLD behaving bad there?
