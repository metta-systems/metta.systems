+++
title "Cross-Domain Communication (PPC)"
weight 10
+++

## Cross-Domain Communication (PPC)

Single address space enables zero-copy via shared buffers. No marshaling needed - just grant the capability.

### IPC Methods Comparison

|Method|Use Case|Latency|Details|
|---|---|---|---|
|**Buffer Sharing**|Large data (video, packets)|~50-100 cycles|Zero-copy, kernel validates cap not data|
|**Synchronous Call**|Small messages (≤6 words)|~200-500 cycles|Register-based, direct domain switch|
|**Notifications**|IRQs, wakeups, completion|~30 cycles|Bitmap-based, coalescing, non-blocking|
|**Event Counts**|Streaming, flow control|~30 cycles|Monotonic counter, exact counts|

### Buffer Sharing Pattern

```rust
// Large buffer sharing pattern (Nemesis-style)

// Producer creates buffer in shared region
let buf: BufferCap<ReadWrite> = Buffer::create(
    64 * 1024,  // 64KB
    BufferFlags::CACHED | BufferFlags::SHARED,
)?;

// Write video frame directly (no copy)
let frame_data = buf.as_mut_slice();
encoder.write_frame(frame_data);

// Derive read-only cap for consumer
let consumer_view = buf.derive(Rights::READ)?;

// Grant to consumer domain + notify
consumer_domain.grant(consumer_view)?;
consumer_notify.signal(FRAME_READY)?;

// Consumer reads same physical memory - zero copy!
```

### Buffer Pool Pattern

```
   Producer                    Consumer
┌───────────┐                ┌───────────┐
│  [Full]   │                │[Reading..]│
│  [Full]   │      ⇄         │  [Empty]  │
│[Writing..]│                │  [Empty]  │
└───────────┘                └───────────┘

Ring buffer of BufferCaps - producer fills, consumer drains.
No allocation in hot path.
```

