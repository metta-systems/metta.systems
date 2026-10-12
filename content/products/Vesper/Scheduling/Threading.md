+++
draft #true
title "Merge me"
+++

Vesper provides threads to represent an execution context *and manage processor time*. A thread is represented by its thread control block object (TCB). Each TCB has an associated CapSpace and VSpace which may be shared with other threads. A TCB may also have an IPC buffer, which is used to pass extra arguments during IPC or kernel object invocation that do not fit in the architecture-defined message registers. While it is not mandatory that a thread has an IPC buffer, it will not be able to perform most kernel invocations, as they require cap transfer. Each thread belongs to exactly one security domain (*this is probably not necessary*).

#### Structures notes

  * `kern__thread_create` creates a thread in nester address space, inits thread stack to point to in-kernel thread booter. Activation is not created until first thread's upcall. Thread is added to runnable queue.

  * when scheduler donates cpu time to newly created thread, a new activation is created and thread boot upcalls into target space's thread entrypoint.

  * whenever thread returns from the entrypoint, it is about to exit – all resources are cleaned up, activations terminated and thread destroys itself. (same as calling `kern__thread_destroy`)


For modern OS a for-free thread distributability is crucial (@sa Alpha kernel).

---

 #todo these need final summarisation

#### Threads / Activations \[migrating threads model]

Migrating threads implementation. Threads start living in kernel and make excursions to user tasks and above.
Mach style - thread/activation duality with similar semantics to Mach's.

Separation between "kernel" and "glue code".

Tasks make "bindings" which declares which interfaces and calls they can perform. Security checks are performed when binding. Token revocation can happen during runtime as well at interface granularity level (?).

**\[atomic-osdi99]**:

scheduler activations \[2]

Quicksilver \[17] and Nonstop \[3] are transactional operating systems; in both of these systems, the kernel provides primitives for maintaining transactional semantics in a distributed system. In this way, transactional semantics are provided for high-level services such as ﬁle operations even though the basic kernel operations on which they are built may not be.

#### IPC

Atomic "stateless" IPC - no continuations.
Purely atomic kernel API \[Fluke, atomic-osdi99].

both process- and interrupt-models are possible for testing thanks to fluke architecture.
(process-model improves preemptibility, interrupt-model improves memory usage)

 * In terms of preemption latency, an interrupt-model kernel can perform as well as an equivalently conﬁgured process-model kernel, but a fully-preemptible process-model kernel provides the lowest latency.

> from sel4: (seL4 is a single kernel-stack operating system)

process-fully-preemptible model is good for low-latency desktop.
interrupt-partially-preemptible shall be fine for embedded/memory constrained devices and appliances.

> For example, Mach’s average per-thread kernel memory overhead was reduced by 85% when the kernel was changed to use a partial interrupt model \[10, 11].
