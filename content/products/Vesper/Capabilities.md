+++
title "Capabilities"
weight 20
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


## Capability System

All kernel objects are accessed via unforgeable capability tokens. The design maps directly to Rust's ownership model: capabilities are resources you own, derive, delegate, and revoke.

# TODO: replace the below, since most capabilities have changed!

### Capability Types

|Type|Description|Invocation Operations|
|---|---|---|
|`DomainCap`|Protection domain handle|`activate`, `grant`, `suspend`, `resume`|
|`BufferCap`|Shared memory region|`map`, `unmap`, `grant`, `revoke`|
|`NotifyCap`|Notification endpoint (bitmap)|`signal`, `wait`, `poll`|
|`EventCountCap`|Event count (monotonic counter)|`advance`, `await`, `read`|
|`TimeCap`|CPU time slice|`donate`, `split`, `merge`, `query`|
|`EndpointCap`|IPC channel endpoint|`call`, `reply`, `forward`|
|`UntypedCap`|Raw memory (seL4-style)|`retype` (creates ALL object types)|

### Object Creation via Untyped.Retype

Following seL4's pattern, ALL kernel objects are created through `UntypedRetype`. There is no separate `DomainCreate` syscall — domains are just another object type:

```rust
// Object types that can be created via UntypedRetype
#[repr(u8)]
pub enum ObjectType {
    Untyped      = 0,   // Split untyped into smaller untyped
    Notification = 1,   // ~16 bytes
    EventCount   = 2,   // ~24 bytes
    Endpoint     = 3,   // ~64 bytes
    Buffer       = 4,   // Variable size
    Domain       = 5,   // ~4KB (includes kernel structures)
    TimeCap      = 6,   // ~32 bytes
    CNode        = 7,   // Capability storage node
}

// Usage - creating different object types:

// Create a notification (~16 bytes, 4 size_bits)
untyped_retype(mem, ObjectType::Notification, 4, slot_a)?;
let notify = NotifyCap::from_slot(slot_a);

// Create a domain (~4KB, 12 size_bits)
untyped_retype(mem, ObjectType::Domain, 12, slot_b)?;
let domain = DomainCap::from_slot(slot_b);

// Create a 64KB buffer (16 size_bits)
untyped_retype(mem, ObjectType::Buffer, 16, slot_c)?;
let buf = BufferCap::<ReadWrite>::from_slot(slot_c, 1 << 16);
```

```
                        UNTYPED MEMORY POOL
┌─────────────────────────────────────────────────────────────────┐
│  UntypedCap (1MB)                                               │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │█████████████████████████████████████████████████████████████││
│  └─────────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────────┘
                                │
                                │ UntypedRetype × N
                                ▼
┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐
│Notify 16B│ │EvtCnt 24B│ │Domain 4KB│ │Buffer 64K│ │Untyped   │
│  ┌────┐  │ │  ┌────┐  │ │  ┌────┐  │ │  ┌────┐  │ │  256KB   │
│  │████│  │ │  │████│  │ │  │████│  │ │  │████│  │ │  (split) │
│  └────┘  │ │  └────┘  │ │  └────┘  │ │  └────┘  │ │          │
└──────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────┘

Each retype:
1. Carves memory from untyped
2. Initializes kernel object structures  
3. Places capability in dest_slot
4. Untyped shrinks (or splits into children)
```

### Capability Derivation

```rust
// Capability derivation - like Rust's borrow but for kernel objects
// Parent can always revoke children (forms a tree)

let parent_buf: BufferCap<ReadWrite> = /* ... */;

// Derive read-only view (like &T from &mut T)
let child_ro: BufferCap<ReadOnly> = parent_buf.derive(Rights::READ)?;

// Grant to another domain - they get a copy, we keep ours
other_domain.grant(child_ro.clone())?;

// Revoke all derived caps (kernel walks derivation tree)
parent_buf.revoke_children()?;  // O(n) but rare
```

### CSpace Layout (Per-Domain)

```
0x00        NULL (invalid)
0x01        Self Domain
0x02        Parent Domain
0x03        Current TimeCap (set by kernel on activation)
0x04-0x0F   Reserved
0x10-0x1F   Notification Slots (bitmap-style)
0x20-0x2F   EventCount Slots (monotonic counters)
0x30-0x4F   Endpoint Slots  
0x50-0x6F   Time Capability Slots
0x70-0xFF   Buffer Slots
0x100+      Dynamic (user-managed)
```

