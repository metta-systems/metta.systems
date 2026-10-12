+++
title "Core Syscall Interface"
+++
Unlike traditional syscall tables, Composite uses a **single generic syscall** that performs operations on _capabilities_ to kernel resources.

## Core Syscall Interface

```c
call_cap_op(cap_no, op_code, arg1, arg2, arg3, arg4)
```

All kernel operations go through this single entry point, where:
- `cap_no` — capability ID referencing a resource table
- `op_code` — operation to perform (`CAPTBL_OP_*`)
- `args` — operation-specific arguments

## Kernel Resource Types

| Type | Description |
|------|-------------|
| **CAP_CAPTBL** | Capability table (higher-order resource table) |
| **CAP_PGTBL** | Page table (memory resource table) |
| **CAP_COMP** | Component (captbl + pgtbl + entry point) |
| **CAP_THD** | Thread |
| **CAP_SINV** | Synchronous invocation endpoint |
| **CAP_SRET** | Synchronous return |
| **CAP_ASND** | Asynchronous send endpoint |
| **CAP_ARCV** | Asynchronous receive endpoint |
| **CAP_TCAP** | Temporal capability (for real-time scheduling) |

## Capability Table Operations (`CAPTBL_OP_*`)

### Resource Activation (Creation)
| Operation | Purpose |
|-----------|---------|
| `CAPTBL_OP_CAPTBLACTIVATE` | Create new capability table |
| `CAPTBL_OP_PGTBLACTIVATE` | Create new page table |
| `CAPTBL_OP_COMPACTIVATE` | Create new component |
| `CAPTBL_OP_THDACTIVATE` | Create new thread |
| `CAPTBL_OP_SINVACTIVATE` | Create sync invocation endpoint |
| `CAPTBL_OP_ASNDACTIVATE` | Create async send endpoint |
| `CAPTBL_OP_ARCVACTIVATE` | Create async receive endpoint |
| `CAPTBL_OP_TCAP_ACTIVATE` | Create temporal capability |

### Resource Table Manipulation
| Operation | Purpose |
|-----------|---------|
| `CAPTBL_OP_CPY` | Copy capability between tables |
| `CAPTBL_OP_DEL` | Delete/deactivate capability |
| `CAPTBL_OP_CONS` | Construct (link pgtbl levels) |
| `CAPTBL_OP_DECONS` | Deconstruct resource table |

### Memory Operations
| Operation | Purpose |
|-----------|---------|
| `CAPTBL_OP_MEMMOVE` | Map/move memory between page tables |
| `CAPTBL_OP_MEMRETYPE` | Retype memory (user ↔ kernel) |

## Runtime Operations (on capabilities)

These use the capability directly (not via `CAPTBL_OP_*`):

| Operation | API | Purpose |
|-----------|-----|---------|
| **Thread switch** | `cos_thd_switch(thdcap)` | Context switch to thread |
| **Sync invoke** | `cos_sinv(sinvcap, ...)` | Call into another component |
| **Sync return** | `cos_sret(...)` | Return from invocation |
| **Async send** | `cos_asnd(asndcap)` | Signal async endpoint |
| **Async receive** | `cos_arcv(arcvcap)` | Wait on async endpoint |

## Capability-Table Based Resource Access

```
┌─────────────────────────────────────────────────────────┐
│                    Component A                          │
│   ┌─────────────────────────────────────────────────┐   │
│   │ Capability Table (captbl_A)                     │   │
│   │  [0] → Component A (self)                       │   │
│   │  [1] → Page Table A                             │   │
│   │  [2] → Thread T1                                │   │
│   │  [3] → SINV to Component B                      │   │
│   │  [4] → Higher-order captbl_B (if trusted)       │   │
│   └─────────────────────────────────────────────────┘   │
│                                                         │
│   call_cap_op(4, CAPTBL_OP_THDACTIVATE, ...)            │
│       │                                                 │
│       └──► Creates thread in captbl_B                   │
└─────────────────────────────────────────────────────────┘
```

## Key Design Differences from seL4/L4

| Aspect            | Composite                    | seL4                         |
| ----------------- | ---------------------------- | ---------------------------- |
| Syscall model     | Single generic `call_cap_op` | Multiple typed syscalls      |
| Delegation        | No kernel delegation tree    | Recursive revocation via MDB |
| Cap ID allocation | User-level managed           | Kernel managed               |
| Page tables       | First-class resource tables  | Cache of cap info            |
| Scheduling        | User-level only              | Kernel scheduler             |
| IPC               | Thread migration (SINV/SRET) | Endpoint-based IPC           |

## User-Level Wrapper API (`cos_kernel_api`)

The raw syscall is wrapped by higher-level functions:

```c
// Resource allocation
captblcap_t cos_captbl_alloc(struct cos_compinfo *ci);
pgtblcap_t  cos_pgtbl_alloc(struct cos_compinfo *ci);
compcap_t   cos_comp_alloc(struct cos_compinfo *ci, captblcap_t ct, pgtblcap_t pt, vaddr_t entry);
thdcap_t    cos_thd_alloc(struct cos_compinfo *ci, compcap_t comp, ...);

// Runtime operations  
int cos_thd_switch(thdcap_t t);
int cos_asnd(asndcap_t snd);
int cos_arcv(arcvcap_t rcv, ...);
```

The philosophy is extreme minimalism: `the kernel only provides primitive resource management, while all policy (scheduling, delegation trees, memory management) lives in user-level components.`
