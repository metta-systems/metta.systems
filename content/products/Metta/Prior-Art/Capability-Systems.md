+++
title "Capability systems"
description "A survey of capability-based operating systems and how they differ."
+++

## What Are Capabilities?

A **capability** is an unforgeable token that combines:

1. A reference to a resource (object identifier)
2. A set of access rights (permissions for operations)

Possessing a capability grants the authority to perform specified operations on a resource. This contrasts with Access Control Lists (ACLs) where the resource checks a list to see if the requestor is authorized.

```
┌─────────────────────────────────────────────────────────────┐
│                    Capability Model                         │
│                                                             │
│   Process A           Capability              Resource      │
│   ┌───────┐         ┌──────────────┐        ┌─────────┐     │
│   │       │────────►│ object_id    │───────►│         │     │
│   │       │         │ rights: R,W  │        │  File   │     │
│   └───────┘         └──────────────┘        └─────────┘     │
│                                                             │
│   vs ACL Model:                                             │
│                                                             │
│   Process A         Resource + ACL                          │
│   ┌───────┐        ┌─────────────────┐                      │
│   │ id=A  │───────►│ File            │                      │
│   └───────┘        │ ACL: A→RW, B→R  │                      │
│                    └─────────────────┘                      │
└─────────────────────────────────────────────────────────────┘
```


## Complete List of Capability-Based Operating Systems

### Historical / Hardware-Based (1970s-1980s)

|System|Era|Hardware|Key Features|
|---|---|---|---|
|**CAP (Cambridge)**|1970s|Custom|First university capability machine|
|**Plessey System 250**|1970s|Custom multiprocessor|First commercial capability system|
|**Hydra (CMU)**|1970s|C.mmp|User-defined types, amplification|
|**Intel iAPX 432**|1981|Custom x86 variant|Hardware capability enforcement|
|**IBM System/38**|1978|Custom|Single-level storage, capability pointers|

### Persistent Capability Systems (KeyKOS Family)

|System|Era|Status|Key Features|
|---|---|---|---|
|**GNOSIS**|1970s|Historical|Tymshare, foundation for KeyKOS|
|**KeyKOS**|1980s|Historical|IBM S/370, orthogonal persistence, meters|
|**EROS**|1991-2005|Research|Clean-room KeyKOS reconstruction|
|**CapROS**|2005-present|Active|Commercial successor to EROS|
|**Coyotos**|2005+|Stalled|Formal verification attempt|

### L4 Family Microkernels

|System|Era|Status|Key Features|
|---|---|---|---|
|**L4/Fiasco**|1990s|Active|Dresden, C++ kernel|
|**Fiasco.OC**|2008+|Active|Object capabilities, L4Re framework|
|**OKL4**|2006-2012|Commercial|Mobile deployments (billions of devices)|
|**seL4**|2009+|Active|Formally verified, open source|
|**NOVA**|2010+|Active|Dresden, virtualization focus|

### Modern Capability Systems

|System|Era|Status|Key Features|
|---|---|---|---|
|**Barrelfish**|2009+|Research|ETH/Microsoft, multikernel|
|**Composite**|2008+|Research|GWU, resource tables, user-level scheduling|
|**Fuchsia/Zircon**|2016+|Production|Google, handles, deployed on Nest Hub|
|**Redox OS**|2015+|Active|Rust, Unix-like, scheme-based IPC|
|**Genode**|2008+|Active|Framework supporting multiple kernels|

---

## Detailed System Profiles

### seL4 (Formally Verified Microkernel)

**Origin:** NICTA/Data61, Australia (now seL4 Foundation)  
**Language:** C, Haskell spec  
**Status:** Production, open source (GPLv2)

**Key Characteristics:**

- First OS kernel with complete formal verification (2009)
- Capability-based access control with CNodes
- Untyped memory model (user controls kernel memory)
- ~10,000 lines of C code
- Used in military drones (DARPA HACMS), automotive (Nio)

**Capability Model:**