---

## Domain Control Block (DCB) — Nemesis-Style Shared State

~~Instead of syscalls for querying domain state, the kernel maps a read-only page of Domain Control Blocks into userspace. Schedulers can read domain state with simple memory loads — **zero syscall overhead**.~~

### The Shared Page Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    KERNEL ADDRESS SPACE                         │
│                                                                 │
│   ┌─────────────────────────────────────────────────────────┐   │
│   │              DCB Array (all domains)                    │   │
│   │  ┌───────┐ ┌───────┐ ┌───────┐ ┌───────┐                │   │
│   │  │ DCB 0 │ │ DCB 1 │ │ DCB 2 │ │ DCB 3 │ ...            │   │
│   │  └───────┘ └───────┘ └───────┘ └───────┘                │   │
│   │      │         │         │         │                    │   │
│   └──────┼─────────┼─────────┼─────────┼────────────────────┘   │
│          │         │         │         │                        │
└──────────┼─────────┼─────────┼─────────┼────────────────────────┘
           │         │         │         │
           │ MAP RO  │ MAP RO  │ MAP RO  │ MAP RO
           ▼         ▼         ▼         ▼
┌─────────────────────────────────────────────────────────────────┐
│                   USER ADDRESS SPACE                            │
│                                                                 │
│   DCB_RO_BASE (e.g., 0xFFFF_0000_0000_0000)                     │
│   ┌───────┐ ┌───────┐ ┌───────┐ ┌───────┐                       │
│   │ DCB 0 │ │ DCB 1 │ │ DCB 2 │ │ DCB 3 │ ...                   │
│   │  RO   │ │  RO   │ │  RO   │ │  RO   │                       │
│   └───────┘ └───────┘ └───────┘ └───────┘                       │
│                                                                 │
│   Domain can READ any DCB, but only kernel can WRITE            │
└─────────────────────────────────────────────────────────────────┘
```

### DCB Structure

```rust
/// Domain Control Block - shared between kernel and userspace
/// 
/// Kernel: read-write access (updates on context switch, events, faults)
/// User:   read-only access (zero-syscall state queries)
/// 
/// Based on Nemesis DCB design for QoS-aware scheduling
#[repr(C, align(128))]  // Cache-line aligned, 128 bytes
pub struct DomainControlBlock {
    // ─── Identity ───
    pub id: DomainId,
    pub name: [u8; 24],
    
    // ─── Execution State ───
    // Use Acquire load on `state` first, then Relaxed for other fields
    pub state: AtomicU32,           // DomainState enum
    pub block_reason: AtomicU32,    // BlockReason (if blocked)
    pub blocked_on_cap: AtomicU32,  // Cap slot we're blocked on
    
    // ─── Time Accounting (QoS critical!) ───
    pub time_used_ns: AtomicU64,      // Cumulative CPU time consumed
    pub time_remaining_ns: AtomicU64, // Remaining in current activation
    pub activation_count: AtomicU64,  // Number of times activated
    
    // ─── Scheduling Parameters ───
    pub scheduler_id: DomainId,       // Parent scheduler domain
    pub priority: u32,
    pub period_ns: u64,               // For periodic domains
    pub budget_ns: u64,               // Per-period allocation
    
    // ─── Event State ───
    pub pending_notifications: AtomicU64, // Bitmap of pending notify caps
    pub pending_event_counts: AtomicU32,  // Count of event counts with data
    
    // ─── Fault Information ───
    pub fault_type: AtomicU32,
    pub fault_addr: AtomicU64,
    pub fault_cap: AtomicU32,         // Cap slot that caused fault
    
    _pad: [u8; 4],
}

const _: () = assert!(core::mem::size_of::<DomainControlBlock>() == 128);

#[repr(u32)]
#[derive(Copy, Clone, Debug, PartialEq, Eq)]
pub enum DomainState {
    Inactive  = 0,  // Just created, never run
    Runnable  = 1,  // Ready to receive CPU time
    Running   = 2,  // Currently executing
    Blocked   = 3,  // Waiting on notification/event/endpoint
    Suspended = 4,  // Explicitly suspended by parent
    Faulted   = 5,  // Faulted, needs handler
}

