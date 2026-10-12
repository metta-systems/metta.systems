+++
title "Interrupts"
aliases "/products/Vesper/interrupts/"
+++

- [ ] Implement HAL for interrupt controllers
    - [x] Implement old RPi2/3 style controller
    - [x] Implement RPi4 GICv2
       - [ ] GIC architecture specification
         - [ ] Distributor config
         - [ ] CPU core interrupt config
         - [ ] mmio banks
         - [ ] "FIQ is often reserved for secure interrupt sources. In earlier architecture versions, FIQ and IRQ were used to denote high and standard interrupt priority, but this is not the case in ARMv8-A."
         - [ ] The number of physical interrupt identifier bits that are supported is indicated by `ICC_CTLR_EL1.IDbits`
         - [ ] At any time, the connected PE can determine the:
           • INTID of its highest priority pending interrupt, by reading ICC_HPPIR0_EL1 or ICC_HPPIR1_EL1.
           • The running priority of the CPU interface by reading ICC_RPR_EL1.
         • The [[Interrupts#Priority drop|priority drop]] and deactivation can be performed as a single operation or can be split, as defined by ICC_CTLR_EL1.EOImode
 - [x] Implement interrupts support
    - [x] Timer interrupt
    - [x] Serial interrupt
    - [ ] http://infocenter.arm.com/help/index.jsp?topic=/com.arm.doc.den0024a/ch10s05.html
    - [ ] VBAR_EL0 and VBAR_EL1

## Activation

The interrupt handler reads ICC_IAR0_EL1 for Group 0 interrupts, and ICC_IAR1_EL1 for Group 1 interrupts, in the corresponding CPU interface to acknowledge the interrupt. This read returns either:
  • The INTID of the highest priority pending interrupt, if that interrupt is of sufficient priority for it to be signalled to the PE. This is the normal response to an interrupt acknowledge.
  • Under certain conditions, an INTID that indicates a special interrupt number, see INTIDs on page 2-31.
Whether a read of ICC_IAR0_EL1 and ICC_IAR1_EL1 returns a valid INTID depends on:
  • Which of the two registers is accessed.
  • The Security state of the PE.
  • Whether there is a pending interrupt of sufficient priority to be signalled to the PE, and if so, whether:
	— The highest priority pending interrupt is a Secure Group 1 or a Non-secure Group 1 interrupt.
	— Interrupt signalling is enabled for that interrupt group.
  • The Exception level at which the PE is executing.

• The effects of reading ICC_IAR0_EL1 and ICC_IAR1_EL1 on the state of a returned INTID are not guaranteed to be visible until after the execution of a `DSB`.

## Priority drop

After an interrupt has been acknowledged, a valid write to ICC_EOIR0_EL1 for Group 0 interrupts, or a valid write to ICC_EOIR1_EL1 for Group 1 interrupts, results in a priority drop.

A valid write to ICC_EOIR0_EL1 or ICC_EOIR1_EL1 to perform a priority drop is required for each acknowledged interrupt, even for LPIs which do not have an active state. A priority drop must be performed by the same PE that activated the interrupt.
