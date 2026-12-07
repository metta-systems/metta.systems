+++
title "Scheduling"
weight 80
+++

Vesper keeps scheduling policy out of the kernel. The nucleus decides nothing about who runs or
for how long; it only carries out the decisions of schedulers running in user space, and tells
them when something happens that they need to react to.

Barham makes the case for this [@barhamDevicesMultiserviceOperating1996, §3.6]:

> The recent gain in popularity of multi-threaded programming […] has led many operating system
> designers to provide kernel-level thread support mechanisms. The kernel therefore schedules
> threads rather than processes. Whilst this reduces the functionality required in applications
> and usually results in more efficient processor context-switches, the necessary thread
> scheduling policy decisions must also be migrated into the kernel. […] This is highly
> undesirable.

## The pieces

**Time** is a CPU budget on one core, held as a capability. Each core starts with a root time
object; schedulers split it into smaller budgets and hand them to threads. When a thread calls
into another component, it keeps spending its own time there, so work a server does for a client
is paid for by the client.

**Threads** are created inert from untyped memory. Nothing runs until a scheduler configures the
thread — its address space, entry point, stack and time — and starts it.

**A scheduler** is a `Scheduler` capability plus a *dispatcher*: an ordinary thread that makes the
decisions. See [Kernel objects](../Kernel-Objects.md) for the operations.

## The dispatch loop

The dispatcher works in a loop:

1. It picks a runnable thread, by whatever policy it implements.
2. It asks the nucleus to dispatch that thread, optionally with a limit on how long to run it.
3. The thread runs until something happens that the dispatcher must know about. The nucleus then
   returns to the dispatcher with the reasons, several at once if they coincide:

   | Reason | Meaning |
   |---|---|
   | Blocked, yielded | The thread waited for something, or gave up the CPU |
   | Exhausted | The thread's time budget ran out |
   | Limit | The dispatch limit was reached |
   | Faulted, exited | The thread faulted or finished |
   | Event | Something the dispatcher subscribed to happened |
   | Timer | The dispatcher's own timer reached its deadline |
   | Child failed | A nested scheduler's dispatcher failed, and its threads were suspended |

The dispatcher chooses which events wake it: a thread becoming runnable, or a time budget being
refilled. It can also arm a timer for an absolute deadline, which is how time slices and
real-time deadlines are built. The nucleus can additionally advance an event count on scheduling
events, so other threads can follow the scheduler's activity.

## Seeing thread state without a system call

A scheduler needs to know the state of its threads all the time, and asking the kernel each time
would be too slow. Instead it shares some of its own memory with the nucleus. The nucleus
publishes a record there for the scheduler and one for each of its threads: run state, which CPU
the thread is on, whether it has time or is waiting for budget, and counters. The scheduler reads
them as ordinary memory.

The records are a one-way channel. The nucleus never reads them back, so a scheduler that
overwrites them only misleads itself. Each record carries a sequence number, so a reader can tell
when it caught the nucleus mid-update and retry.

## Nested schedulers

Schedulers form a tree. Each core has a root scheduler, which can adopt new schedulers as its
children and move threads between itself and a child. A parent funds its children from its own
time, so a real-time scheduler and a best-effort one can share a machine, each with a guaranteed
share. If a child's dispatcher fails, its threads are suspended and the parent is told, so one
broken scheduler cannot take the system down with it.

See [Real time](Real-Time.md) for how this serves mixed-criticality workloads, and
[Event kernel model](Event-Kernel-Model.md) for how the nucleus itself stays preemptible.

## Where the ideas come from

- **Nemesis**: scheduling in user space, with the kernel only activating a domain's scheduler.
- **Composite**: CPU time as capabilities that travel with threads, and hierarchical user-level
  schedulers.
- **Fluke**: CPU inheritance scheduling, where threads donate the CPU to one another and a root
  scheduler per CPU sources all time.
- **Scheduler activations** [@andersonSchedulerActivationsEffective1992]: the kernel tells the
  user-level scheduler about events instead of deciding on its own.