```
┌──────────────────────────────────────────────────────────┐
│ seL4 Capability Structure                                │
│                                                          │
│  CNode (Capability Node)                                 │
│  ┌────┬────┬────┬────┬────┐                              │
│  │cap0│cap1│cap2│... │capN│                              │
│  └─┬──┴─┬──┴────┴────┴────┘                              │
│    │    │                                                │
│    │    └──► Endpoint (IPC)                              │
│    └──────► TCB (Thread Control Block)                   │
│                                                          │
│  Untyped Memory → Retype → Typed Objects                 │
└──────────────────────────────────────────────────────────┘
```

**Syscalls:** ~12 core syscalls (Send, Recv, Call, Reply, Yield, etc.)

---

### L4Re/Fiasco.OC

**Origin:** TU Dresden, Germany  
**Language:** C++  
**Status:** Active, open source

**Key Characteristics:**

- Object capabilities (2008+)
- Rich userspace framework (L4Re)
- Factory-based object creation
- IPC endpoints with timeouts
- Recursive address space model

**Capability Model:**

- Tasks own capability tables (object references)
- Factory creates kernel objects
- IRQ objects, IPC gates, threads as capabilities

---

### Fuchsia/Zircon

**Origin:** Google  
**Language:** C++, Rust  
**Status:** Production (Google Nest Hub)

**Key Characteristics:**

- Handle-based capability system
- VMO (Virtual Memory Objects) for memory
- Channels for IPC
- No fork/exec (uses launchpad)
- Modular component architecture

**Capability Model:**

```
┌──────────────────────────────────────────────────────────┐
│ Zircon Handle System                                     │
│                                                          │
│  Process Handle Table                                    │
│  ┌─────────────────────────────────────┐                 │
│  │ handle_1 → VMO (rights: READ|WRITE) │                 │
│  │ handle_2 → Channel (rights: WRITE)  │                 │
│  │ handle_3 → Process (rights: MANAGE) │                 │
│  └─────────────────────────────────────┘                 │
│                                                          │
│  Rights: READ, WRITE, EXECUTE, DUPLICATE, TRANSFER...    │
└──────────────────────────────────────────────────────────┘
```

---

### KeyKOS/EROS/CapROS Family

**Origin:** Tymshare → Key Logic → Johns Hopkins → CapROS Inc.  
**Status:** CapROS active (IA-32, ARM9)

**Key Characteristics:**

- **Orthogonal persistence** (state survives reboots)
- Pure capability system (no other access control)
- Nodes (16-32 capability slots)
- Meters for CPU time allocation
- Transparent checkpointing

**Unique Feature - Persistence:**

```
┌──────────────────────────────────────────────────────────┐
│ Persistent Capability System                             │
│                                                          │
│  Memory State ◄────────────► Disk State                  │
│       │                          │                       │
│       │    Checkpoint            │                       │
│       └──────────────────────────┘                       │
│                                                          │
│  System crash → Reboot → Resume from last checkpoint     │
└──────────────────────────────────────────────────────────┘
```

---

### Composite OS

**Origin:** George Washington University (Gabriel Parmer)  
**Language:** C  
**Status:** Research, active

**Key Characteristics:**

- **Resource tables** unify capability tables and page tables
- User-level scheduling (no in-kernel scheduler)
- Thread migration IPC (SINV/SRET)
- Temporal capabilities for real-time
- Higher-order resource tables for access control

**Unique Design:**

```
┌──────────────────────────────────────────────────────────┐
│ Composite Resource Tables                                │
│                                                          │
│  ┌─────────────┐     ┌─────────────┐                     │
│  │ Capability  │     │  Page       │                     │
│  │   Table     │     │   Table     │                     │
│  └──────┬──────┘     └──────┬──────┘                     │
│         │                   │                            │
│         └───────┬───────────┘                            │
│                 ▼                                        │
│         ┌─────────────┐                                  │
│         │  Resource   │  ← Unified abstraction           │
│         │   Table     │                                  │
│         └─────────────┘                                  │
└──────────────────────────────────────────────────────────┘
```

---