#[repr(u32)]
#[derive(Copy, Clone, Debug)]
pub enum BlockReason {
    None         = 0,
    Notification = 1,  // NotifyCap::wait()
    EventCount   = 2,  // EventCountCap::await_ge()
    Endpoint     = 3,  // EndpointCap::call() or recv()
    TimeDonation = 4,  // Donated time, waiting for return
}
```

### DCB Page Layout

```
                      DCB SHARED PAGE (4KB)
      ┌───────────────────────────────────────────────┐
      │                                               │
0x000 │  ┌─────────────────────────────────────────┐  │
      │  │ DCB 0 (128 bytes)                       │  │
      │  │  id, state, time_used, events...        │  │
0x080 │  ├─────────────────────────────────────────┤  │
      │  │ DCB 1 (128 bytes)                       │  │
      │  │                                         │  │
0x100 │  ├─────────────────────────────────────────┤  │
      │  │ DCB 2 (128 bytes)                       │  │
      │  │                                         │  │
0x180 │  ├─────────────────────────────────────────┤  │
      │  │ DCB 3 (128 bytes)                       │  │
      │  │                                         │  │
      │  ├─────────────────────────────────────────┤  │
      │  │ ...                                     │  │
      │  │                                         │  │
0xF80 │  │ DCB 31 (128 bytes)                      │  │
      │  └─────────────────────────────────────────┘  │
      │                                               │
      └───────────────────────────────────────────────┘
    
    32 DCBs per 4KB page
    Multiple pages for more domains
```

### Zero-Syscall State Access

```rust
/// Userspace view of DCB array
/// Mapped read-only at a well-known address
pub struct DcbView {
    base: *const DomainControlBlock,
}

impl DcbView {
    /// Get from well-known address (set up by kernel at domain creation)
    pub const fn new() -> Self {
        Self {
            base: 0xFFFF_0000_0000_0000 as *const DomainControlBlock,
        }
    }
    
    /// Read any domain's state - NO SYSCALL!
    #[inline(always)]
    pub fn get(&self, id: DomainId) -> &DomainControlBlock {
        unsafe { &*self.base.add(id.0 as usize) }
    }
    
    /// Get my own DCB
    #[inline(always)]
    pub fn myself(&self) -> &DomainControlBlock {
        self.get(current_domain_id())
    }
}

// Global accessor
pub static DCB: DcbView = DcbView::new();
```

### Syscall vs Shared Page Cost Comparison

```
                SYSCALL APPROACH                 SHARED PAGE APPROACH
                ────────────────                 ────────────────────
                
Scheduler                                    Scheduler
    │                                            │
    │ invoke(domain_cap,                         │ let dcb = DCB.get(id);
    │        DomainOp::Info)                     │ let state = dcb.state.load();
    │                                            │
    ▼                                            ▼
┌─────────┐                                  ┌─────────┐
│ SVC #0  │  ← trap to kernel                │ LDR x0, │  ← just a load!
└────┬────┘                                  │ [x1]    │
     │                                       └─────────┘
     ▼                                       
┌─────────────────────┐                      Cost: ~1-3 cycles
│ Save registers      │                      (L1 cache hit)
│ Validate cap        │                      
│ Lookup domain       │                      
│ Read state          │                      
│ Restore registers   │                      
│ ERET                │                      
└─────────────────────┘                      

Cost: ~100-500 cycles
```

### Kernel Updates to DCB

The kernel writes to DCB fields at specific points:

```rust
impl Kernel {
    /// Called when domain is activated (receives CPU time)
    fn activate_domain(&mut self, id: DomainId, time_budget_ns: u64) {
        let dcb = self.dcb_mut(id);
        
        dcb.state.store(DomainState::Running as u32, Ordering::Release);
        dcb.time_remaining_ns.store(time_budget_ns, Ordering::Release);
        dcb.activation_count.fetch_add(1, Ordering::Relaxed);
    }
    
