+++
title "Event Kernel Model"
weight 10
+++

See [Event Kernels](/journal/2026-09-02-event-kernels.md)

migrate that post here? duplicate?


The kernel has no threads of its own: it runs only on behalf of the thread that trapped or the interrupt that fired, on one kernel stack per CPU.

This should probably go somewhere together with the kernel model (latency considerations):

- restartable operations to perform long-running operations, with interrupts checks and early exits, restarting process re-enters the long-running kernel operation. (running state is saved in process' syscall invocation)

![seL4 incremental consistency](../image/seL4-incremental-consistency.png)
