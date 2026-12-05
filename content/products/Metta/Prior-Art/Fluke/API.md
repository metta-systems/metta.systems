+++
title "Fluke API"
+++
**Authors:** Bryan Ford, Mike Hibler, Jay Lepreau, Roland McGrath, Patrick Tullmann  
**Institution:** University of Utah, Flux Research Group  
**Era:** 1996-1999  
**Status:** Research OS (led to Flask/SELinux security architecture)

---

## Overview

Fluke is a microkernel designed with a **purely atomic API** — every kernel operation is fully interruptible and restartable, appearing atomic to user code. This enables:

- Transparent checkpointing
- Process migration
- User-level debugging
- Correct & prompt state exportability

**The key insight: user-mode register state acts as the "continuation," eliminating the need for kernel-internal continuation structures.**

---

## Core Design Principles

```mermaid
graph TD
  API["Atomic API properties"]
  API --> P["<b>Promptness</b><br>Thread state accessible without indefinite delay"]
  API --> C["<b>Correctness</b><br>Extracted state can recreate identical thread"]
  API --> I["<b>Interruptible</b><br>All syscalls can be cleanly interrupted"]
  API --> R["<b>Restartable</b><br>Interrupted syscalls automatically restart"]
```

---

## Kernel Object Types ("Flobs")

Fluke exports **9 primitive object types**:

|Object|Description|
|---|---|
|**Space**|Address space - associates memory and threads|
|**Thread**|Flow of control, associated with a Space|
|**Region**|Exportable memory range (like Mach memory object), associated with a Space|
|**Mapping**|Imported memory region; associated with a Space (destination) and Region (source).|
|**Port**|Server-side IPC endpoint|
|**PortSet**|Collection of Ports on which a server thread waits|
|**Mutex**|Kernel-supported mutex, safe for sharing betwen processes|
|**Cond**|A kernel-supported condition variable|
|**Reference**|Cross-process handle to other objects (Port, Thread, Space, Region, Mapping). Most often used as a handle on a Port that is used for initiating client-side IPC.|

![region mapping](../../image/region-mapping-fluke.png)


### Common Operations (all object types)

```c
fluke_<type>_create()      // Create new object
fluke_<type>_destroy()     // Destroy object
fluke_<type>_get_state()   // Export complete object state
fluke_<type>_set_state()   // Import/restore object state
// Plus "rename" and "point-a-reference-at" operations
```

---

## System Call Categories

|Category|Examples|Count|% of API|
|---|---|---|---|
|**Trivial**|`thread_self`|8|7%|
|**Short**|`mutex_trylock`|68|64%|
|**Long**|`mutex_lock`|8|7%|
|**Multi-stage**|`cond_wait`, IPC|23|22%|
|**Total**||**107**|100%|

| Type | Example | Count | Percent |
| ---- | ------- | ----- | ------- |
| Trivial| thread_self |> 8 |> 7% |
| Short | mutex_trylock |> 68 |> 64% |
| Long | mutex_lock |> 8 |> 7% |
| Multi-stage | cond_wait, IPC |> 23 |> 22% |
| Total | |> 107 |> 100% |
| Intermediate | | |> 5 |> |

(107 distinct kernel API calls in Fluke)



- **Trivial**: Always complete without blocking
- **Short**: Usually complete immediately, may roll back on page fault
- **Long**: May sleep indefinitely (but interruptible)
- **Multi-stage**: Can be interrupted at intermediate points, parameters updated in-place

---

## IPC System

Fluke IPC supports three message flavors:

### Message Types

|Type|Description|Server Response|
|---|---|---|
|**One-way**|Fire-and-forget|None required|
|**Idempotent**|Request expecting simple reply|`fluke_ipc_reply()`|
|**Reliable**|Full connection with streaming|Bidirectional data transfer|

### IPC Functions