    /// Called on context switch away from this domain
    fn deactivate_domain(&mut self, id: DomainId, reason: DeactivateReason) {
        let dcb = self.dcb_mut(id);
        let elapsed = /* calculate from timer */;
        
        // Update time accounting
        dcb.time_used_ns.fetch_add(elapsed, Ordering::Relaxed);
        dcb.time_remaining_ns.fetch_sub(elapsed, Ordering::Relaxed);
        
        // Update state based on reason
        match reason {
            DeactivateReason::TimeExhausted => {
                dcb.state.store(DomainState::Runnable as u32, Ordering::Release);
            }
            DeactivateReason::BlockedOnNotification(cap_slot) => {
                dcb.state.store(DomainState::Blocked as u32, Ordering::Release);
                dcb.block_reason.store(BlockReason::Notification as u32, Ordering::Relaxed);
                dcb.blocked_on_cap.store(cap_slot, Ordering::Relaxed);
            }
            DeactivateReason::Faulted(fault) => {
                dcb.state.store(DomainState::Faulted as u32, Ordering::Release);
                dcb.fault_type.store(fault.type_code(), Ordering::Relaxed);
                dcb.fault_addr.store(fault.addr(), Ordering::Relaxed);
            }
            // ... other cases
        }
    }
    
    /// Called when event arrives for blocked domain
    fn signal_domain(&mut self, id: DomainId, notify_bit: u8) {
        let dcb = self.dcb_mut(id);
        
        dcb.pending_notifications.fetch_or(1 << notify_bit, Ordering::Release);
        
        // If blocked on notifications, make runnable
        if dcb.state.load(Ordering::Acquire) == DomainState::Blocked as u32
            && dcb.block_reason.load(Ordering::Relaxed) == BlockReason::Notification as u32 
        {
            dcb.state.store(DomainState::Runnable as u32, Ordering::Release);
        }
    }
}
```

### Memory Ordering Protocol


```
     KERNEL (writer)                    USERSPACE (reader)
     ───────────────                    ──────────────────

     // Update multiple fields          
     dcb.time_used.store(x, Relaxed);   
     dcb.time_remaining.store(y, Relaxed);
     dcb.state.store(z, Release);  ──────────────────────┐
                        │                                │
                        │ Release ensures all            │
                        │ prior writes visible           │
                        ▼                                ▼
                                        let state = dcb.state.load(Acquire);
                                        // Acquire ensures we see
                                        // all writes before the Release
                                        let used = dcb.time_used.load(Relaxed);
                                        let rem = dcb.time_remaining.load(Relaxed);
```

### Scheduler Using Shared DCB

```rust
/// User-space scheduler with zero-syscall state queries
struct Scheduler {
    managed: Vec<DomainId>,
    domain_caps: HashMap<DomainId, DomainCap>,
}

impl Scheduler {
    fn run(&mut self, mut budget: TimeCap) -> ! {
        loop {
            // ═══════════════════════════════════════════════════
            // PHASE 1: Collect runnable domains (NO SYSCALLS!)
            // ═══════════════════════════════════════════════════
            
            let mut runnable = Vec::new();
            
            for &id in &self.managed {
                let dcb = DCB.get(id);
                
                // Just memory loads - nanoseconds, not microseconds
                let state = dcb.state.load(Ordering::Acquire);
                
                if state == DomainState::Runnable as u32 {
                    let used = dcb.time_used_ns.load(Ordering::Relaxed);
                    let prio = dcb.priority;
                    
                    runnable.push((id, prio, used));
                }
            }
            
            // ═══════════════════════════════════════════════════
            // PHASE 2: Pick best candidate (policy decision)
            // ═══════════════════════════════════════════════════
            
            // Sort by priority, then by least CPU used (fair)
            runnable.sort_by_key(|(_, prio, used)| {
                (core::cmp::Reverse(*prio), *used)
            });
            
            // ═══════════════════════════════════════════════════
            // PHASE 3: Donate time (ONE syscall per scheduling decision)
            // ═══════════════════════════════════════════════════
            
            if let Some((id, _, _)) = runnable.first() {
                let slice = budget.split(10_000_000).unwrap(); // 10ms
                let domain_cap = &self.domain_caps[id];
                
                // THIS is where the syscall happens
                let _ = slice.donate(domain_cap);
                
                // Domain ran and returned - check why via DCB (no syscall!)
                let dcb = DCB.get(*id);
                let state = dcb.state.load(Ordering::Acquire);
                
                if state == DomainState::Faulted as u32 {
                    let fault = dcb.fault_type.load(Ordering::Relaxed);
                    let addr = dcb.fault_addr.load(Ordering::Relaxed);
                    self.handle_fault(*id, fault, addr);
                }
            } else {
                // Nothing runnable - yield remaining budget
                drop(budget);
                budget = self.wait_for_new_budget();
            }
        }
    }
    
