+++
title "Real Time"
weight 20
+++

Also,
> Mixed Criticality Support (MCS)

From seL4:

At the moment this is not a real-time kernel. It has a small number of potentially long-running kernel operations that are not pre-emptable (e.g., endpoint deletion and recycling, scheduling, frame and CapNode initialisation). This may change in future versions.

The seL4 real-time kernel is merged and [is available](https://docs.sel4.systems/releases/sel4#mixed-criticality-support-mcs--realtime):

> As of seL4 version 11.0.0, this is now provided via the kernel configuration option `KernelIsMCS` in CAmkES which should be set to `ON` which switch the scheduler implementation and enable the MCS API.

Latest [Manual](http://sel4.systems/Info/Docs/seL4-manual-10.1.1-mcs.pdf).


| Type of activity | Best-effort                                                          | Soft RT       | Hard RT                                                                                   |
| ---------------- | -------------------------------------------------------------------- | ------------- | ----------------------------------------------------------------------------------------- |
| Time sensitivity | time is fungible,<br>only the amount of time allocated has relevance | \<in between> | time is not fungible,<br>the time allocation has no value if it occurs after the deadline |

RT-friendly scheduling in seL4:

![seL4 Benno scheduling](../image/seL4-Benno-scheduling.png)