```c
// Client-side
fluke_ipc_send()                    // One-way send
fluke_ipc_call()                    // Send request, wait for reply
fluke_ipc_client_connect_send()     // Establish reliable connection + send
fluke_ipc_client_send()             // Send on existing connection
fluke_ipc_client_receive()          // Receive on existing connection

// Server-side  
fluke_ipc_setup_wait_receive()      // Configure port set for waiting
fluke_ipc_wait_receive()            // Wait for incoming IPC
fluke_ipc_reply()                   // Reply to idempotent request
fluke_ipc_server_send()             // Send on reliable connection
fluke_ipc_server_receive()          // Receive more data
fluke_ipc_server_disconnect()       // Close connection

// Bidirectional (reliable connections)
fluke_ipc_side_send()               // Send data
fluke_ipc_side_receive()            // Receive data
fluke_ipc_side_over_receive()       // Reverse connection direction
fluke_ipc_side_send_over_receive()  // Send then reverse to receive
```

### IPC Parameters Structure

```c
typedef struct fluke_ipc_params {
    // Send parameters
    void     *send_data;        // Data buffer to send
    size_t    send_size;        // Bytes to send
    void    **send_refs;        // References to transfer
    size_t    send_ref_count;   // Number of references
    
    // Receive parameters  
    void     *recv_data;        // Buffer for incoming data
    size_t    recv_size;        // Buffer size
    void    **recv_refs;        // Reference slots
    size_t    recv_ref_count;   // Number of reference slots
} fluke_ipc_params_t;
```

### IPC Return Codes

```c
FLUKE_SUCCESS                 // Operation completed
FLUKE_IPC_RECV_MORE_DATA      // Need more buffer space for data
FLUKE_IPC_RECV_MORE_REFS      // Need more reference slots
FLUKE_IPC_RECV_DISCONNECTED   // Sender disconnected
FLUKE_IPC_WAIT_ONEWAY         // Received one-way message
FLUKE_IPC_WAIT_IDEMPOTENT     // Received idempotent request
```

---

## Synchronization Primitives

### Mutex Operations

```c
fluke_mutex_create()
fluke_mutex_destroy()
fluke_mutex_lock()           // Blocking acquire (interruptible)
fluke_mutex_trylock()        // Non-blocking attempt
fluke_mutex_unlock()
```

### Condition Variable Operations

```c
fluke_cond_create()
fluke_cond_destroy()
fluke_cond_wait()            // Atomically release mutex + wait + reacquire
fluke_cond_signal()          // Wake one waiter
fluke_cond_broadcast()       // Wake all waiters
```

**Key implementation detail:** `cond_wait` is internally split into two stages. Before sleeping, the kernel adjusts the user PC to point at `mutex_lock`, so if interrupted, the thread automatically retries just the mutex acquisition.

---

## Memory Management

### Region Operations (exportable memory)

```c
fluke_region_create()
fluke_region_destroy()
fluke_region_search()        // Search for data pattern (multi-stage)
fluke_region_get_state()
fluke_region_set_state()
```

### Mapping Operations (imported memory)

```c
fluke_mapping_create()
fluke_mapping_destroy()
fluke_mapping_get_state()
fluke_mapping_set_state()
```

Mapping state includes:

- Offset within source Region
- Virtual address in destination Space
- Size of mapped range
- Access protections (read/write/execute)
- References to source Region and destination Space

---

## Thread Control

```c
fluke_thread_create()
fluke_thread_destroy()
fluke_thread_self()          // Get current thread ID (trivial, never blocks)
fluke_thread_get_state()     // Export complete thread state
fluke_thread_set_state()     // Modify thread state
fluke_thread_interrupt()     // Force thread to roll back current syscall
fluke_thread_schedule()      // Yield/scheduling hints
```

### Thread State

Thread state is **fully exportable** and includes:

- All CPU registers (including PC, SP)
- Pseudo-registers for IPC state (on register-poor architectures like x86)
- Current syscall parameters (in registers)

---

## Reference Operations

References are cross-process handles that enable capability-style access control:

```c
fluke_ref_create()
fluke_ref_destroy()
fluke_port_reference()       // Point reference at a port
fluke_thread_reference()     // Point reference at a thread
// etc.
```

---

## Atomic API Mechanics

### How Interruption Works

