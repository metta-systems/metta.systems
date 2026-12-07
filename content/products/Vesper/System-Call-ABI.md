+++
title "System call ABI"
weight 40
+++

Vesper has exactly one system call. Every request a thread makes of the kernel is an operation on
a [kernel object](Kernel-Objects.md), named by a key in the thread's [key table](Capabilities.md).
Adding functionality means adding an object type or an operation, never a new system call.

The only code that runs without it is Kickstart, the boot stage that builds the first component
before any user code exists.

## Making a call

On AArch64 a thread enters the kernel with `SVC #0`:

| Register | On entry | On return |
|---|---|---|
| `x0` | Key of the object to invoke | Status: 0 for success, otherwise an error code |
| `x1` | Operation number, specific to the object type | First result word, or error detail |
| `x2`–`x7` | Up to six arguments | `x2`: second result word, or error detail |
| `x8` | Extra argument for the few operations that need one | — |

The kernel reads every argument register, so arguments an operation does not use must be zero.
Requested rights with undefined bits set are rejected rather than silently trimmed.

## Keys

A key is one 64-bit word. The low half selects a slot in the caller's key table; the high half is
the slot's *incarnation*, which changes whenever the slot is reused. The kernel rejects a key
whose incarnation is out of date, so a key kept after its capability was deleted can never reach
whatever is put in that slot next.

## Errors

A non-zero status names what went wrong, and the two detail words say where — for example which
slot was empty. Errors fall into a few groups:

| Group | Examples |
|---|---|
| Key lookup | invalid or empty slot, stale incarnation, inconsistent key |
| Authority | insufficient rights, key not accepted for lending |
| Object type | wrong or unsupported object type for the operation |
| Memory | insufficient untyped memory, already mapped, not mapped, missing intermediate table |
| Calls | no free stack in the target, nesting too deep, unexpected return |
| Waiting | timed out, counter overflow, member retired |

## Protected procedure calls

Calling another component uses the same entry, with an [invocation](Communication/PPC.md) key in
`x0`. The calling thread moves into the target, runs its entry point and comes back:

| Step | Registers |
|---|---|
| Call | `x0` invocation key, `x1` = 0 (Call), `x2`–`x7` six argument words |
| Call with a lent key | as Call with `x1` = 1, and the key to lend in `x8`; the target finds its own key for it in `x0` |
| Target returns | `Thread.Return` on its fixed return slot, with six result words in `x2`–`x7` |
| Caller resumes | `x0` status, `x1`–`x6` the six result words |

The kernel preserves the caller's callee-saved registers (`x19`–`x30`, the stack pointer and the
callee-saved floating-point registers) across the call; everything else should be treated as
clobbered. If the call is rejected — no free stack, nesting too deep, a key that cannot be lent —
the caller gets the error before it migrates and nothing has changed.

## From Rust

Programs do not normally issue `SVC` themselves. The `syscall` library provides the raw call for
each argument count and the call and return paths for protected procedure calls. The `object`
library wraps each object type in a typed handle, such as a notification key with `signal`,
`await_bits` and `poll` methods, and decodes the status into a Rust error type.
