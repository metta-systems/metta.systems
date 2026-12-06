+++
title "Protection domains"
weight 50
+++

AddressSpace and related concepts; how AS are switched as threads migrate etc.

#### Entry points

Although a protection domain is somewhat analogous to a process, it has a considerably different program structure and life-cycle.
- A process on a typical operating system will have a `main` function which is invoked by the system when the process is created. When the main function returns the process is destroyed. 
- By comparison a protection domain has three entry points: `init`, `notified` and, optionally, `protected`.

(from [Microkit](https://docs.sel4.systems/projects/microkit/tutorial/part1.html))
