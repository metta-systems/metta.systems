+++
draft #true
title "Merge me"
+++

#todo Clean up these paragraphs a bit, they are mixture of two similar articles from the old wiki:

Scheduling can be viewed as the process of multiplexing the CPU resource between computational tasks. The schedulable entity of an operating system often places constraints both on the scheduling algorithms which may be employed and the functionality provided to the application.

The recent gain in popularity of multi-threaded programming due to languages such as Modula-3 has led many operating system designers to provide kernel-level thread support mechanisms. The kernel therefore schedules threads rather than processes. Whilst this reduces the functionality required in applications and usually results in more efficient processor context-switches, the necessary thread scheduling policy decisions must also be migrated into the kernel. As pointed out in \[Barham 96], this is highly undesirable.

Since nano-kernel avoids policies, implementing a scheduling policy inside the kernel is unadvisable.

Scheduling must be delegated to user-level scheduler and kernel should only provide thread manipulation and interrupt support functions necessary. Capability model provides a way for server holding capability to a thread to manipulate it's registers and stack.

A library OS implementation of scheduling is therefore possible.

The desire to move such decisions out of the kernel make interesting variants where actual scheduling is performed by the user-level domain scheduler upon an **upcall** from the kernel.

(see-also:: [[Nemesis bits]])

RT-friendly scheduling in seL4:
![seL4 Benno scheduling](../image/seL4-Benno-scheduling.png)

(see-also:: [[Composite]]) does user-level scheduling.
