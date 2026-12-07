+++
title "Kernel objects"
weight 30
+++

Everything the nucleus can do is an operation on a kernel object. A thread names the object by a
key in its component's [key table](Capabilities.md) and invokes one operation with the single
[system call](System-Call-ABI.md). Each operation checks the rights the key carries, so the same
object can be safe to share read-only and dangerous to share writable.

Every object is made from untyped memory with `Untyped.Retype`; the nucleus never allocates
memory on its own. Most objects are common to all targets. Frames, page tables, address spaces
and ASID pools are architecture-specific: their shape follows the hardware's memory management
unit.

## Memory

### Untyped

A range of free physical memory. Its one operation turns part of it into new
objects.

| Operation | Effect |
|---|---|
| Retype | Create one or more objects of one kind from the unused part of the range, and install keys to them in consecutive slots of a key table |

### Frame

A page of physical memory that can be mapped into address spaces.

| Operation | Effect |
|---|---|
| Map, Unmap | Map the frame at a virtual address, with rights no greater than the key's; remove the mapping |
| GetAddress | Report the frame's physical extent, for programming DMA (needs Grant) |
| CleanData, InvalidateData, CleanInvalidateData, UnifyInstruction | Cache maintenance on a byte range, for device I/O and freshly written code |

### Page table

One level of a translation table.

| Operation | Effect |
|---|---|
| Map, Unmap | Install the table as an address space's root or under another table; remove an empty table |

### Address space

A translation context together with the key table its threads use. With its
key table it forms a component, the unit of protection.

| Operation | Effect |
|---|---|
| Bind | Attach the component's key table, once, before the address space is used |
| Activate | Make the address space the current translation context |
| CreateInvocation | Export an entry point, producing an invocation others can call |
| CreateStackPool, DestroyStackPool | Provide, or remove, the stacks that incoming calls run on |
| Retire | Tear the address space down |

### ASID pool

Hands out hardware address-space identifiers, so switching address spaces needs no
full TLB flush. Its `Assign` operation gives an address space an identifier.

## Capabilities

### Key table

A component's flat table of capabilities, described under
[Capabilities](Capabilities.md).

| Operation | Effect |
|---|---|
| CopyDerive | Copy a capability to a slot of this or another table, with equal or fewer rights and optionally a badge |
| Move | Move a capability between slots or tables |
| Delete | Delete the capability in a slot |
| Revoke | Reserved; the nucleus currently rejects it |

## Execution and time

### Thread

A thread of execution. A thread is not tied to one component: a call through an
invocation carries it into the callee's address space and back.

| Operation | Effect |
|---|---|
| Return | Finish the current call and resume the caller; available to every thread through a fixed slot |
| Grant | Install a capability in the thread's table |
| Suspend, Resume | Stop and restart the thread |
| Retire | Cancel anything pending and destroy the thread (needs Retire) |

### Time

A budget of CPU time on one core. Budgets travel with threads across calls, so work
done for a client is paid from the client's time.

| Operation | Effect |
|---|---|
| Split | Create a new time object funded from this one |
| Transfer, Merge | Move part of a budget into another time object; absorb another's whole budget |
| Query | Report the remaining budget |

### Scheduler

The authority to act as a user-space scheduler for a set of threads. The nucleus
only carries out its decisions. See [Scheduling](Scheduling/index.md).

| Operation | Effect |
|---|---|
| ConfigureThread, StartThread | Give a new thread its address space, entry point, stack and time, and make it runnable |
| BindDispatcher, ConfigureActivation | Choose the thread that makes scheduling decisions, and the events that wake it |
| Dispatch | Run a chosen thread until the dispatcher is next woken |
| ArmTimer | Wake the dispatcher at an absolute deadline |
| BindEventCount | Name the event count the nucleus advances on scheduling events |
| ShareRegion, AssignRecord | Share memory where the nucleus publishes the state of the scheduler and its threads, readable without a system call |
| Adopt, MoveThread | Nest a new scheduler under this one, and move threads between them |

## Communication

### Invocation

An entry point exported by another component. Calling it is a protected
procedure call: the calling thread itself moves into the target, runs the entry point on a stack
from the target's pool and returns with up to six result words. Calls nest up to sixteen deep.
See [PPC](Communication/PPC.md).

| Operation | Effect |
|---|---|
| Call | Call the entry point with up to six argument words (needs Call) |
| CallWithKey | Call, and lend one key to the callee for the duration of the call |

### Notification

A word of signal bits that coalesce until consumed; also how interrupts are
delivered.

| Operation | Effect |
|---|---|
| Signal | Set bits — the key's badge if it has one — and wake one waiter |
| Await, Poll | Wait for bits and consume them, with an optional timeout; take any pending bits without waiting |

### Event count

A counter that only goes up, for flow control between producers and consumers.

| Operation | Effect |
|---|---|
| Advance | Increase the count and wake every waiter whose target is reached |
| Await, Read | Wait until the count reaches a target, with an optional timeout; read it without waiting |

### Wait set

Lets one thread wait on several notifications and event counts at once.

| Operation | Effect |
|---|---|
| AddMember, UpdateMember, RemoveMember | Manage the set's members and the condition each waits for |
| Await | Wait until at least one member is ready and report which |

See [Event counts and notifications](Communication/Event-Counts-and-Notifications.md).

## Devices and debugging

### IRQ control

Authority over the machine's interrupt lines. `Issue` creates an IRQ handler
for one line.

### IRQ handler

One interrupt line, delivered to a driver as a notification.

| Operation | Effect |
|---|---|
| SetNotification, Clear | Deliver the line's interrupts to a notification; stop delivering them |
| Ack | Re-enable the line once the driver has handled an interrupt |
| Query | Report how many interrupts the line has had and how long they took |
| Retire | Release the line |

### Debug console

Text output for debugging. Its one operation, `Write`, prints a string;
whether any component gets this key is a policy decision.
