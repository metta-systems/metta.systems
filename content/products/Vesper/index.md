+++
title "Vesper"
description "The capability nanokernel at the base of Mettā OS."
weight 20
layout "/products/Vesper/_landing.html"
extra subtitle="Capability-based nanokernel" mark_image="/products/Vesper/image/mark-vesper.webp" art_image="/image/art-server.webp"
tags "kernel" "nucleus"
+++
# 🧠 Vesper

Vesper is the nanokernel at the base of Metta OS. It is deliberately small: the kernel does only
what cannot safely be done anywhere else, and everything else — memory management, scheduling
policy, device drivers, naming — lives in servers and libraries in user space.

> Vesper provides mechanisms, not policies.

## Design at a glance

**Capabilities are the only authority.** Every kernel object — memory, address spaces, threads,
communication channels, interrupts — is reached through a capability in a component's capability
table. Holding the capability is the permission; there is no ambient authority. Capabilities can
be copied, narrowed, delegated and revoked, and a server can interpose on them to impose its own
memory, scheduling or security policy. See [Capabilities](Capabilities.md) and
[Kernel objects](Kernel-Objects.md).

**One system call.** The kernel has a single entry point, `CapInvoke`. Managing capabilities,
retyping memory, mapping pages and communicating are all invocations of some capability. See
[System call ABI](System-Call-ABI.md).

**The kernel allocates no memory.** After boot all free memory is handed to user space as
*untyped* capabilities. User-level managers retype it into kernel objects, so every byte the
kernel uses is paid for by whoever holds the authority. See [Memory allocation](Memory/Allocators.md).

**Isolation without a layout policy.** The kernel isolates address spaces through translation-table
capabilities with map and unmap operations, and does not care how those spaces are laid out. Metta
builds a [single address space](../Metta/Architecture/SASOS.md) on top — every region has a
globally unique address, so sharing a buffer is as simple as passing a pointer — but that is
Metta's policy, not Vesper's. See [Memory model](Memory/Memory-Model.md).

**Threads migrate between protection domains.** A protection domain is a component: a capability
table plus an address space. Calling a server does not wake a server thread; the caller's own
thread moves into the server's component, runs the service and returns. Its time budget travels
with it, so work done on a client's behalf is charged to that client. See
[Protection domains](Protection-Domains.md), [PPC](Communication/PPC.md) and
[Thread migration](Communication/Migrating-Threads.md).

**An event kernel.** The kernel runs on one stack per CPU and never blocks inside itself. Long
operations are restartable: they record their progress and can be preempted and resumed, which
keeps interrupt latency low. See [Event kernel model](Scheduling/Event-Kernel-Model.md).

**Scheduling in user space.** The kernel provides time and dispatch; user-level schedulers decide
who runs. When a scheduling decision is needed, the kernel upcalls the responsible scheduler. See
[Scheduling](Scheduling/index.md).

**Asynchronous events.** Hardware interrupts become notifications delivered to the driver holding
the interrupt's capability, and every decision about handling them is made in user space.
Asynchronous communication uses event counts and notifications, and bulk data moves through
zero-copy buffers. See [Event counts and notifications](Communication/Event-Counts-and-Notifications.md)
and [Zero-copy buffers](Communication/Zerocopy-Buffers.md).
