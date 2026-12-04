+++
title "aarch64 registers"
+++

ID_AA64MMFR1_EL1

HAFDBS, bits \[3:0]
From ARMv8.1:
Hardware updates to Access flag and Dirty state in translation tables. Defined values are:
`0b0000` Hardware update of the Access flag and dirty state are not supported.
`0b0001` Hardware update of the Access flag is supported.
`0b0010` Hardware update of both the Access flag and dirty state is supported.
All other values are reserved.
ARMv8.1-TTHM implements the functionality identified by the values `0b0001` and `0b0010`. From ARMv8.1, the permitted values are `0b0000`, `0b0001`, and `0b0010`.
Otherwise:


ID_AA64PFR0_EL1



Unsupported atomic hardware update fault, if TTHM; otherwise reserved.
 - TTHM checked by ID_AA64MMFR1_EL1.HAFDBS


ARMv8.1-TTHM, Hardware management of the Access flag and dirty state
