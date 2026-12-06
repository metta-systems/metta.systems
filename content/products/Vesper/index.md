+++
title "Vesper"
description "A substrate for scalable performant Metta nodes."
weight 20
layout "/products/Vesper/_landing.html"
extra subtitle="Capability-based nanokernel" mark_image="/products/Vesper/image/mark-vesper.webp" art_image="/image/art-server.webp"
+++

# 🧠 Vesper

#kernel

Vesper is a tiny kernel used as a base for Metta OS.

It tries to remain small and secure. To achieve this, kernel functionality is extremely limited - it provides only `address space isolation` and `IPC` via `capabilities`, after boot-up kernel does not allocate any memory itself.

Key factors:
- small trusted core
- single address space
- capability-based access

```
A capability-based single-address-space nano-kernel.
```

> It provides mechanisms but not policies. Vesper tries to move as many policy decisions as possible to the library OS.

- $ Single-address-space is a mechanism for providing pointer transparency between processes. Sharing a buffer is nearly as simple as passing out its address. Even though single-address-space is not a basic requirement and may be seen as an imposed policy decision, it does provide mechanism for efficient data passing between protection domains. This is important for modern media-rich communications.
- $ IPC is a mechanism providing secure interaction between processes.
- $ Capabilities are a mechanism providing access rights control and universal authority delegation for OS objects.
- $ Interrupts come from hardware, usually in privileged mode and kernel is responsible for translating them into invocations of the device drivers' handlers. This is a hardware mechanism,  all policy decisions about interrupts are delegated to the library OS. 

![vesper logo](image/vesper-logo.png)

---

## Overview

The kernel only provides the IPC calls necessary for safe transfer of control between protection domains.

Exokernel's distinctive trait is that it provides mechanisms but not policies. Vesper tries to move as many policy decisions as possible to the library OS.

* IPC is a mechanism providing secure interaction between processes.

* Capabilities are a mechanism providing access rights control and universal authority delegation for OS objects.

* Interrupts come from hardware, usually in privileged mode and kernel is responsible for translating them into invocations of the device drivers' handlers.

* Single-address-space is a mechanism for providing pointer transparency between processes. Sharing a buffer is nearly as simple as passing out its address. However, single-address-space could be implemented by mapping frames to same virtual addresses in different processes. Therefore, the SAS property is a policy, not mechanism and could be moved to library OS. Vesper therefore does not dictate specific address space arrangements.

The rest of the OS functionality is based on capabilities implemented by various servers in the library OS. Capabilities could be selectively interposed on to allow servers to implement custom memory allocation, scheduling and security policies.

---

🧠 Vesper is a capability-based nanokernel.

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
  * [Memory Allocation](./Memory/Allocators.md)
* Communication/
  * [PPC](./Communication/PPC.md)
  * [Event Counts and Notifications](./Communication/Event-Counts-and-Notifications.md)
  * [Zero-copy Buffers](./Communication/Zerocopy-Buffers.md)
  * [Upcalls and Activations](./Communication/Upcalls-and-Activations.md)
  * [Rendezvous Endpoints](./Communication/Rendezvous-Endpoints.md)
* Scheduling/
  * [Scheduling](./Scheduling/index.md)
  * [Event Kernel Model](./Scheduling/Event-Kernel-Model.md)
  * [Real Time](./Scheduling/Real-Time.md)
* [Boot](Boot.md)
* [Protection Domains](Protection-Domains.md)
* [Debugging and Testing](Debugging-and-Testing.md)
