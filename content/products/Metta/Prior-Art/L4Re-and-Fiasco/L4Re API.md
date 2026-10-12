+++
title "Fiasco.OC Kernel Syscalls (IPC-based)"
+++
## Fiasco.OC Kernel Syscalls (IPC-based)

Like seL4, Fiasco uses capability-based IPC as the fundamental primitive:

|Syscall|Purpose|
|---|---|
|**l4_ipc_call**|Send + receive (synchronous RPC)|
|**l4_ipc_send**|Send message only|
|**l4_ipc_receive**|Receive/wait for message|
|**l4_ipc_reply_and_wait**|Server loop: reply + wait for next|
|**l4_ipc_send_and_wait**|Send then wait on different object|
|**l4_thread_yield**|Yield timeslice|
|**l4_thread_switch**|Switch to specific thread|

## Kernel Object Invocations (via IPC)

These are invoked by sending messages to kernel object capabilities:

### Thread Control

- `l4_thread_ex_regs` — read/write thread registers
- `l4_thread_control` — bind thread to task, set pager/exception handler

### Task/Address Space

- `l4_task_map` — map memory/caps between address spaces
- `l4_task_unmap` — revoke mappings
- `l4_task_cap_valid` — check capability validity
- `l4_task_delete_cap` — delete capability

### IPC Gate / IRQ

- `l4_irq_attach` — attach IRQ to thread
- `l4_irq_detach` — detach IRQ
- `l4_irq_trigger` — software trigger
- `l4_icu_*` — interrupt controller operations

### Factory (object creation)

- `l4_factory_create` — create kernel objects (threads, tasks, IRQs, etc.)

### Scheduler

- `l4_scheduler_run_thread` — set scheduling parameters
- `l4_scheduler_info` — query scheduler state

# L4Re Userspace Framework APIs

```
┌────────────────────────────────────────────────────┐
│              Application                           │
├────────────────────────────────────────────────────┤
│  L4Re Libraries (libL4Re, libL4sys)                │
│  ┌──────────┬──────────────┬──────────┬──────────┐ │
│  │ Rm       │ Mem_alloc    │ Parent   │ Log      │ │
│  │ (regions)│ (dataspaces) │          │ (printf) │ │
│  └──────────┴──────────────┴──────────┴──────────┘ │
├────────────────────────────────────────────────────┤
│  Fiasco.OC Microkernel (IPC primitives)            │
└────────────────────────────────────────────────────┘
```

### Core L4Re Services (IPC protocols)

| Service       | Interface         | Purpose                                                    |
| ------------- | ----------------- | ---------------------------------------------------------- |
| **Rm**        | `L4Re::Rm`        | Region manager — attach/detach dataspaces to address space |
| **Mem_alloc** | `L4Re::Mem_alloc` | Allocate dataspaces (anonymous memory)                     |
| **Dataspace** | `L4Re::Dataspace` | Memory objects — map, clear, info, copy                    |
| **Parent**    | `L4Re::Parent`    | Signal exit to parent                                      |
| **Log**       | `L4Re::Log`       | Debug logging                                              |
| **Namespace** | `L4Re::Namespace` | Name service — register/query capabilities                 |
| **Factory**   | `L4::Factory`     | Create L4Re objects                                        |
| **Vcon**      | `L4::Vcon`        | Virtual console I/O                                        |
| **Vbus**      | `L4vbus::Vbus`    | Virtual device bus (hardware access)                       |
| **Goos/View** | `L4Re::Video`     | Framebuffer graphics                                       |
| **Scheduler** | `L4::Scheduler`   | CPU reservation                                            |
