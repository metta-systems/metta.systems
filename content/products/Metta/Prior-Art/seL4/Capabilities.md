+++
title "seL4 Capabilities"
+++
[COMP9424 2020 Gernot's video](https://www.youtube.com/watch?v=8AKmtLTAJpI)

[Gernot's overview video](https://www.youtube.com/watch?v=IvqM2pmApSY)

- Badging cannot be applied again (one-time operation)

![seL4 capability structure](../../image/seL4-capability-structure.png)

# Frame

In seL4, when you **map** a frame capability (e.g., via `seL4_ARM_Page_Map` or `seL4_X86_Page_Map`), the kernel records the mapping information (VSpace, vaddr) _inside the capability itself_ (in the CNode slot). A frame cap that's already mapped to one VSpace/address can't be mapped to a different VSpace or address without first unmapping it.

So if you want the **same physical frame** mapped into two different address spaces (or at two different addresses), you need to **copy** (duplicate) the frame capability first using `seL4_CNode_Copy`, then map each copy independently. Each copy tracks its own mapping state.

# C structures

object/structures.h

```c
// Capability Table Entry (CTE)
struct cte_t { /// <--- 32 bytes
    cap_t cap;
    mdb_node_t cteMDBNode;
};

#define nullMDBNode mdb_node_new(0, false, false, 0)
```

arch/object/structures_gen.h

```c
// Capability
struct cap_t {
    uint64_t words[2];
};

// Mapping DataBase node (MDB)
struct mdb_node_t {
    uint64_t words[2];
};
```

> (read "capability derivation tree" for "MDB" and "mapping database" -- the name has changed since this was written)

[from seL4 question](https://github.com/seL4/seL4/issues/1103#issuecomment-1774471166)

[Haskell kernel has more details on semantics of CNodes etc](https://github.com/seL4/l4v/blob/master/spec/haskell/src/SEL4/Object/CNode.lhs)

> Note that there are important differences between a derivation tree that relates to the *retyping* operation in seL4 and Barrelfish, and the mapping tree in Lietke’s L4 (e.g. L4 Pistacio) and Fiasco. The concrete difference between the two approach is if delegation is performed by referencing a capability, or a virtual address (which is viewed as a capability). As these designs must consider two address spaces (capabilities and virtual addresses), they differ with respect to how memory is represented in each, and how it moves between each. I’ll generalize both here and focus only on the tree-based structure of how the capabilities are delegated between components.

From [[Capability-based OS Design]]

# Capability structure

(this is from generated structures for 32-bit ARM)

```c
enum cap_tag_t {
    // arch-independent
    cap_null_cap = 0, // ✅
    cap_untyped_cap = 2, // ✅
    cap_endpoint_cap = 4, // ✅
    cap_notification_cap = 6, // ✅
    cap_reply_cap = 8, // ✅
    cap_cnode_cap = 10, // ✅
    cap_thread_cap = 12, // ✅
    // arch-dependent
    cap_small_frame_cap = 1,
    cap_frame_cap = 3,
    cap_asid_pool_cap = 5,
    cap_page_table_cap = 7,
    cap_page_directory_cap = 9,
    cap_asid_control_cap = 11,
    // extended caps
    cap_irq_control_cap = 14, // 0x0e
    cap_irq_handler_cap = 30, // 0x1e
    cap_zombie_cap = 46, // 0x2e
    cap_domain_cap = 62 // 0x3e
};

uint32_t cap_get_capType(cap_t cap) {
    if ((cap.words[0] & 0xe) != 0xe)
        return (cap.words[0] >> 0) & 0xf;
    return (cap.words[0] >> 0) & 0xff;
}
```

## Null cap

| 0..3         | 4..63 |
| ------------ | ----- |
| cap_null_cap | zeros |

## Untyped cap

| 0..3            | 4..31 | 32..36     | 37        | 38..63     |
| --------------- | ----- | ---------- | --------- | ---------- |
| cap_untyped_cap | ptr   | block_size | is_device | free_index |

## EP cap

| 0..3             | 4..31    | 32       | 33          | 34        | 35  | 36..63 |
| ---------------- | -------- | -------- | ----------- | --------- | --- | ------ |
| cap_endpoint_cap | ep_badge | can_send | can_receive | can_grant | 0   | ep_ptr |
> ep_ptr has low 4 bits all 0, so they are excluded from storage

## Notification cap

| 0..3                 | 4..31   | 32       | 33          | 34..35 | 36..63    |
| -------------------- | ------- | -------- | ----------- | ------ | --------- |
| cap_notification_cap | ntf_ptr | can_send | can_receive | 0      | ntf_badge |

## Reply cap

| 0..3          | 4            | 5..31   | 32..63 |
| ------------- | ------------ | ------- | ------ |
| cap_reply_cap | reply_master | TCB_ptr | 0      |

## CNode cap

| 0..3          | 4   | 5..31 | 32..49 | 50..54 | 55..59     | 60..63 |
| ------------- | --- | ----- | ------ | ------ | ---------- | ------ |
| cap_cnode_cap | 0   | ptr   | guard  | radix  | guard_size | 0      |

## Thread cap

| 0..3           | 4..31   | 32..63 |
| -------------- | ------- | ------ |
| cap_thread_cap | TCB_ptr | 0      |

...

Arch-specific caps not listed here.

# MDB node structure

| 0..2 | 3..31 | 32           | 33        | 34  | 35..63 |
| ---- | ----- | ------------ | --------- | --- | ------ |
| 0    | prev  | first_badged | revocable | 0   | next   |

Essentially, a doubly linked list with couple additional bits...

MdbNodes form a tree of derivations. 

Manual has a lot of info too (Chapter 3):
![[seL4-manual-13.0.0-20240701.pdf#page=23&offset=71,769,0|seL4-manual-13.0.0-20240701, Capability Spaces]]
