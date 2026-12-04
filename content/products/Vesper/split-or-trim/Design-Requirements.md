+++
draft #true
title "Merge me"
+++

- [ ] Easy workload confinement with controllable isolation
- [ ] Easy workload sharing when necessary
- [x] Narrow(est possible) kernel API
- [ ] Atomic kernel ops - do we need this? Should simplify persistence story. But somewhat in opposite of the narrowest API.
- [ ] Cheap IPC (as close to seL4 as possible)
- [ ] Mechanisms, not policies, inside the kernel.
- [ ] Mixed-Criticality, or Real-Time, ability.
- [ ] ‼️ (Migrating threads) - work performed by servers on behalf of a client shall be attributed to the client.

## Easy workload confinement with controllable isolation

gives
- Capabilities, 
- Domains, 
- Key Nodes and Data Pages separation
- revocation mechanisms

## Easy workload sharing when necessary

gives
- Single-Address-Space, 
- mapping shared pages

## Narrow(est possible) kernel API

gives
- everything is invoked via capabilities
- single syscall - cap invocation

## Atomic kernel ops

gives
- restartable kernel calls
    - how would that work if everything is just a cap invocation - a call return would modify the cap invocation to continue work instead of starting over?

## Cheap IPC

## Mechanisms, not policies, inside the kernel

## Mixed-Criticality, or Real-Time, ability

gives
- bounded time spent in uninterruptible kernel sections
- time meters and/or fine-grained RT allowances
