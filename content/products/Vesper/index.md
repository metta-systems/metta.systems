+++
title "Vesper"
description "TODO Add proper description."
weight 20
layout "/products/Vesper/_landing.html"
extra subtitle="Capability-based nanokernel" mark_image="/products/Vesper/image/mark-vesper.webp" art_image="/image/art-server.webp"
+++

Vesper is a capability-based nanokernel.

It strives to remain small and secure. To achieve this, kernel functionality is extremely limited - it provides only address space isolation and PPC via capabilities, it does not allocate any memory itself nor has any active threads.

## Overview

The kernel only provides the PPC calls necessary for safe transfer of control between protection domains.

Its distinctive trait is that it provides mechanisms but not policies. Vesper tries to move as many policy decisions as possible to the library OS.

* Capabilities are a mechanism providing access rights control and universal authority delegation for OS objects.

* PPC is a mechanism providing secure interaction between processes.

* Time is a mechanism for implementing userspace scheduling.

* Single-address-space is a(n entirely optional) mechanism for providing pointer transparency between processes. Sharing a buffer is nearly as simple as passing out its address. However, single-address-space could be implemented by mapping frames to same virtual addresses in different processes. Therefore, the SAS property is a policy, not mechanism and could be moved to library OS. Vesper therefore does not dictate specific address space arrangements.

The rest of the OS functionality is based on capabilities implemented by various servers in the library OS. Capabilities could be selectively interposed on to allow servers to implement custom memory allocation, scheduling and security policies.

A minimal virtual memory management primitive supported by kernel via Untypeds.


* [Design Requirements](Design-Requirements.md)
* [Capabilities](Capabilities.md)
* [Kernel Objects](Kernel-Objects.md)
* [System Call ABI](System-Call-ABI.md)
* Memory/
  * [Memory Model](./Memory/Memory-Model.md)
  * [Translation Tables](./Memory/Translation-Tables.md)
  * [MMU Bring-up](./Memory/MMU-Bringup.md)
* Communication/
  * [IPC](./Communication/IPC.md)
  * [Event Counts and Notifications](./Communication/Event-Counts-and-Notifications.md)
  * [Zero-copy Buffers](./Communication/Zerocopy-Buffers.md)
  * [Upcalls and Activations](./Communication/Upcalls-and-Activations.md)
  * [Rendezvous Endpoints](./Communication/Rendezvous-Endpoints.md)
* Scheduling/
  * [Scheduling](./Scheduling/index.md)
  * [Event Kernel Model](./Scheduling/Event-Kernel-Model.md)
  * [Real Time](./Scheduling/Real-Time.md)
* [Interrupts](Interrupts.md)
* [Boot](Boot.md)
* [Protection Domains](Protection-Domains.md)
* [Debugging and Testing](Debugging-and-Testing.md)
