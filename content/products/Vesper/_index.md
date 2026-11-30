+++
title = "Vesper"
template = "products/Vesper/landing.html"
page_template = "products/Vesper/document.html"
sort_by = "none"
weight = 10
[extra]
logo = "images/vesper-logo.png"
tagline = "Woo-hoo hyperspace!!"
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


Design Requirements.md
Capabilities.md
Kernel Objects.md
System Call ABI.md
Memory/
  Memory Model.md
  Translation Tables.md
  MMU Bring-up.md
Communication/
  IPC.md
  Event Counts and Notifications.md
  Zero-copy Buffers.md
  Upcalls and Activations.md
  Rendezvous Endpoints.md
Scheduling/
  Scheduling.md
  Event Kernel Model.md
  Real Time.md
Interrupts.md
Boot.md
Protection Domains.md
Debugging and Testing.md