From [Gernot's blog](https://microkerneldude.wordpress.com/2019/03/07/how-to-and-how-not-to-use-sel4-ipc/)

> IPC is a user-controlled context switch with benefits.
> - Chuck Gray

![seL4 Chuck Gray IPC](../image/seL4-ChuckGray-IPC.png)
(**migrating threads**)

You switch to a different thread (usually in a different address space), without involving the scheduler. The _benefit_ is that you get to carry along a bit of data.

> IPC is the seL4 mechanism for implementing cross-domain function calls.

![seL4 PPC](../image/seL4-PPC.png)

Present seL4 mainline has the clients represented implicitly, but this being fixed with the introduction of **explicit reply capabilities** in the [new mixed-criticality (MCS) kernel](https://ts.data61.csiro.au/projects/TS/realtime.pml) that is making its way through verification, and will eventually replace mainline. The MCS kernel makes invocation more like a function call, by providing passive servers, effectively resulting in *a migrating-threads model*.

## Accounting

IPC should make it possible to account for server work done on behalf of a client (it is attributable to the client). 

# Videos

[L4 history, IPC consistency details by Gernot](https://www.youtube.com/watch?v=j2OPK2tFXp0)

# From Vesper wiki (@todo Merge this)

Interprocess communication provides a way for thread of execution to cross Protection Domain (PD) boundaries.

The Vesper microkernel provides a message-passing IPC mechanism for communication between threads. The same mechanism is also used for communication with kernel-provided services. Messages are sent by invoking a capability to a kernel object. Messages sent to `Endpoint` are destined for other threads, while messages sent to other objects are processed by the kernel.

IPC mechanism allows for sharing some area of memory between kernel and one or more user applications, to avoid costly memory copy-in and copy-out.

Basic IPC is done via syscalls:

* Send
  - send to a capability
* Non-blocking Send
  - non-blocking send to a capability
* Call
  - call a capability (send followed by recv?)
* Recv
  - receive from an endpoint
* Non-blocking Recv
  - receive but don't block if nothing to receive
* Reply
  - send to a one-off reply capability
* Reply-then-Recv
  - send reply atomically followed by a recv

These are performed on capabilities.

Additional kernel operations are implemented as calling certain exposed capabilities.

Logically, the kernel provides three system calls, `Send`, `Receive` and `Yield`. However, there are also combinations and variants of the basic `Send` and `Receive` calls, e.g. the `Call` operation, which consists of a send followed by a `Receive` from the same object. Methods on kernel objects other than endpoints and notifications are all mapped to `Send` or `Call`, depending on whether or not the method returns a result. The `Yield` system call is not associated with any kernel object and is the only operation that does not invoke a capability.

### Endpoints

`Endpoint`s allow a small amount of data and capabilities (namely the IPC buffer) to be transferred between two threads. Endpoint objects are invoked directly using the system calls described above.

IPC `Endpoint`s use a rendezvous model and as such are synchronous and blocking. An `Endpoint` object may queue threads either to send or to receive. If no receiver is ready, threads performing the `Send` or `Call` system calls will wait in a queue for the first available receiver. Likewise, if no sender is ready, threads performing the `Recv` system call or the second half of `ReplyRecv` will wait for the first available sender.

### Capability Transfer

Messages may contain capabilities, which will be transferred to the receiver, provided that the endpoint capability invoked by the sending thread has `Grant` rights. An attempt to send capabilities using an endpoint capability without the `Grant` right will result in transfer of the raw message, without any capability transfer.

# From Metta wiki (@todo Merge this)

## Higher-level IPC primitives

### Pebble portals - to use in Metta, but not in Vesper

IPC makes use of portals - pieces of code, used as trampolines into the kernel to do the thread switch. These portals can be re-generated by the optimizing loader (OMOS) without giving up flexibility and protection but gaining additional speed by optimizing generic things like `thread_self()` call which can be done completely in userspace.

 * One-way
 * Idempotent
 * Reliable
 * Portals (allow ad-hoc optimized IPC paths).

[Pebble](/products/Metta/Prior-Art/Pebble.md)

A **portal** is a piece of trusted code that transfers the calling thread from the invoking task to the invoked task and may perform additional actions (parameter modification, virtual memory, etc.).
 - portal code is generated dynamically and performs portal-specific actions.
 - portal code runs in kernel mode and may access or modify private data structures belonging to certain servers (e.g. VM).
 - portal code has no loops and may not be blocked (fixme: page faults?).
 - each task has a private portal table.
 - portals are managed by portal manager.
 - portals are created in pairs, a call portal and a return portal. The return portal may be shared.
 - a short-circuit portal implements the operation without switching to another task. It is similar to the Unix null system call getpid().
 - managing the portal table is crucial for enforcing protection (file access, server access, etc.) and safety (sandboxing, interposition, etc.).
 - the portal code is specialized for the particular client and server.
 - the portal code is instantiated from a template at the time that the portal is opened.
 - a task may invoke only the portals it can explicitly open or those it has inherited from its parent.
 - portal code and portal tables may be shared between domains.

**IPC** mechanism is atomic. Any minimal IPC operation is restartable. To make multistep IPC operations restartable portal code updates thread activation record to point to next step (or, if IPC operation is idempotent, does nothing).

### Portal Specification

The portal specification includes:

 - amount of state to save/restore.
 - level of trust between invoking and invoked domain (e.g. for stack sharing).
 - parameter manipulations:
   - none
   - a constant
   - a function of nucleus-visible state
   - a piece of code that was registered by a trusted server (e.g. dynamic sharing of memory windows)
 - identity and entry point of invoked domain.

### Portal Invocation

Source: [@es99]
To transfer control to B, A’s thread executes a trap instruction, which transfers control to the nucleus. The nucleus determines which portal A wishes to invoke, looks up the address of the associated portal code, and transfers control to the portal code. The portal code is responsible for saving registers, copying arguments, changing stacks, and mapping pages shared between the domains. The portal code then transfers control to component B.

![portal transfer](../image/portal_transfer.png)

As part of a portal traversal, the portal code can manipulate the page tables of the invoking and/or invoked protection domains. This most commonly occurs when a thread wishes to map, for the duration of the portal invocation, a region of memory belonging to the invoking protection domain into the virtual address space of the invoked protection domain; this gives the thread a window into the address space of the invoking protection domain while running in the invoked protection domain. When the thread returns, the window is closed. <-- ''this is due to observation that IPC usually contains either small paramaters that fit into registers or big parameters that can easier be mapped as whole page or several pages of memory.''

Such a memory window can be used to save the cost of copying data between protection domains. Variations include windows that remain open (to share pages between protection domains), windows that transfer pages from the invoking domain to the invoked domain (to implement tear-away write) and windows that transfer pages from the invoked domain to the invoker (to implement tear-away read).

Note that although the portal code may modify VM data structures, only the VM manager and the **portal manager** (generates optimized portal code, the only component permitted to manipulate portal tables) share the knowledge about these data structures. The nucleus itself is oblivious to those data structures.

Portal code may **never block** and may not contain loops. This is essential to ensure that the portal can be traversed in a small, finite amount of time. If the portal has to block (e.g. the invoked domain’s stacks queue is empty), then the portal code transfers control to the scheduler, inside which the calling thread is waiting for the resource.

### Portal code generation

Portal code is generated at runtime by portal manager, using code templates provided by various managers involved in portal invocation and client-server interface specification (level of trust, processing of arguments and return values).

> cache flushing. We can reduce this time by employing various techniques used for run-time code generation, e.g., the techniques used by VCODE [@englerVCODERetargetableExtensible1996].


[GNU lightning](http://www.gnu.org/software/lightning/manual/lightning.html), a code generation system based on VCODE and similar in structure and operation.

libjit

----

Source: [@bershadLightweightRemoteProcedure1990]
> Multiple processors are used to reduce LRPC latency by caching domain
contexts on idle processors. As we show in Section 4, the context switch that
occurs during an LRPC is responsible for a large part of the transfer time. This time is due partly to the code required to update the hardware’s virtual memory registers and partly to the extra memory fetches that occur as a result of invalidating the translation lookaside buffer (TLB).

> LRPC reduces context-switch overhead by caching domains on idle processors.
When a call is made, the kernel checks for a processor idling in the context of
the server domain. If one is found, the kernel exchanges the processors of the
calling and idling threads, placing the calling thread on a processor where the
context of the server domain is already loaded; the called server procedure can
then execute on that processor without requiring a context switch. The idling
thread continues to idle, but on the client’s original processor in the context of the client domain. On return from the server, a check is also made. If a processor is idling in the client domain (likely for calls that return quickly), then the processor exchange can be done again.

#### Fluke

Utah-Mach. [@fordEvolvingMachMigrating1994] changed Mach IPC semantics to migrating RPC which is based on thread migration between address spaces, similar to the ''Clouds model [@bernabeu-aubanArchitectureRaKernel1988].'' Substantial performance gain was achieved, a factor of 3 to 4.