### Redox OS

**Origin:** Jeremy Soller (2015)  
**Language:** Rust  
**Status:** Active development (v0.9.0, September 2024)

**Key Characteristics:**

- Unix-like, POSIX-compatible
- Written entirely in Rust (memory safety)
- Scheme-based IPC (URL-like resource addressing)
- **Moving toward capability-based security**
- RedoxFS (ZFS-inspired filesystem)

---

### Barrelfish

**Origin:** ETH Zürich + Microsoft Research  
**Language:** C  
**Status:** Research

**Key Characteristics:**

- Multikernel architecture (one kernel per core)
- Capability system derived from seL4
- Message passing between cores (no shared memory)
- Designed for heterogeneous hardware

---

## Comparison Matrix

### Core Design Decisions

|System|IPC Model|Memory Model|Scheduling|Persistence|
|---|---|---|---|---|
|seL4|Endpoint-based|Untyped→Retype|Kernel|No|
|Fiasco.OC|IPC gate|Factory|Kernel|No|
|Composite|Thread migration|Resource tables|User-level|No|
|KeyKOS/EROS|Call/Return|Persistent nodes|Meters|Yes|
|Zircon|Channels|VMO handles|Kernel|No|
|Redox|Schemes|Traditional|Kernel|No|

### Capability Delegation & Revocation

|System|Delegation Model|Revocation|Complexity|
|---|---|---|---|
|seL4|MDB (Mapping DB)|Recursive|O(tree depth)|
|Fiasco.OC|Recursive mapping|Recursive|O(tree depth)|
|Composite|User-level policy|User-level|Policy-defined|
|KeyKOS|Node copy|Badge invalidation|O(1) amortized|
|Zircon|Handle duplication|Handle close|O(1)|

### Verification & Assurance

|System|Formal Verification|Memory Safety|WCET Analysis|
|---|---|---|---|
|seL4|Full functional correctness|Proven|Yes|
|Fiasco.OC|No|No|No|
|Composite|Partial|No|Partial|
|Coyotos|Attempted (incomplete)|No|No|
|Redox|No (Rust provides safety)|Rust guarantees|No|

---

## Key Similarities Across All Systems

1. **Unforgeable Tokens**: All use some form of capability that cannot be manufactured
2. **Principle of Least Privilege**: Components get only necessary access rights
3. **Explicit Delegation**: Capabilities must be explicitly passed, not implicitly acquired
4. **Microkernel Tendency**: Most are microkernels (small TCB)
5. **IPC-Centric**: Inter-process communication is fundamental

---

## Key Differences

### Memory Management Philosophy

**seL4 Approach (Untyped Memory):**

- Kernel provides raw "untyped" memory
- User-level retypes into objects (threads, endpoints, etc.)
- Enables reasoning about resource consumption

**Fiasco/L4 Approach (Factory):**

- Kernel factory creates typed objects on demand
- Kernel manages memory internally
- Simpler user interface, less control

**Composite Approach (Resource Tables):**

- Page tables ARE capability tables
- User-level controls capability ID allocation
- No kernel-managed delegation trees

### IPC Design

**Synchronous Rendezvous (seL4, L4):**

- Sender blocks until receiver ready
- Direct thread switching for performance
- Challenge: Priority inversion

**Thread Migration (Composite):**

- Thread "moves" into server component
- No blocking/waking in kernel
- User-level scheduling possible

**Asynchronous Channels (Zircon):**

- Buffered message queues
- More like traditional IPC
- Simpler programming model

### Persistence

**Persistent Systems (KeyKOS, EROS, CapROS):**

- All state checkpointed to disk
- Transparent recovery after crash
- Single-level store abstraction

**Non-Persistent (seL4, Zircon, etc.):**

- Traditional volatile operation
- User-level must manage persistence
- Simpler kernel implementation

---

## Historical Evolution

