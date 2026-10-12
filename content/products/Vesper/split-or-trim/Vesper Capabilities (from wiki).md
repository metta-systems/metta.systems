+++
draft #true
title "Merge me"
+++

### Capability nodes

Containers for capabilities with a way to quickly search them.

A capability is an unforgeable token that references a specific kernel object (such as a thread control block) and carries access rights that control what methods may be invoked. Conceptually, a capability resides in an application’s capability space; an address in this space refers to a slot which may or may not contain a capability. An application may refer to a capability - to request a kernel service, for example - using the address of the slot holding that capability. This means, the Vesper capability model is an instance of a segregated (or partitioned) capability system, where capabilities are managed by the kernel.

Capability spaces are implemented as a directed graph of kernel-managed capability nodes (`KeyNode`s). A `KeyNode` is a table of slots, where each slot may contain further `CapNode` capabilities. An address of a capability in a capability space is the concatenation of the indices of slots within `KeyNode`s forming the path to the destination slot.

Capabilities can be copied and moved within capability spaces, and also sent via IPC. This allows creation of applications with specific access rights, the delegation of authority to another application, and passing to an application authority to a newly created (or selected) kernel service. Furthermore, capabilities can be minted to create a derived capability with a subset of the rights of the original capability (never with more rights). A newly minted capability can be used for partial delegation of authority.

Capabilities can also be revoked to withdraw authority. Revocation recursively removes any capabilities that have been derived from the original capability being revoked. The propagation of capabilities through the system is controlled by a take-grant-based model \[EKE08,Boy09].

\[EKE08] Dhammika Elkaduwe, Gerwin Klein, and Kevin Elphinstone. Verified protection model of the seL4 microkernel. In Jim Woodcock and Natarajan Shankar, editors, Proceedings of Verified Software: Theories, Tools and Experiments 2008, volume 5295 of Lecture Notes in Computer Science, pages 99–114, Toronto, Canada, October 2008. Springer-Verlag.

\[Boy09] Andrew Boyton. A verified shared capability model. In Gerwin Klein, Ralf Huuck, and Bastian Schlich, editors, Proceedings of the 4th Workshop on Systems Software Verification, volume 254 of Electronic Notes in Computer Science, pages 25–44, Aachen, Germany, October 2009. Elsevier.

### Thread control blocks

While Vesper does not dictate any policies about thread control, it provides mechanisms for manipulating thread state if you are given a corresponding capability.

### Interrupt support

System support for interrupts includes enabling/disabling appropriate interrupt lines and access to capabilities that will be called when interrupts arrive.

### Protection domains

Includes manipulation of default memory access rights and capabilities for accessing this memory from the outside.

---

Each userspace thread has an associated *capability space* (KeySpace) that contains the capabilities that the thread possesses, thereby governing which resources the thread can access.

Capabilities reside within kernel-managed objects known as `KeyNodes`. A `KeyNode` is a table of slots, each of which may contain a capability. This may include capabilities to further `KeyNodes`, forming a directed graph. Conceptually a thread’s KeySpace is the portion of the directed graph that is reachable starting with the `KeyNode` capability that is its KeySpace root.

A KeySpace address refers to an individual slot (in some `KeyNode` in the KeySpace), which may or may not contain a capability. Threads refer to capabilities in their KeySpaces (e.g. when making system calls) using the address of the slot that holds the capability in question. An address in a KeySpace is the concatenation of the indices of the `KeyNode` capabilities forming the path to the destination slot.

Capabilities can be copied and moved within KeySpaces, and also sent in messages. Furthermore, new capabilities can be minted from old ones with a subset of their rights. Vesper maintains a capability derivation tree (CDT) in which it tracks the relationship between these copied capabilities and the originals. The revoke method removes all capabilities (in all KeySpaces) that were derived from a selected capability. This mechanism can be used by servers to restore sole authority to an object they have made available to clients, or by managers of untyped memory to destroy the objects in that memory so it can be retyped.

Vesper requires the programmer to manage all in-kernel data structures, including KeySpaces, from userspace. This means that the userspace programmer is responsible for constructing KeySpaces as well as addressing capabilities within them. This chapter first discusses capability and KeySpace management, before discussing how capabilities are addressed within KeySpaces, i.e. how applications can refer to individual capabilities within their KeySpaces when invoking methods.

### KeySpace Creation

