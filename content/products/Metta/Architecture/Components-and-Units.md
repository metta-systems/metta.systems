+++
title "Components and Units"
+++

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



# Naming

| Term          | Language/tradition    | Sense                                            | Feel                                        |
| ------------- | --------------------- | ------------------------------------------------ | ------------------------------------------- |
| **Þáttur**    | Old Norse / Icelandic | Part, section, episode; literally a “share”      | **thow-tur**, literary and modular          |
| **Lið**       | Old Norse             | Part, member, *element*; also a troop or retinue | **leeth**, compact and sturdy               |
| **Eining**    | Icelandic             | Unit, unity                                      | **ay-ning**, clean and technical            |
| **Aṅga**      | Sanskrit / Buddhist   | Limb, constituent, *component*                   | **ang-ga**, elegant and direct              |
| **Nidāna**    | Buddhist Sanskrit     | Link, supporting factor, causal component        | **nee-dah-na**, smooth and conceptual       |
| **Skandha**   | Buddhist Sanskrit     | Aggregate, constituent “bundle” of experience    | **skun-dha**, distinctive but heavier       |
| **Kumi** 組    | Japanese              | Group, set, assembly, organized *unit*           | **koo-mee**, friendly and versatile         |
| **Bu** 部      | Japanese              | Section, division, department, *part*            | **boo**, minimal and technical              |
| **Tan’i** 単位  | Japanese              | Unit of measurement or organization              | **tahn-ee**, precise                        |
| **Kata** 型    | Japanese              | Form, pattern, *type*, template                  | **kah-tah**, excellent for reusable modules |
| **Ma** 間      | Japanese              | Interval, space, relational gap                  | **mah**, poetic and architectural           |
| **Kakera** 欠片 | Japanese              | Fragment, piece, **shard**                       | **kah-keh-rah**, softer and more evocative  |

My strongest picks for software or system modules would be:

- **Kumi** — a composed group or module
- **Kata** — a reusable form or pattern
- **Aṅga** — a constituent part of a larger whole
- **Þáttur** — a distinct section or feature
- **Eining** — a self-contained unit
- **Ma** — a space or connective boundary between components

For a naming system, you could use **Kumi** for modules, **Aṅga** for subcomponents, and **Ma** for interfaces or connections.

Definitely. If you like **shard**, these have a similar “discrete piece of a larger whole” feeling:

- **Khaṇḍa** — Sanskrit: piece, section, fragment; also related to Buddhist **khandha**, an aggregate or constituent. **Khan-da**
- **Kakera** 欠片 — Japanese: fragment, splinter, little piece. Soft and evocative.
- **Danpen** 断片 — Japanese: fragment, shard, discrete piece. More technical.
- **Brot** — Old Norse / Icelandic: fragment, broken piece. Short and stark.
- **Flís** — Old Norse / Icelandic: splinter, chip, sliver. Very shard-like.
- **Bútur** — Icelandic: piece, bit, small component.
- **Aṅga** — Sanskrit: limb or constituent part. Less broken, more anatomical.
- **Aṃśa** — Sanskrit: portion, share, fraction. Elegant and compact.
- **Darn** — Welsh: piece, bit, fragment. Pronounced roughly **darn**.
- **Meros** μέρος — Greek: part, portion, constituent.
- **Frustum** — Latin/English: a piece broken off; also a geometric truncated solid.
- **Cinder** — a small remnant of something burned; more atmospheric.
- **Splint** / **splinter** — narrow broken piece, with a sharper feel.
- **Facet** — a distinct face or component of a larger structure; polished rather than broken.

My favorites for names are **Khaṇḍa**, **Kakera**, **Flís**, **Aṃśa**, and **Brot**.

---

For fbufs - xbufs, orbis or rás (Norse: Course, running, channel).