```
1970s         1980s         1990s         2000s         2010s         2020s
  │             │             │             │             │             │
  ▼             ▼             ▼             ▼             ▼             ▼
┌─────┐     ┌───────┐     ┌───────┐     ┌───────┐     ┌───────┐     ┌───────┐
│GNOSIS│────►│KeyKOS │────►│ EROS  │────►│CapROS │     │       │     │       │
└─────┘     └───────┘     └───────┘     │Coyotos│     │       │     │       │
                                        └───────┘     │       │     │       │
┌─────┐     ┌───────┐                                 │       │     │       │
│ CAP │     │Hydra  │                                 │       │     │       │
│Plessy│     │iAPX432│                                 │       │     │       │
└─────┘     └───────┘                                 │       │     │       │
                          ┌───────┐     ┌───────┐     │       │     │       │
                          │  L4   │────►│Fiasco │────►│Fiasco │     │       │
                          └───────┘     │  OC   │     │  .OC  │     │       │
                                        └───────┘     └───────┘     │       │
                                        ┌───────┐     ┌───────┐     │       │
                                        │       │────►│ seL4  │────►│seL4   │
                                        │       │     │(2009) │     │(prod) │
                                        └───────┘     └───────┘     └───────┘
                                                      ┌───────┐     ┌───────┐
                                                      │Composi│────►│Composi│
                                                      │  te   │     │  te   │
                                                      └───────┘     └───────┘
                                                                    ┌───────┐
                                                                    │Zircon │
                                                                    │Fuchsia│
                                                                    └───────┘
                                                                    ┌───────┐
                                                                    │ Redox │
                                                                    └───────┘
```

---

## When to Use Which System

|Use Case|Recommended System|Reason|
|---|---|---|
|High-assurance/safety-critical|seL4|Formal verification|
|Embedded Linux companion|L4Re/Fiasco.OC|Mature, good Linux virtualization|
|Research in OS design|Composite|Flexible, extreme minimalism|
|Consumer IoT|Fuchsia/Zircon|Google ecosystem, modern design|
|Rust-based development|Redox|Full Rust stack, growing ecosystem|
|Real-time systems|seL4 (MCS)|WCET analysis, temporal isolation|
|High-availability servers|CapROS|Persistence, automatic recovery|

---

## Further reading

- [@levyCapabilityBasedComputerSystems1984]
- [@kleinSeL4FormalVerification2009]
- [@heiserL4MicrokernelsLessons2016]
- [@parmerCapabilitybasedOSDesign2016]
- [@shapiroEROSPrincipledrivenOperating1999]

- $ [Object-capability model](https://en.m.wikipedia.org/wiki/Object-capability_model)

- $ [A Rust-based userland which also adds compile-time assurances to seL4 development.](https://github.com/auxoncorp/ferros)

- $ Grains (Virtual Actors model) [Orleans Grains](https://learn.microsoft.com/en-us/dotnet/orleans/overview) on [GitHub](https://github.com/dotnet/orleans)

- ? See [Rux](https://github.com/sorpaas/rux/tree/master) for Rust capabilities implementation.

- $ Hydra's type managers can be useful for components system (Nemesis style).

Capability allows execution of a particular call context. Some of the contexts are provided by the kernel and form kernel syscalls space. Low level syscalls are implemented as separate entities, other syscalls are implemented via capability invocations.

[Barrelfish] has only two levels of CNodes:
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

![Programming semantics for multiprogrammed computations, J.Dennis and E.C. Van Horn.pdf](/doc/Programming-semantics-for-multiprogrammed-computations,-J.Dennis-and-E.C.-Van-Horn.pdf)

- [KeyKOS Architecture-Major microkernel features](http://www.cap-lore.com/CapTheory/KK/Arch/Major.Micro.html)
- [Differences Between Coyotos and EROS — A Quick Summary](https://web.archive.org/web/20160427231521/http://www.coyotos.org/docs/misc/eros-comparison.html)

Additional fast capability system papers about EROS (successor of KeyKOS):
[EROS A Capability System]
![EROS A Capability System](/doc/EROS-A-Capability-System.pdf)

![EROS A fast Capability System](/doc/EROS-A-fast-Capability-System.pdf)
