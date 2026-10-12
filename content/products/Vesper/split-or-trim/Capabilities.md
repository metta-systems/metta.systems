+++
draft #true
title "Merge me"
+++

 - [x] Rust implementation of capabilities - ?
   - [x] Need to implement in kernel entries storage and lookup
   - [x] cte = cap table entry (a cap_t plus mdb_node_t)
   - [-] mdb = ? (mdb_node_new)
   - [-] sameObjectAs()

- $ [Object-capability model](https://en.m.wikipedia.org/wiki/Object-capability_model)

- $ [A Rust-based userland which also adds compile-time assurances to seL4 development.](https://github.com/auxoncorp/ferros)

- $ Grains (Virtual Actors model) [Orleans Grains](https://learn.microsoft.com/en-us/dotnet/orleans/overview) on [GitHub](https://github.com/dotnet/orleans)

- ? See [Rux](https://github.com/sorpaas/rux/tree/master) for Rust capabilities implementation.

- $ Hydra's type managers can be useful for components system (Nemesis style).

Capability allows execution of a particular call context. Some of the contexts are provided by the kernel and form kernel syscalls space. Low level syscalls are implemented as separate entities, other syscalls are implemented via capability invocations.

[[Barrelfish]] has only two levels of CNodes:
```cpp
    case ObjType_L1CNode:
    case ObjType_L2CNode:
```

- [Levy's book](https://homes.cs.washington.edu/~levy/capabook/)
- [Capability-based security - Wikipedia](https://en.wikipedia.org/wiki/Capability-based_security)
- [The Apartment](http://www.cap-lore.com/CapTheory/Apart.html)
- [Capabilities - Poplar OS](https://github.com/IsaacWoods/poplar/blob/6cd4113e9e50c8d9cb0bbac8888062e8200ceab1/book/userspace/capabilities.md?plain=1) 
- [Lightweight Capability Domains :: LIBCAP / Home](https://web.archive.org/web/20161211015909/https://www.cs.utah.edu/~aburtsev/lcd-doc/index.php?n=LIBCAP.Home)
- [Capabilities | seL4 docs](https://docs.sel4.systems/Tutorials/capabilities.html)
- Gabriel Parmer | The George Washington University | School of Engineering and Applied Science
    - [Capability-based OS Design](https://www2.seas.gwu.edu/~gparmer/posts/2016-04-06-capability-based-design.html)
    - [Composite Component Invocations](https://www2.seas.gwu.edu/~gparmer/posts/2016-01-17-composite-component-invocation.html)
    - [composite/capinv.c at ppos · gwsystems/composite](https://github.com/gwsystems/composite/blob/ppos/src/kernel/capinv.c)

Original capabilities paper:
- [Dennis And Van Horn](https://wiki.c2.com/?DennisAndVanHorn)

![[Programming semantics for multiprogrammed computations, J.Dennis and E.C. Van Horn.pdf]]

- [KeyKOS Architecture-Major microkernel features](http://www.cap-lore.com/CapTheory/KK/Arch/Major.Micro.html)
- [Differences Between Coyotos and EROS — A Quick Summary](https://web.archive.org/web/20160427231521/http://www.coyotos.org/docs/misc/eros-comparison.html)

Additional fast capability system papers about EROS (successor of KeyKOS):
[[EROS A Capability System]]
![[EROS A Capability System.pdf]]

![[EROS A fast Capability System.pdf]]
