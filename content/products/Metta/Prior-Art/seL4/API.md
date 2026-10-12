+++
title "Core Syscalls"
+++
## Core Syscalls

| Syscall            | Purpose                                                     |
| ------------------ | ----------------------------------------------------------- |
| **seL4_Send**      | Send message to capability, blocks until received           |
| **seL4_NBSend**    | Non-blocking send (drops message if can't deliver)          |
| **seL4_Recv**      | Receive message from endpoint, blocks until message arrives |
| **seL4_NBRecv**    | Non-blocking receive                                        |
| **seL4_Call**      | Combined send + receive (typical RPC pattern)               |
| **seL4_ReplyRecv** | Reply to caller + wait for next message (server loop)       |
| **seL4_Reply**     | Reply to caller without waiting                             |
| **seL4_Yield**     | Donate remaining timeslice to scheduler                     |
| **seL4_Wait**      | Like Recv but doesn't return sender badge (notifications)   |
| **seL4_NBWait**    | Non-blocking wait on notification                           |
| **seL4_Poll**      | Poll notification object                                    |
| **seL4_Signal**    | Signal a notification object                                |

## Debugging (optional, config-dependent)

| Syscall                   | Purpose                           |
| ------------------------- | --------------------------------- |
| **seL4_DebugPutChar**     | Output character to debug console |
| **seL4_DebugHalt**        | Halt the system                   |
| **seL4_DebugSnapshot**    | Dump system state                 |
| **seL4_DebugCapIdentify** | Identify capability type          |
| **seL4_DebugNameThread**  | Set thread name for debugging     |

```
┌──────────┐  seL4_Call   ┌──────────┐
│  Client  │─────────────►│ Endpoint │
│          │◄─────────────│          │
└──────────┘  (blocked)   └────┬─────┘
                               │
                               ▼
                         ┌──────────┐
                         │  Server  │ seL4_ReplyRecv
                         │  (loop)  │
                         └──────────┘
```

The kernel itself doesn't have "object methods" as syscalls—instead, you invoke capabilities via `seL4_Call`/`seL4_Send`, and the kernel interprets the message based on the capability type (TCB, CNode, Untyped, etc.). The actual "API" you see in code (like `seL4_TCB_WriteRegisters`) are generated stubs that construct messages for these underlying primitives.