    /// QoS monitoring - completely syscall-free!
    fn print_qos_stats(&self) {
        println!("Domain QoS Stats:");
        println!("─────────────────────────────────────────────");
        
        for &id in &self.managed {
            let dcb = DCB.get(id);
            
            let name = core::str::from_utf8(&dcb.name)
                .unwrap_or("???")
                .trim_end_matches('\0');
            let used_ms = dcb.time_used_ns.load(Ordering::Relaxed) / 1_000_000;
            let activations = dcb.activation_count.load(Ordering::Relaxed);
            let state = dcb.state.load(Ordering::Relaxed);
            
            println!("  {:16} │ {:>8}ms │ {:>6} activations │ state={}", 
                     name, used_ms, activations, state);
        }
    }
}
```

### Security Model

```
┌─────────────────────────────────────────────────────────────────┐
│                     SECURITY MODEL                              │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  KERNEL writes DCB        USERSPACE reads DCB                   │
│  ─────────────────        ───────────────────                   │
│                                                                 │
│  ┌─────────────┐          ┌─────────────┐                       │
│  │ RW mapping  │          │ RO mapping  │                       │
│  │ (kernel)    │          │ (user)      │                       │
│  └──────┬──────┘          └──────┬──────┘                       │
│         │                        │                              │
│         │    Same physical       │                              │
│         └────── page ────────────┘                              │
│                  │                                              │
│                  ▼                                              │
│         ┌─────────────────┐                                     │
│         │ Physical DCB    │                                     │
│         │ Page            │                                     │
│         └─────────────────┘                                     │
│                                                                 │
│  User CANNOT modify DCB - any write attempt causes fault        │
│  User CAN read any DCB - information disclosure by design       │
│                                                                 │
│  This is intentional: schedulers need visibility into           │
│  child domain state for QoS decisions.                          │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

The Nemesis philosophy: **make the common case (reading state) free, pay only for mutations (syscalls).**

### Capability nodes

Containers for capabilities with a way to quickly search them.

A capability is an unforgeable token that references a specific kernel object (such as a thread control block) and carries access rights that control what methods may be invoked. Conceptually, a capability resides in an application’s capability space; an address in this space refers to a slot which may or may not contain a capability. An application may refer to a capability - to request a kernel service, for example - using the address of the slot holding that capability. This means, the Vesper capability model is an instance of a segregated (or partitioned) capability system, where capabilities are managed by the kernel.

Capability spaces are implemented as a directed graph of kernel-managed capability nodes (`KeyNode`s). A `KeyNode` is a table of slots, where each slot may contain further `CapNode` capabilities. An address of a capability in a capability space is the concatenation of the indices of slots within `KeyNode`s forming the path to the destination slot.

Capabilities can be copied and moved within capability spaces, and also sent via IPC. This allows creation of applications with specific access rights, the delegation of authority to another application, and passing to an application authority to a newly created (or selected) kernel service. Furthermore, capabilities can be minted to create a derived capability with a subset of the rights of the original capability (never with more rights). A newly minted capability can be used for partial delegation of authority.

Capabilities can also be revoked to withdraw authority. Revocation recursively removes any capabilities that have been derived from the original capability being revoked. The propagation of capabilities through the system is controlled by a take-grant-based model [@elkaduweVerifiedProtectionModel2008; @boytonVerifiedSharedCapability2009].



### Thread control blocks

While Vesper does not dictate any policies about thread control, it provides mechanisms for manipulating thread state if you are given a corresponding capability.

### Interrupt support

System support for interrupts includes enabling/disabling appropriate interrupt lines and access to capabilities that will be called when interrupts arrive.

### Protection domains

Includes manipulation of default memory access rights and capabilities for accessing this memory from the outside.

---

Each userspace thread has an associated *capability space* (KeySpace) that contains the capabilities that the thread possesses, thereby governing which resources the thread can access.

Capabilities reside within kernel-managed objects known as `KeyNodes`. A `KeyNode` is a table of slots, each of which may contain a capability. This may include capabilities to further `KeyNodes`, forming a directed graph. Conceptually a thread’s KeySpace is the portion of the directed graph that is reachable starting with the `KeyNode` capability that is its KeySpace root.

