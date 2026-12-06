+++
title "Event Kernel Model"
+++

See [Event Kernels](/journal/2026-09-02-event-kernels.md)

migrate that post here? duplicate?


This should probably go somewhere together with the kernel model (latency considerations):

- restartable operations to perform long-running operations, with interrupts checks and early exits, restarting process re-enters the long-running kernel operation. (running state is saved in process' syscall invocation)

![seL4 incremental consistency](../image/seL4-incremental-consistency.png)
