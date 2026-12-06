+++
title "Pebble Philosophy and Architecture"
+++
**This is a summary/overview page.**

http://www.bell-labs.com/project/pebble/ - zombie url

Ports vs. portals - means of calling crossdomain code. (portals allow interposing in much the same way as Mach ports).

 * don't forget flask
 * don't forget binding (when components can bind to each other after trader has found appropriate servers - but this can be later invalidated if some components revoke rights on these domains)

> Where L4 implements IPC and minimal virtual memory management in privileged mode, Pebble’s nucleus includes only code to transfer threads from one protection domain to another and a small number of support functions that require kernel mode. (@sa [[#Glue code|glue code]])

Pebble builds on Fluke and Exokernel works by slightly improving on them.

From SPACE it takes cross-domain-calls as generalization of interrupt handling.

> Like Dijkstra’s THE system [@dijkstraStructureTHEMultiprogramming1968], Pebble hides the details of interrupts from higher level components and uses only semaphores for synchronization.

# Philosophy and Architecture

The Pebble philosophy consists of the following four key ideas.

 1. The privileged-mode nucleus is as small as possible. If something can be run at user level, it is.
 2. The operating system is built from fine-grained replaceable components, isolated through the use of hardware memory protection.
 3. The cost of transferring a thread from one protection domain to another should be small enough that there is no performance-related reason to co-locate services.
 4. Transferring a thread between protection domains is done by a generalization of hardware interrupt handling, termed portal traversal. Portal code is generated dynamically and performs portal-specific actions.

#sa [[IPC and PPC#Pebble portals - to use in Metta, but not in Vesper|Portals]]

#dfn tear-away {read,write}

# Scheduling

> ... a portal transfer does not involve the scheduler in any way. (Section 5.4 describes the only exception to this rule.)


> ... and direct transfer of control from clients to their servers without scheduler intervention. <- a benefit for thread-migration

# Glue code

**A distinction should be made between the "kernel" and the "glue code".** The kernel is conceptually a PD much like a user-level task, in which threads can execute, wait, migrate in and out, and so on; its primary distinction is that it is specially privileged and provides basic system control services. Glue code is the low-level, highly system-dependent code that enacts the transitions between all protection domains, both user and kernel.
This distinction between kernel and glue code is often overlooked because both types of code usually execute in supervisor mode and are often linked together in a single binary image. However, this does not necessarily have to be the case; in QNX the 7K nucleus consists of essentially nothing but glue code, while the "kernel proper" is placed in a specially privileged but otherwise ordinary process.
In the presence of migrating threads the distinction between them becomes extremely important.

# Previous works

(As spec'd in Pebble whitepapers)
 - Micro-kernels: Mach [@accettaMachNewKernel1986] and L4 [@liedtkeMicrokernelConstruction1995].
 - Protection domains and portals: SPACE [@probertSPACENewApproach1991].
 - Specialized code generation: Synthesis [@massalinSynthesisEfficientImplementation1992] and Synthetix [@puOptimisticIncrementalSpecialization1995].
 - Efficient parameter passing: LRPC [@bershadLightweightRemoteProcedure1990].
 - Object oriented OS: Spring [@mitchellOverviewSpringSystem1994].
 - Dynamically replaceable components: Kea [@veitchKeaDynamicallyExtensible1996].
 - User-level implementation of high-level abstractions: Exokernel [@englerExokernelOperatingSystem1995]
