+++
title "Event Kernel Model"
weight 10
+++

See [Event Kernels](/journal/2026-09-02-event-kernels.md)

migrate that post here? duplicate?


The kernel has no threads of its own: it runs only on behalf of the thread that trapped or the interrupt that fired, on one kernel stack per CPU.

## Process model and interrupt model

A *process-model* kernel gives every thread its own kernel stack, so a thread can block in the
middle of a kernel operation. An *interrupt-model* kernel, like Vesper, has one kernel stack per
CPU: a kernel operation either finishes or records how far it got, and the stack is reused for
the next event [@fordInterfaceExecutionModels1999].

- The interrupt model saves memory. Mach's average per-thread kernel memory overhead fell by 85%
  when it moved to a partial interrupt model [@dravesControlTransferOperating1994;
  @dravesUsingContinuationsImplement1991].
- In preemption latency an interrupt-model kernel can match an equivalently configured
  process-model kernel; only a fully preemptible process-model kernel does better.
- Interrupted operations must be restartable, which also gives a purely atomic kernel API:
  thread state can always be read and recreated, because no thread is ever stuck halfway
  through the kernel.

This should probably go somewhere together with the kernel model (latency considerations):

- restartable operations to perform long-running operations, with interrupts checks and early exits, restarting process re-enters the long-running kernel operation. (running state is saved in process' syscall invocation)

![seL4 incremental consistency](../image/seL4-incremental-consistency.png)
