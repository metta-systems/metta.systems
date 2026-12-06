+++
title "Design"
weight 10
+++

Vesper has one overriding requirement: **the kernel provides mechanisms, not policies.** Every
other requirement below must be met by a mechanism the nucleus offers, never by a decision it
makes on someone's behalf. Whenever a feature could live in user space, it does, and the nucleus
stays as small and simple as possible.

## Mechanism, not policy

The nucleus decides nothing that a user-level server could decide instead:

| In the nucleus (mechanism) | In user space (policy) |
|---|---|
| Capabilities, their rights and copies with reduced rights | Who gets which capability; tracking derivation and revocation, if a system needs them |
| Retyping untyped memory into kernel objects | Memory allocation and accounting |
| Address spaces, page tables and frame mapping | Address-space layout, including Metta's [single address space](../Metta/Architecture/SASOS.md) |
| Thread migration through protected procedure calls | Service interfaces and naming |
| CPU time capabilities and dispatching a chosen thread | Scheduling: who runs, when and for how long |
| Delivering interrupts as notifications | Device drivers |
| A debug console object | Whether any component may use it |

A small nucleus is easier to verify, has less code running with full privilege, and lets the
system above it change policy without changing the kernel.

## Narrow kernel API

There is one system call. A thread executes `SVC #0` with a key (a capability reference) in `x0`,
an operation code in `x1` and up to six arguments in `x2`–`x7`; the kernel returns a status in
`x0` and results in `x1` and `x2`. Everything the kernel can do is an operation on some kernel
object, reached through a key:

| Object | Operations |
|---|---|
| Untyped | Retype |
| Key table | CopyDerive, Move, Delete, Revoke |
| Thread | Return, Grant, Suspend, Resume, Retire |
| Time | Split, Merge, Transfer, Query |
| Scheduler | ShareRegion, ConfigureThread, StartThread, AssignRecord, BindEventCount, BindDispatcher, Dispatch, ConfigureActivation, ArmTimer, Adopt, MoveThread |
| Invocation | Call, CallWithKey |
| Notification | Signal, Await, Poll |
| Event count | Advance, Await, Read |
| Wait set | AddMember, UpdateMember, RemoveMember, Await |
| IRQ control, IRQ handler | Issue; SetNotification, Clear, Ack, Retire, Query |
| Address space | Activate, Bind, CreateInvocation, CreateStackPool, DestroyStackPool, Retire |
| Frame, page table | Map, Unmap; cache maintenance on frames |
| Debug console | Write |

Frames, page tables, address spaces and ASID pools are architecture-specific types; the rest are
common to all targets. New functionality means a new object type or operation, never a new
system call. See [System call ABI](System-Call-ABI.md) and [Kernel objects](Kernel-Objects.md).

## Confinement with controllable isolation

A component can only touch what its key table gives it. Keys carry rights — read, write, call,
grant, lend, execute and others — and can be copied with fewer rights, moved and deleted. The
nucleus keeps no derivation tree: a system that needs to revoke whole families of derived
capabilities tracks them in user space. Address spaces isolate memory; a component cannot
reach a frame that is not mapped into its address space. See [Capabilities](Capabilities.md) and
[Protection domains](Protection-Domains.md).

## Sharing when necessary

Sharing is explicit. The same frame can be mapped into several address spaces, and a caller can
lend one of its keys to a server for the duration of a single call (`CallWithKey`); the kernel
removes the lent key when the call returns. Whether shared frames appear at the same address
everywhere is a user-space choice. See [Memory model](Memory/Memory-Model.md) and
[Zero-copy buffers](Communication/Zerocopy-Buffers.md).

## Cheap communication, charged to the client

A protected procedure call (`Invocation.Call`) moves the calling thread itself into the server's
address space, runs the exported entry point on a stack from the server's stack pool, and brings
six result words back. No server thread waits in a receive loop, and the caller's CPU time
travels with it, so work done on a client's behalf is charged to that client. Calls can nest up
to sixteen deep. See [PPC](Communication/PPC.md) and
[Thread migration](Communication/Migrating-Threads.md).

Asynchronous signalling uses two primitives: coalescing notifications, which also carry
interrupts, and monotonic event counts for flow control. A wait set lets one thread wait on
several of them at once. See
[Event counts and notifications](Communication/Event-Counts-and-Notifications.md).

## Bounded latency and real time

The nucleus is an event kernel: it runs on one stack per CPU, never blocks inside itself and has
no threads of its own. Long operations are restartable, so interrupts are never held off for
long. See [Event kernel model](Scheduling/Event-Kernel-Model.md).

Scheduling policy lives in user-space schedulers. A scheduler holds `Time` capabilities and a
`Scheduler` key; the nucleus dispatches the thread it chooses, activates its dispatcher on the
events it asked for, and publishes thread state into records the scheduler maps and reads
without a system call. Schedulers can be nested, so a real-time scheduler and a best-effort one
can share a machine. See [Scheduling](Scheduling/index.md) and [Real time](Scheduling/Real-Time.md).

## Building an OS from low-level resources

> A key to understanding how a full operating system could be implemented using capability-based
> resource access, is understand what the resources are, and how they are composed together to
> create higher-level abstractions. […] The kernel resources are all very low-level. They are
> close to actual hardware abstractions. […] To build the higher-level abstractions we expect
> from fully-featured OSes, we simply create components with limited capability tables that give
> them access to exactly the resources they require (but no more). When a component needs more
> resources, it typically ask for them […] from another component whose job is to manage and
> multiplex some set of resources.
>
> — Gabriel Parmer, [Implementing an OS as a Capability-based System](https://www2.seas.gwu.edu/~gparmer/posts/2016-10-31-capability-based-systems.html)

The first component to run after boot holds every resource. Its job is to partition them and
delegate them to the system's resource managers — memory managers and schedulers — which build
the rest of the system on top. See [Boot](Boot.md).

## Where the ideas come from

| From Composite | From Nemesis | From seL4 |
|---|---|---|
| Component-based structure | Quality-of-service scheduling in user space | Minimal set of kernel objects |
| Thread migration between components | Event counts for flow control | Notifications for interrupts |
| User-level scheduling with temporal capabilities | User-mapped information pages to access without syscalls | Untyped retype for all object creation |

## Open questions

- Revocation: which user-space protocol, if any, replaces seL4's derivation tree, and what the
  reserved `KeyTable.Revoke` operation should mean.
- Restartable operations: when everything is a capability invocation, how does an interrupted
  invocation record its progress so it continues rather than starts over?
