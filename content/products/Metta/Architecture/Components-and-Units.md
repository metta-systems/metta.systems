+++
title "Components and Units"
+++

Clemens Szypersky defines a software component as a unit of composition with contractually specified interfaces and explicit context dependencies only. A software component can be deployed independently and is subject to composition by third parties.

In software, “component” often suggests a reusable functional part, while “module” usually suggests a self-contained unit or file with a defined responsibility.

(Composite OS "component", Nemesis "modules")

> A `component`, in this context, is a collection of code and data that defines some functionality that is accessed by other components through a well-defined interface.
> 
> Importantly, these components are encapsulated: the only way to harness their functionality is through the interface.

> In COMPOSITE, all significant system policies are implemented in separate components, including memory management, scheduling, networking, and synchronization. Each component executes in a separate protection domain at user level.

```
component
├── executable code/data
├── one or more threads
├── capability/resource table
├── virtual-memory mappings
├── invocation entry points
└── protection-domain membership
```

Capabilities are references held in a component’s resource table. They authorize operations such as:

- invoking another component’s entry point;
- accessing a thread;
- manipulating memory mappings;
- creating or modifying resource tables;
- delegating scheduling or other authority.

Composite’s own terminology can be confusing because “component” and “protection domain” are not always one-to-one:

- A component is a logical service or code unit.
- A protection domain is an isolation boundary/address-space configuration.
- Multiple components may share a protection domain for efficiency.
- Mutable Protection Domains can dynamically merge or separate component boundaries.

The Composite site describes components as isolated user-level units with well-defined interfaces, while the capability design says that an invocation is authorized by an unforgeable capability naming the target operation/resource. So the capability is the access edge between components, not the component itself. [Composite overview](https://www2.seas.gwu.edu/~gparmer/composite), [capability-based design notes](https://www2.seas.gwu.edu/~parmer/posts/2016-04-06-capability-based-design.html)

One subtlety: the component’s identity may be represented to kernel APIs by a capability-like handle or resource-table slot. That does not reduce the component to a capability; it means the kernel names the component through the same protected resource-table mechanism used for other objects.

Composite’s capability model is unusual in that it uses “higher-order resource tables”: a component that possesses authority over another resource table can add or delete capabilities in it. This is how component creation, delegation, and revocation policies are implemented. The policy itself largely lives in user-level components rather than being hard-coded into the kernel.

So, in short:

```
component = executable/protected entity
capability = authority to access or control an entity
resource table = namespace holding those authorities
protection domain = current isolation/address-space boundary
```

This is also why Composite can dynamically change protection boundaries without changing the logical component graph.
