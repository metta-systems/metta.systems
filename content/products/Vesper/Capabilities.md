+++
title "Capabilities"
weight 20
+++

A capability is an unforgeable reference to a kernel object together with the rights to use it.
In Vesper, holding a capability is the only way to use any kernel object: there are no global
names, user IDs or access lists. Capabilities are kept by the kernel and referred to by
*keys*, much as files are referred to by descriptors. For how other systems approach this, see
the survey of [capability systems](../Metta/Prior-Art/Capability-Systems.md).

## Keys and key tables

Every component — an address space and its threads — has exactly one **key table**, bound to the
address space when it is built. A thread running in that address space names capabilities by
keys into that table, and every [system call](System-Call-ABI.md) starts by looking its key up
there.

A key table is a flat array of 2ⁿ slots, created from untyped memory like any other object.
Tables do not nest: unlike seL4's graph of CNodes, there is no multi-level lookup and no
capability-space addressing to manage. A key is a single 64-bit value naming a slot, together
with the slot's *incarnation*: each slot counts how often it has been reused, so a key kept
after its capability was deleted never silently reaches the slot's next occupant.

A few slots have fixed meanings: the return capability every thread uses to finish a call, the
component's fault handler, and the initial grants the first component receives at boot.

## Rights

Each capability carries rights, and an operation fails unless the key used has the rights it
needs:

| Right | Allows |
|---|---|
| Read, Write | Reading and writing an object; on frames, mapping read-only or writable |
| Execute | Mapping a frame executable |
| Call | Calling through an invocation |
| Grant | Passing on authority the object controls |
| Lend | Lending the key to a server for one call |
| Badge | Stamping a badge on a copy, so a server can tell its callers apart |
| Retire | Tearing down a thread |

Key tables have their own rights: taking capabilities out of a table, removing them, and
installing new ones into it.

## Passing capabilities on

`KeyTable.CopyDerive` copies a capability into a slot of the same or another table, with the same
or fewer rights — never more — and optionally a badge. `Move` relocates it and `Delete` removes
it. For the length of a single call, a client can also lend a key to a server with
`Invocation.CallWithKey`: the kernel installs it in the server's table and removes it again when
the call returns.

The nucleus keeps **no derivation tree**. It does not record which capability was copied from
which, so it cannot revoke "everything derived from this one". Two simpler mechanisms take its
place:

- deleting a capability removes exactly that capability, and the slot's incarnation makes old
  keys to it useless;
- retiring an object invalidates every capability to it, in every table, at once.

A system that needs to revoke whole families of delegated authority builds that in user space,
for example by handing out capabilities to objects it can retire. `KeyTable.Revoke` is reserved
for now and rejected by the nucleus.

## Kernel objects

| Object | What it is |
|---|---|
| Untyped | Free memory, retyped into every other kind of object |
| Key table | A component's capability table |
| Thread | A thread of execution |
| Time | A CPU time budget on one core |
| Scheduler | Authority to act as a user-space scheduler |
| Invocation | An entry point into another component, for protected procedure calls |
| Notification | A coalescing signal, also used for interrupts |
| Event count | A monotonic counter for flow control |
| Wait set | Lets one thread wait on several notifications and event counts |
| IRQ control, IRQ handler | Authority over interrupt lines, and one line bound to a notification |
| Debug console | Text output for debugging, where policy allows it |
| Frame, page table, address space, ASID pool | Architecture-specific memory and translation objects |

The operations each one supports are listed under
[design requirements](Design.md).

## Creating objects

The kernel allocates no memory of its own. All kernel objects are made by `Untyped.Retype`,
which carves new objects out of untyped memory the caller holds and installs capabilities to
them in a key table. Whoever holds the untyped memory therefore pays for, and controls, every
object made from it. See [Memory allocation](Memory/Allocators.md).

## Reading scheduler state without a system call

A user-space scheduler needs to see what its threads are doing without asking the kernel each
time. It maps frames into its own address space and shares them with the nucleus through
`Scheduler.ShareRegion`. The nucleus then publishes a small record for the scheduler and one for
each of its threads — run state, time used, pending events — and the scheduler reads them as
ordinary memory. The nucleus never trusts what is in these records: they are a one-way
publication channel, and a scheduler that scribbles on them only misleads itself. See
[Scheduling](Scheduling/index.md).
