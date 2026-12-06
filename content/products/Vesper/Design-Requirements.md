+++
title "Design requirements"
+++

- [ ] Easy workload confinement with controllable isolation
- [ ] Easy workload sharing when necessary
- [x] Narrow(est possible) kernel API
- [ ] Atomic kernel ops - do we need this? Should simplify persistence story. But somewhat in opposite of the narrowest API.
- [ ] Cheap IPC (as close to seL4 as possible)
- [ ] Mechanisms, not policies, inside the kernel.
- [ ] Mixed-Criticality, or Real-Time, ability.
- [ ] ‼️ (Migrating threads) - work performed by servers on behalf of a client shall be attributed to the client.

## Easy workload confinement with controllable isolation

gives
- Capabilities, 
- Domains, 
- Key Nodes and Data Pages separation
- revocation mechanisms

## Easy workload sharing when necessary

gives
- Single-Address-Space, 
- mapping shared pages

## Narrow(est possible) kernel API

gives
- everything is invoked via capabilities
- single syscall - cap invocation

## Atomic kernel ops

gives
- restartable kernel calls
    - how would that work if everything is just a cap invocation - a call return would modify the cap invocation to continue work instead of starting over?

## Cheap IPC

## Mechanisms, not policies, inside the kernel

## Mixed-Criticality, or Real-Time, ability

gives
- bounded time spent in uninterruptible kernel sections
- time meters and/or fine-grained RT allowances

----

# Rest

A key to understanding how a full operating system could be implemented using capability-based resource access, is understand what the resources are, and how they are composed together to create higher-level abstractions. For example, how are individual capabilities to memory pages composed to provide the expected semantics for `fork`? How are individual thread capabilities composed together with a component to provide system scheduling?

First, the kernel resources are all very low-level. They are close to actual hardware abstractions. This includes pages, virtual address spaces, threads, communication end-points, and interrupts. To build the higher-level abstractions we expect from fully-featured OSes, we simply create components with limited capability tables that give them access to exactly the resources they require (but no more – PoLP). When a component needs more resources, it typically ask for them (via a communication channel accessed through its capability table) from another component whose job is to manage and multiplex some set of resources.

The big question is one of bootstrapping. The initial component that gains control upon boot typically has access to _all_ system resources. It must partition and delegate resources to the system resource managers (i.e. the main scheduler) so that they can continue to build the tower of abstraction.

(from [Implementing an OS as a Capability-based System](https://www2.seas.gwu.edu/~gparmer/posts/2016-10-31-capability-based-systems.html))

---

## Design Principles by Source

|From Composite|From Nemesis|From seL4|
|---|---|---|
|Component-based structure|Single address space|Minimal kernel objects|
|Capability delegation chains|Domain-based protection|Capability derivation tree|
|User-level scheduling via temporal caps|Event counts for flow control|Notification objects for async IPC|
||Shared DCB for zero-syscall state queries|UntypedRetype for all object creation|
||Vertical structure (stubs/surrogates)||

Also known as "syscalls", a way for user-level process to call kernel services or other user-level processes:

See also https://gist.github.com/berkus/02e3566200af1f1495910a9f52fa21ed

# Below is a kernel-api-design document co-authored with Claude Code, based on Nemesis, seL4 and Composite APIs as inspiration

# μKernel API Design

**Synthesizing Composite, Nemesis, seL4 → Single-Address Space, User-Space Policy, Self-Scheduling**

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                    USER SPACE (All Policy)                      │
│  ┌───────────┐ ┌───────────┐ ┌───────────┐ ┌────────────┐       │
│  │ Scheduler │ │ Memory Mgr│ │  Drivers  │ │ App Domains│       │
│  └───────────┘ └───────────┘ └───────────┘ └────────────┘       │
└─────────────────────────────────────────────────────────────────┘
                    ↕ Capability Invocation / Notifications
┌─────────────────────────────────────────────────────────────────┐
│                 MICROKERNEL (Mechanism Only)                    │
│  ┌────────────┐ ┌─────────┐ ┌─────────────┐ ┌────────────┐      │
│  │Capabilities│ │ Domains │ │Notifications│ │Time Slices │      │
│  │            │ │  + DCB  │ │& EventCounts│ │            │      │
│  └────────────┘ └─────────┘ └─────────────┘ └────────────┘      │
└─────────────────────────────────────────────────────────────────┘
```

**Single Address Space:** All domains share one virtual address space. Protection via capabilities, not MMU page tables. Hardware domains (MTE/PAC/realms) provide isolation without TLB flushes.

## Summary

|Aspect|Design Choice|Rationale|
|---|---|---|
|**Address Space**|Single, shared|No TLB flushes on domain switch|
|**Protection**|Capabilities + hardware domains (MTE/PAC)|Fine-grained, revocable access|
|**Domain State**|Shared DCB pages (read-only to user)|Zero-syscall state queries for schedulers|
|**Object Creation**|Single `UntypedRetype` syscall|seL4 pattern: uniform object creation|
|**Scheduling**|Capability-based TimeCaps|Rust ownership prevents double-donate; hierarchical delegation|
|**Time Operations**|Via CapInvoke, not special syscalls|Uniform capability model|
|**IPC (large)**|Zero-copy buffer sharing|~50-100 cycles, no marshaling|
|**IPC (small)**|Register-based sync call|~200-500 cycles, 6 words max|
|**Async (coalescing)**|Notifications (bitmap)|~30 cycles, perfect for IRQs|
|**Async (counting)**|Event counts (monotonic)|~30 cycles, perfect for streaming/QoS|
|**Kernel ABI**|10 syscalls + CapInvoke dispatch|Minimal, extensible without new syscalls|
|**Architecture**|AArch64 (SVC #0)|Modern, clean syscall ABI|

### Capability Type → Operation Mapping

|Cap Type|Operations via CapInvoke|State via DCB|
|---|---|---|
|`TimeCap`|`donate`, `split`, `merge`, `query`|—|
|`NotifyCap`|`signal`, `wait`, `poll`|—|
|`EventCountCap`|`advance`, `await`, `read`|—|
|`EndpointCap`|`call`, `reply`, `forward`|—|
|`DomainCap`|`activate`, `grant`, `suspend`, `resume`|`state`, `time_used`, `pending`, `fault_info`|
|`BufferCap`|(uses BufferMap/Unmap syscalls)|—|
|`UntypedCap`|(uses UntypedRetype syscall)|—|

### Async Primitive Selection Guide

```
Need to handle IRQs or completion events?
  → Use Notification (coalescing is a feature)

Need to count events for flow control?
  → Use EventCount (exact counting)

Need to know "which thing happened"?
  → Use Notification (64 independent bits)

Need to know "how far behind am I"?
  → Use EventCount (simple subtraction)

Need multiple consumers at different rates?
  → Use EventCount (each tracks own position)

Need to wake any one of N waiters?
  → Use Notification (all waiters see same bits)
```

### Key Design Patterns

| Pattern                   | Mechanism             | Cost                         |
| ------------------------- | --------------------- | ---------------------------- |
| Query domain state        | DCB memory read       | ~3 cycles                    |
| Create any kernel object  | `UntypedRetype`       | ~200 cycles                  |
| Switch to domain          | `TimeCap::donate()`   | ~200 cycles                  |
| Signal IRQ/completion     | `NotifyCap::signal()` | ~30 cycles                   |
| Flow-controlled streaming | `EventCountCap` pair  | ~30 cycles per advance/await |
| Zero-copy buffer pass     | `BufferCap::grant()`  | ~100 cycles                  |
