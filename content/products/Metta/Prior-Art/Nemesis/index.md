+++
title "The Event Channel Mechanism"
+++
Core Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   Single Address Space                  │
├─────────────────────────────────────────────────────────┤
│  Domain A        │  Domain B        │  Domain C         │
│  ┌────────────┐  │  ┌────────────┐  │  ┌────────────┐   │
│  │ Stretch    │  │  │ Stretch    │  │  │ Stretch    │   │
│  │ Drivers    │  │  │ Drivers    │  │  │ Drivers    │   │
│  ├────────────┤  │  ├────────────┤  │  ├────────────┤   │
│  │ MMEntry    │  │  │ MMEntry    │  │  │ MMEntry    │   │
│  ├────────────┤  │  ├────────────┤  │  ├────────────┤   │
│  │ Event      │  │  │ Event      │  │  │ Event      │   │
│  │ Endpoints  │  │  │ Endpoints  │  │  │ Endpoints  │   │
│  └────────────┘  │  └────────────┘  │  └────────────┘   │
├─────────────────────────────────────────────────────────┤
│            Tiny Kernel (NTSC - Nemesis Trusted Core)    │
│  • Scheduler      • Event dispatch    • Trap handlers   │
└─────────────────────────────────────────────────────────┘
```

### The Event Channel Mechanism

Events are Nemesis's **extremely lightweight IPC primitive**. The kernel's role is minimal:

```rust
// Conceptual Rust translation of the Event mechanism
struct EventEndpoint {
    value: AtomicU64,        // The "event count" - a monotonic 64-bit counter
    peer: Option<EndpointId>, // Connected endpoint (or None)
    state: EndpointState,
}

enum EndpointState {
    Free,       // Not allocated
    Local,      // Allocated but unconnected
    Connected,  // Paired with another endpoint
}
```

**Event "transmission"** is remarkably cheap:

1. Sender calls kernel with target endpoint
2. Kernel does sanity checks
3. Kernel **increments** the 64-bit event count value
4. That's it (~50ns on Alpha)

### How Notifications Work (e.g., for Page Faults)


```
    Domain causes page fault
            │
            ▼
    ┌───────────────────────┐
    │  Kernel traps fault   │
    │  - Saves context to   │
    │    Domain Control     │
    │    Block (DCB)        │
    │  - Sends EVENT to     │
    │    faulting domain    │
    └───────────────────────┘
            │
            ▼  (later, when domain is scheduled)
    ┌───────────────────────┐
    │  Domain ACTIVATED     │
    │  by scheduler         │
    └───────────────────────┘
            │
            ▼
    ┌───────────────────────┐
    │  Event Demuxer runs   │
    │  (in activation       │
    │   handler context)    │
    └───────────────────────┘
            │
            ▼
    ┌───────────────────────┐
    │  Notification Handler │
    │  for the MMEntry      │
    │  endpoint invoked     │
    └───────────────────────┘
            │
            ▼
    ┌───────────────────────┐
    │ Stretch Driver called │
    │ to resolve the fault  │
    │ (fast path attempt)   │
    └───────────────────────┘
            │
    ┌───────┴────────┐
    │                │
Success          Retry
    │                │
    ▼                ▼
  Resume        Block faulting thread,
  thread        unblock worker thread
                     │
                     ▼
              Worker does IDC if needed
              (e.g., request frames)
                     │
                     ▼
              Map the page, unblock
              original thread
```

### Key Interfaces (from the `.if` files)


```
// Events.if - creating and manipulating events
Events = INTERFACE {
    New() -> Event.Count;           // Allocate new event count
    Advance(ec: Event.Count, delta: CARDINAL);  // Increment by delta
    Await(ec: Event.Count, val: CARDINAL);      // Block until ec >= val
    Read(ec: Event.Count) -> CARDINAL;          // Non-blocking read
}

// Channel.if - endpoint management  
Channel = INTERFACE {
    Endpoint = TYPE { ... };        // Opaque endpoint handle
    State = { Free, Local, Connected };
}

// ChannelNotify.if - notification handlers
ChannelNotify = INTERFACE {
    // Called when event arrives on endpoint
    Notify(ep: Channel.Endpoint, type: NotifyType, val: CARDINAL);
}

// Activation.if - domain activation
Activation = INTERFACE {
    // Entry point called by kernel when domain is scheduled
    Go(reason: Reason, context: Context);
}
```

### The Two-Level Synchronization Model

Nemesis uses **Reed-Kanodia event counts and sequencers** for intra-domain synchronization (user-level thread scheduler), while **event channels** handle inter-domain notifications:

|Level|Mechanism|Where Implemented|Use Case|
|---|---|---|---|
|Intra-domain|Event Counts + Sequencers|User-level thread scheduler|Thread sync, mutexes|
|Inter-domain|Event Channels|Kernel|Fault notification, IDC|

### Domain Control Block (DCB)

The shared data structure between kernel and domain:

```rust
// Shared between kernel and domain (read-only for domain mostly)
struct DomainControlBlock {
    // Activation context - saved by kernel on deschedule
    activation_context: Context,
    
    // Event endpoints owned by this domain
    endpoints: [EventEndpoint; MAX_EPS],
    
    // Scheduling state
    sdom: SchedulingDomainRef,
    
    // Fault info (filled by kernel on fault)
    fault_address: VirtAddr,
    fault_reason: FaultType,
}
```

### Why This Design?

1. **No kernel blocking** - Kernel never waits for user-level handler
2. **Accurate accounting** - Fault handling uses the _faulting domain's_ CPU time
3. **Minimal crosstalk** - No shared pager stealing time from other domains
4. **Low overhead** - Event send is just an atomic increment + sanity check

This is in contrast to Mach-style external pagers where a separate pager process handles faults for multiple clients, leading to QoS crosstalk.