```
┌─────────────────────────────────────────────────────────────────┐
│ Example: IPC send of 8192 bytes starting at 0x08001800          │
│                                                                 │
│ 1. Syscall begins: PC → ipc_send, size=8192, ptr=0x08001800    │
│                                                                 │
│ 2. Transfer 6144 bytes, then PAGE FAULT                         │
│                                                                 │
│ 3. Kernel updates registers:                                    │
│    - size = 2048 (remaining)                                    │
│    - ptr  = 0x08003000 (new start)                              │
│    - PC still points to ipc_send                                │
│                                                                 │
│ 4. Handle page fault (may involve user-mode pager)              │
│                                                                 │
│ 5. Thread resumes → automatically restarts with updated params  │
└─────────────────────────────────────────────────────────────────┘
```

### Multi-Stage System Call Example

```
┌─────────────────────────────────────────────────────────────────┐
│ cond_wait(cond, mutex) implementation:                          │
│                                                                 │
│ 1. Enter cond_wait syscall                                      │
│ 2. Release mutex atomically                                     │
│ 3. BEFORE sleeping: kernel sets PC → mutex_lock entry point     │
│ 4. Sleep on condition variable                                  │
│                                                                 │
│ If interrupted while sleeping:                                  │
│   - Thread state shows "about to call mutex_lock"               │
│   - State is fully exportable                                   │
│   - Resume → only retries mutex_lock, not full cond_wait        │
└─────────────────────────────────────────────────────────────────┘
```

---

## Error Handling

Errors are categorized as:

### Normal Returns (to user code)

- `FLUKE_SUCCESS`
- `FLUKE_IPC_*` status codes

### Insanity Errors (programming errors → exceptions)

```c
FLUKE_INSANITY_NO_OBJECT        // Reference points to nothing
FLUKE_INSANITY_NOT_REF          // Object is not a reference
FLUKE_INSANITY_INVALID_OBJECT   // Object state is invalid
FLUKE_INSANITY_BUFFER_UNALIGNED // Buffer alignment violation
```

---

## Nested Process Model

Fluke implements a **hierarchical resource management** model:

```
┌─────────────────────────────────────────────────────────────────┐
│                      Checkpointer                               │
│                          │                                      │
│              ┌───────────┴───────────┐                          │
│              │    POSIX Manager      │                          │
│              │                       │                          │
│         ┌────┴────┐            ┌────┴────┐                      │
│         │ Child 1 │            │ Child 2 │                      │
│         └─────────┘            └─────────┘                      │
│                                                                 │
│  • Parent intercepts all child resource requests                │
│  • Checkpointing parent captures entire subtree                 │
│  • Parent controls child's view of system                       │
└─────────────────────────────────────────────────────────────────┘
```

---

## Performance Characteristics

### Restart Overhead (200MHz Pentium Pro)

|Fault Type|Cost to Handle|Rollback Cost|
|---|---|---|
|Client soft page fault|18.9 µs|~0|
|Client hard page fault|118.0 µs|2.2 µs|
|Server soft page fault|29.3 µs|2.5 µs|
|Server hard page fault|135.0 µs|6.8 µs|

**Conclusion:** Rollback overhead is negligible compared to fault handling.

### Memory Per Thread

|Configuration|Size|
|---|---|
|Interrupt model|300 bytes|
|Process model (optimized)|1024 bytes|
|Process model (with drivers)|4096 bytes|

---

## Relationship to Other Systems

```
Influences:                          Descendants:
                                    
  KeyKOS ──────┐                    ┌──── Flask (security)
               │                    │
  Mach ────────┼───► FLUKE ─────────┼──── SELinux
               │                    │
  ITS ─────────┘                    └──── Alta (Java VM)
  (MIT, 1960s)
```

**Key innovations:**

1. First kernel with purely atomic API since ITS (1960s)
2. Foundation for Flask security architecture
3. Demonstrated interrupt/process model equivalence
4. Enabled user-level checkpointing without kernel modification

---

## References

1. Ford et al., "Interface and Execution Models in the Fluke Kernel", OSDI 1999
2. Ford et al., "Microkernels Meet Recursive Virtual Machines", OSDI 1996
3. Tullmann et al., "User-level Checkpointing Through Exportable Kernel State", IWOOOS 1996
4. Fluke API Documentation: https://www-old.cs.utah.edu/flux/fluke/html/