A KeySpace address refers to an individual slot (in some `KeyNode` in the KeySpace), which may or may not contain a capability. Threads refer to capabilities in their KeySpaces (e.g. when making system calls) using the address of the slot that holds the capability in question. An address in a KeySpace is the concatenation of the indices of the `KeyNode` capabilities forming the path to the destination slot.

Capabilities can be copied and moved within KeySpaces, and also sent in messages. Furthermore, new capabilities can be minted from old ones with a subset of their rights. Vesper maintains a capability derivation tree (CDT) in which it tracks the relationship between these copied capabilities and the originals. The revoke method removes all capabilities (in all KeySpaces) that were derived from a selected capability. This mechanism can be used by servers to restore sole authority to an object they have made available to clients, or by managers of untyped memory to destroy the objects in that memory so it can be retyped.

Vesper requires the programmer to manage all in-kernel data structures, including KeySpaces, from userspace. This means that the userspace programmer is responsible for constructing KeySpaces as well as addressing capabilities within them. This chapter first discusses capability and KeySpace management, before discussing how capabilities are addressed within KeySpaces, i.e. how applications can refer to individual capabilities within their KeySpaces when invoking methods.

### KeySpace Creation

KeySpaces are created by creating and manipulating `KeyNode` objects. When creating a `KeyNode` the user must specify the number of slots that it will have, and this determines the amount of memory that it will use. Each slot requires 16 bytes of physical memory and has the capacity to hold exactly one capability. Like any other object, a `KeyNode` must be created by calling Untyped_Retype() on an appropriate amount of untyped memory. The caller must therefore have a capability to enough untyped memory as well as enough free capability slots available in existing `KeyNodes` for the Untyped_Retype() invocation to succeed.

### KeySpace Addressing

When performing a system call, a thread specifies to the kernel the capability to be invoked by giving an address in its KeySpace. This address refers to the specific slot in the caller’s KeySpace that contains the capability to be invoked.

KeySpaces are designed to permit sparsity, and the process of looking-up a capability address must be efficient. Therefore, KeySpaces are implemented as guarded page tables.

A KeySpace is a directed graph of `KeyNode` objects, and each `KeyNode` is a table of slots, where each slot can either be empty, or contain a capability, which may refer to another `KeyNode`. The number of slots in a `KeyNode` must be a power of two. A `KeyNode` is said to have a radix, which is the power to which two is raised in its size. That is, if a `KeyNode` has 2^k slots, its radix would be k. The kernel stores a capability to the root `KeyNode` of each thread’s KeySpace in the thread’s TCB. Conceptually, a `KeyNode` capability stores not only a reference to the `KeyNode` to which it refers, but also carries a guard value.

### Capability Address Lookup

Like a virtual memory address, a capability address is simply an integer. Rather than referring to a location of physical memory (as does a virtual memory address), a capability address refers to a capability slot. When looking up a capability address presented by a userspace thread, the kernel first consults the `KeyNode` capability in the thread’s TCB that defines the root of the thread’s KeySpace. It then compares that `KeyNode`’s *guard* value against the most significant bits of the capability address. If the two values are different, lookup fails. Otherwise, the kernel then uses the next most-significant *radix* bits of the capability address as an index into the `KeyNode` to which the `KeyNode` capability refers. The slot `s` identified by these next *radix* bits might contain another `KeyNode` capability or contain something else (including nothing). If `s` contains a `KeyNode` capability `c` and there are remaining bits (following the *radix* bits) in the capability address that have yet to be translated, the lookup process repeats, starting from the `KeyNode` capability `c` and using these remaining bits of the capability address. Otherwise, the lookup process terminates successfully; the capability address in question refers to the capability slot `s`.

### Addressing Capabilities

A capability address is stored in a Capability Pointer (abbreviated `CapPtr`), which is an unsigned integer variable. Capabilities are addressed in accordance with the translation algorithm described above. Two special cases involve addressing `KeyNode` capabilities themselves and addressing a range of capability slots.

The translation algorithm described above will traverse `KeyNode` capabilities while there are address bits remaining to be translated. Therefore, in order to address a `KeyNode` capability, the user must supply not only a capability address but also specify the maximum number of bits of the capability address that are to be translated, called the *depth limit*.

\[snip graphical explanation]

In summary, to refer to any capability (or slot) in a KeySpace, the user must supply its address. When the capability might be a `KeyNode`, the user must also supply a *depth limit*. To specify a range of capability slots, the user supplies a starting address and a window size.
