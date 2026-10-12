+++
draft #true
title "Merge me"
+++

Upcalls let user processes make better scheduling decisions when activated by the kernel scheduler. 
In particular, the user-level scheduler in each process may choose which thread to execute now based on application-specific knowledge. 

(see-also:: [[Nemesis bits]])

Upcalls work much like signal handlers - there is usually ONE entry point to the domain, which is invoked by the kernel and given a bit of process context to perform userspace scheduling.