KeySpaces are created by creating and manipulating `KeyNode` objects. When creating a `KeyNode` the user must specify the number of slots that it will have, and this determines the amount of memory that it will use. Each slot requires 16 bytes of physical memory and has the capacity to hold exactly one capability. Like any other object, a `KeyNode` must be created by calling Untyped_Retype() on an appropriate amount of untyped memory. The caller must therefore have a capability to enough untyped memory as well as enough free capability slots available in existing `KeyNodes` for the Untyped_Retype() invocation to succeed.

### KeySpace Addressing

When performing a system call, a thread specifies to the kernel the capability to be invoked by giving an address in its KeySpace. This address refers to the specific slot in the caller’s KeySpace that contains the capability to be invoked.

KeySpaces are designed to permit sparsity, and the process of looking-up a capability address must be efficient. Therefore, KeySpaces are implemented as guarded page tables.

A KeySpace is a directed graph of `KeyNode` objects, and each `KeyNode` is a table of slots, where each slot can either be empty, or contain a capability, which may refer to another `KeyNode`. The number of slots in a `KeyNode` must be a power of two. A `KeyNode` is said to have a radix, which is the power to which two is raised in its size. That is, if a `KeyNode` has 2^k slots, its radix would be k. The kernel stores a capability to the root `KeyNode` of each thread’s KeySpace in the thread’s TCB. Conceptually, a `KeyNode` capability stores not only a reference to the `KeyNode` to which it refers, but also carries a guard value.

### Capability Address Lookup

Like a virtual memory address, a capability address is simply an integer. Rather than referring to a location of physical memory (as does a virtual memory address), a capability address refers to a capability slot. When looking up a capability address presented by a userspace thread, the kernel first consults the `KeyNode` capability in the thread’s TCB that defines the root of the thread’s KeySpace. It then compares that `KeyNode`’s *guard* value against the most significant bits of the capability address. If the two values are different, lookup fails. Otherwise, the kernel then uses the next most-significant *radix* bits of the capability address as an index into the `KeyNode` to which the `KeyNode` capability refers. The slot `s` identified by these next *radix* bits might contain another `KeyNode` capability or contain something else (including nothing). If `s` contains a `KeyNode` capability `c` and there are remaining bits (following the *radix* bits) in the capability address that have yet to be translated, the lookup process repeats, starting from the `KeyNode` capability `c` and using these remaining bits of the capability address. Otherwise, the lookup process terminates successfully; the capability address in question refers to the capability slot `s`.

### Addressing Capabilities

A capability address is stored in a Capability Pointer (abbreviated `CapPtr`), which is an unsigned integer variable. Capabilities are addressed in accordance with the translation algorithm described above. Two special cases involve addressing `KeyNode` capabilities themselves and addressing a range of capability slots.

The translation algorithm described above will traverse `KeyNode` capabilities while there are address bits remaining to be translated. Therefore, in order to address a `KeyNode` capability, the user must supply not only a capability address but also specify the maximum number of bits of the capability address that are to be translated, called the *depth limit*.

\[snip graphical explanation]

In summary, to refer to any capability (or slot) in a KeySpace, the user must supply its address. When the capability might be a `KeyNode`, the user must also supply a *depth limit*. To specify a range of capability slots, the user supplies a starting address and a window size.

----

## Fluke.md

(see-also:: [[Fluke|Fluke]])

All references between low-level objects in Fluke are represented as kernel-mediated capabilities. Each primitive object type contains a number of “capability slots.” For example, each thread object contains an address space slot, which refers to the address space in which the thread is to run. Processes can store and manipulate individual capabilities using reference objects, which are kernel objects that hold a single capability of any type. System calls are provided to produce capabilities pointing to existing kernel objects, copy capabilities between reference objects and the special-purpose slots in other kernel objects, pass capabilities through IPC, and compare them against each other. A process only refers to a capability by the virtual address of the kernel object in which it is contained; it never has direct access to the capability itself.

Capabilities in our API provide the relativity property for cross-address-space references, such as references within a child process to objects implemented by its parent. Since only the kernel can access the actual contents of a capability, capabilities can be passed freely between arbitrary processes in our system, allowing communication to short-circuit the process hierarchy when appropriate.

> A parent process can locate all of the capabilities contained in a child process, discover to which objects they point, and transparently make substitutions of these capabilities, analogous to “pointer swizzling”.

Capabilities also provide border control. Since a parent process determines what capabilities it passes to its child, it can interpose on any of these capabilities, as well as on capabilities subsequently passed into or out of the child through communication channels on which the parent has interposed. This way, the parent can completely monitor and control all communication into or out of a process by intercepting IPC messages. However, the capability model also allows the parent to interpose selectively on only a subset of the capabilities provided to a child.
