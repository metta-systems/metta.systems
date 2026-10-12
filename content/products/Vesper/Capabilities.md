+++
title "Capabilities"
aliases "/products/Vesper/capabilities/"
+++

## Capability System

All kernel objects are accessed via unforgeable capability tokens. The design maps directly to Rust's ownership model: capabilities are resources you own, derive, delegate, and revoke.

# TODO: replace the below, since most capabilities have changed!

### Capability Types

|Type|Description|Invocation Operations|
|---|---|---|
|`DomainCap`|Protection domain handle|`activate`, `grant`, `suspend`, `resume`|
|`BufferCap`|Shared memory region|`map`, `unmap`, `grant`, `revoke`|
|`NotifyCap`|Notification endpoint (bitmap)|`signal`, `wait`, `poll`|
|`EventCountCap`|Event count (monotonic counter)|`advance`, `await`, `read`|
|`TimeCap`|CPU time slice|`donate`, `split`, `merge`, `query`|
|`EndpointCap`|IPC channel endpoint|`call`, `reply`, `forward`|
|`UntypedCap`|Raw memory (seL4-style)|`retype` (creates ALL object types)|

### Object Creation via Untyped.Retype

Following seL4's pattern, ALL kernel objects are created through `UntypedRetype`. There is no separate `DomainCreate` syscall — domains are just another object type:

```rust
// Object types that can be created via UntypedRetype
#[repr(u8)]
pub enum ObjectType {
    Untyped      = 0,   // Split untyped into smaller untyped
    Notification = 1,   // ~16 bytes
    EventCount   = 2,   // ~24 bytes
    Endpoint     = 3,   // ~64 bytes
    Buffer       = 4,   // Variable size
    Domain       = 5,   // ~4KB (includes kernel structures)
    TimeCap      = 6,   // ~32 bytes
    CNode        = 7,   // Capability storage node
}

// Usage - creating different object types:

// Create a notification (~16 bytes, 4 size_bits)
untyped_retype(mem, ObjectType::Notification, 4, slot_a)?;
let notify = NotifyCap::from_slot(slot_a);

// Create a domain (~4KB, 12 size_bits)
untyped_retype(mem, ObjectType::Domain, 12, slot_b)?;
let domain = DomainCap::from_slot(slot_b);

// Create a 64KB buffer (16 size_bits)
untyped_retype(mem, ObjectType::Buffer, 16, slot_c)?;
let buf = BufferCap::<ReadWrite>::from_slot(slot_c, 1 << 16);
```

```
                        UNTYPED MEMORY POOL
┌─────────────────────────────────────────────────────────────────┐
│  UntypedCap (1MB)                                               │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │█████████████████████████████████████████████████████████████││
│  └─────────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────────┘
                                │
                                │ UntypedRetype × N
                                ▼
┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐
│Notify 16B│ │EvtCnt 24B│ │Domain 4KB│ │Buffer 64K│ │Untyped   │
│  ┌────┐  │ │  ┌────┐  │ │  ┌────┐  │ │  ┌────┐  │ │  256KB   │
│  │████│  │ │  │████│  │ │  │████│  │ │  │████│  │ │  (split) │
│  └────┘  │ │  └────┘  │ │  └────┘  │ │  └────┘  │ │          │
└──────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────┘

Each retype:
1. Carves memory from untyped
2. Initializes kernel object structures  
3. Places capability in dest_slot
4. Untyped shrinks (or splits into children)
```

### Capability Derivation

```rust
// Capability derivation - like Rust's borrow but for kernel objects
// Parent can always revoke children (forms a tree)

let parent_buf: BufferCap<ReadWrite> = /* ... */;

// Derive read-only view (like &T from &mut T)
let child_ro: BufferCap<ReadOnly> = parent_buf.derive(Rights::READ)?;

// Grant to another domain - they get a copy, we keep ours
other_domain.grant(child_ro.clone())?;

// Revoke all derived caps (kernel walks derivation tree)
parent_buf.revoke_children()?;  // O(n) but rare
```

### CSpace Layout (Per-Domain)

```
0x00        NULL (invalid)
0x01        Self Domain
0x02        Parent Domain
0x03        Current TimeCap (set by kernel on activation)
0x04-0x0F   Reserved
0x10-0x1F   Notification Slots (bitmap-style)
0x20-0x2F   EventCount Slots (monotonic counters)
0x30-0x4F   Endpoint Slots  
0x50-0x6F   Time Capability Slots
0x70-0xFF   Buffer Slots
0x100+      Dynamic (user-managed)
```

---

## Domain Control Block (DCB) — Nemesis-Style Shared State

~~Instead of syscalls for querying domain state, the kernel maps a read-only page of Domain Control Blocks into userspace. Schedulers can read domain state with simple memory loads — **zero syscall overhead**.~~

### The Shared Page Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    KERNEL ADDRESS SPACE                         │
│                                                                 │
│   ┌─────────────────────────────────────────────────────────┐   │
│   │              DCB Array (all domains)                    │   │
│   │  ┌───────┐ ┌───────┐ ┌───────┐ ┌───────┐                │   │
│   │  │ DCB 0 │ │ DCB 1 │ │ DCB 2 │ │ DCB 3 │ ...            │   │
│   │  └───────┘ └───────┘ └───────┘ └───────┘                │   │
│   │      │         │         │         │                    │   │
│   └──────┼─────────┼─────────┼─────────┼────────────────────┘   │
│          │         │         │         │                        │
└──────────┼─────────┼─────────┼─────────┼────────────────────────┘
           │         │         │         │
           │ MAP RO  │ MAP RO  │ MAP RO  │ MAP RO
           ▼         ▼         ▼         ▼
┌─────────────────────────────────────────────────────────────────┐
│                   USER ADDRESS SPACE                            │
│                                                                 │
│   DCB_RO_BASE (e.g., 0xFFFF_0000_0000_0000)                     │
│   ┌───────┐ ┌───────┐ ┌───────┐ ┌───────┐                       │
│   │ DCB 0 │ │ DCB 1 │ │ DCB 2 │ │ DCB 3 │ ...                   │
│   │  RO   │ │  RO   │ │  RO   │ │  RO   │                       │
│   └───────┘ └───────┘ └───────┘ └───────┘                       │
│                                                                 │
│   Domain can READ any DCB, but only kernel can WRITE            │
└─────────────────────────────────────────────────────────────────┘
```

### DCB Structure

```rust
/// Domain Control Block - shared between kernel and userspace
/// 
/// Kernel: read-write access (updates on context switch, events, faults)
/// User:   read-only access (zero-syscall state queries)
/// 
/// Based on Nemesis DCB design for QoS-aware scheduling
#[repr(C, align(128))]  // Cache-line aligned, 128 bytes
pub struct DomainControlBlock {
    // ─── Identity ───
    pub id: DomainId,
    pub name: [u8; 24],
    
    // ─── Execution State ───
    // Use Acquire load on `state` first, then Relaxed for other fields
    pub state: AtomicU32,           // DomainState enum
    pub block_reason: AtomicU32,    // BlockReason (if blocked)
    pub blocked_on_cap: AtomicU32,  // Cap slot we're blocked on
    
    // ─── Time Accounting (QoS critical!) ───
    pub time_used_ns: AtomicU64,      // Cumulative CPU time consumed
    pub time_remaining_ns: AtomicU64, // Remaining in current activation
    pub activation_count: AtomicU64,  // Number of times activated
    
    // ─── Scheduling Parameters ───
    pub scheduler_id: DomainId,       // Parent scheduler domain
    pub priority: u32,
    pub period_ns: u64,               // For periodic domains
    pub budget_ns: u64,               // Per-period allocation
    
    // ─── Event State ───
    pub pending_notifications: AtomicU64, // Bitmap of pending notify caps
    pub pending_event_counts: AtomicU32,  // Count of event counts with data
    
    // ─── Fault Information ───
    pub fault_type: AtomicU32,
    pub fault_addr: AtomicU64,
    pub fault_cap: AtomicU32,         // Cap slot that caused fault
    
    _pad: [u8; 4],
}

const _: () = assert!(core::mem::size_of::<DomainControlBlock>() == 128);

#[repr(u32)]
#[derive(Copy, Clone, Debug, PartialEq, Eq)]
pub enum DomainState {
    Inactive  = 0,  // Just created, never run
    Runnable  = 1,  // Ready to receive CPU time
    Running   = 2,  // Currently executing
    Blocked   = 3,  // Waiting on notification/event/endpoint
    Suspended = 4,  // Explicitly suspended by parent
    Faulted   = 5,  // Faulted, needs handler
}

#[repr(u32)]
#[derive(Copy, Clone, Debug)]
pub enum BlockReason {
    None         = 0,
    Notification = 1,  // NotifyCap::wait()
    EventCount   = 2,  // EventCountCap::await_ge()
    Endpoint     = 3,  // EndpointCap::call() or recv()
    TimeDonation = 4,  // Donated time, waiting for return
}
```

### DCB Page Layout

```
                      DCB SHARED PAGE (4KB)
      ┌───────────────────────────────────────────────┐
      │                                               │
0x000 │  ┌─────────────────────────────────────────┐  │
      │  │ DCB 0 (128 bytes)                       │  │
      │  │  id, state, time_used, events...        │  │
0x080 │  ├─────────────────────────────────────────┤  │
      │  │ DCB 1 (128 bytes)                       │  │
      │  │                                         │  │
0x100 │  ├─────────────────────────────────────────┤  │
      │  │ DCB 2 (128 bytes)                       │  │
      │  │                                         │  │
0x180 │  ├─────────────────────────────────────────┤  │
      │  │ DCB 3 (128 bytes)                       │  │
      │  │                                         │  │
      │  ├─────────────────────────────────────────┤  │
      │  │ ...                                     │  │
      │  │                                         │  │
0xF80 │  │ DCB 31 (128 bytes)                      │  │
      │  └─────────────────────────────────────────┘  │
      │                                               │
      └───────────────────────────────────────────────┘
    
    32 DCBs per 4KB page
    Multiple pages for more domains
```

### Zero-Syscall State Access

```rust
/// Userspace view of DCB array
/// Mapped read-only at a well-known address
pub struct DcbView {
    base: *const DomainControlBlock,
}

impl DcbView {
    /// Get from well-known address (set up by kernel at domain creation)
    pub const fn new() -> Self {
        Self {
            base: 0xFFFF_0000_0000_0000 as *const DomainControlBlock,
        }
    }
    
    /// Read any domain's state - NO SYSCALL!
    #[inline(always)]
    pub fn get(&self, id: DomainId) -> &DomainControlBlock {
        unsafe { &*self.base.add(id.0 as usize) }
    }
    
    /// Get my own DCB
    #[inline(always)]
    pub fn myself(&self) -> &DomainControlBlock {
        self.get(current_domain_id())
    }
}

// Global accessor
pub static DCB: DcbView = DcbView::new();
```

### Syscall vs Shared Page Cost Comparison

```
                SYSCALL APPROACH                 SHARED PAGE APPROACH
                ────────────────                 ────────────────────
                
Scheduler                                    Scheduler
    │                                            │
    │ invoke(domain_cap,                         │ let dcb = DCB.get(id);
    │        DomainOp::Info)                     │ let state = dcb.state.load();
    │                                            │
    ▼                                            ▼
┌─────────┐                                  ┌─────────┐
│ SVC #0  │  ← trap to kernel                │ LDR x0, │  ← just a load!
└────┬────┘                                  │ [x1]    │
     │                                       └─────────┘
     ▼                                       
┌─────────────────────┐                      Cost: ~1-3 cycles
│ Save registers      │                      (L1 cache hit)
│ Validate cap        │                      
│ Lookup domain       │                      
│ Read state          │                      
│ Restore registers   │                      
│ ERET                │                      
└─────────────────────┘                      

Cost: ~100-500 cycles
```

### Kernel Updates to DCB

The kernel writes to DCB fields at specific points:

```rust
impl Kernel {
    /// Called when domain is activated (receives CPU time)
    fn activate_domain(&mut self, id: DomainId, time_budget_ns: u64) {
        let dcb = self.dcb_mut(id);
        
        dcb.state.store(DomainState::Running as u32, Ordering::Release);
        dcb.time_remaining_ns.store(time_budget_ns, Ordering::Release);
        dcb.activation_count.fetch_add(1, Ordering::Relaxed);
    }
    
    /// Called on context switch away from this domain
    fn deactivate_domain(&mut self, id: DomainId, reason: DeactivateReason) {
        let dcb = self.dcb_mut(id);
        let elapsed = /* calculate from timer */;
        
        // Update time accounting
        dcb.time_used_ns.fetch_add(elapsed, Ordering::Relaxed);
        dcb.time_remaining_ns.fetch_sub(elapsed, Ordering::Relaxed);
        
        // Update state based on reason
        match reason {
            DeactivateReason::TimeExhausted => {
                dcb.state.store(DomainState::Runnable as u32, Ordering::Release);
            }
            DeactivateReason::BlockedOnNotification(cap_slot) => {
                dcb.state.store(DomainState::Blocked as u32, Ordering::Release);
                dcb.block_reason.store(BlockReason::Notification as u32, Ordering::Relaxed);
                dcb.blocked_on_cap.store(cap_slot, Ordering::Relaxed);
            }
            DeactivateReason::Faulted(fault) => {
                dcb.state.store(DomainState::Faulted as u32, Ordering::Release);
                dcb.fault_type.store(fault.type_code(), Ordering::Relaxed);
                dcb.fault_addr.store(fault.addr(), Ordering::Relaxed);
            }
            // ... other cases
        }
    }
    
    /// Called when event arrives for blocked domain
    fn signal_domain(&mut self, id: DomainId, notify_bit: u8) {
        let dcb = self.dcb_mut(id);
        
        dcb.pending_notifications.fetch_or(1 << notify_bit, Ordering::Release);
        
        // If blocked on notifications, make runnable
        if dcb.state.load(Ordering::Acquire) == DomainState::Blocked as u32
            && dcb.block_reason.load(Ordering::Relaxed) == BlockReason::Notification as u32 
        {
            dcb.state.store(DomainState::Runnable as u32, Ordering::Release);
        }
    }
}
```

### Memory Ordering Protocol


```
     KERNEL (writer)                    USERSPACE (reader)
     ───────────────                    ──────────────────

     // Update multiple fields          
     dcb.time_used.store(x, Relaxed);   
     dcb.time_remaining.store(y, Relaxed);
     dcb.state.store(z, Release);  ──────────────────────┐
                        │                                │
                        │ Release ensures all            │
                        │ prior writes visible           │
                        ▼                                ▼
                                        let state = dcb.state.load(Acquire);
                                        // Acquire ensures we see
                                        // all writes before the Release
                                        let used = dcb.time_used.load(Relaxed);
                                        let rem = dcb.time_remaining.load(Relaxed);
```

### Scheduler Using Shared DCB

```rust
/// User-space scheduler with zero-syscall state queries
struct Scheduler {
    managed: Vec<DomainId>,
    domain_caps: HashMap<DomainId, DomainCap>,
}

impl Scheduler {
    fn run(&mut self, mut budget: TimeCap) -> ! {
        loop {
            // ═══════════════════════════════════════════════════
            // PHASE 1: Collect runnable domains (NO SYSCALLS!)
            // ═══════════════════════════════════════════════════
            
            let mut runnable = Vec::new();
            
            for &id in &self.managed {
                let dcb = DCB.get(id);
                
                // Just memory loads - nanoseconds, not microseconds
                let state = dcb.state.load(Ordering::Acquire);
                
                if state == DomainState::Runnable as u32 {
                    let used = dcb.time_used_ns.load(Ordering::Relaxed);
                    let prio = dcb.priority;
                    
                    runnable.push((id, prio, used));
                }
            }
            
            // ═══════════════════════════════════════════════════
            // PHASE 2: Pick best candidate (policy decision)
            // ═══════════════════════════════════════════════════
            
            // Sort by priority, then by least CPU used (fair)
            runnable.sort_by_key(|(_, prio, used)| {
                (core::cmp::Reverse(*prio), *used)
            });
            
            // ═══════════════════════════════════════════════════
            // PHASE 3: Donate time (ONE syscall per scheduling decision)
            // ═══════════════════════════════════════════════════
            
            if let Some((id, _, _)) = runnable.first() {
                let slice = budget.split(10_000_000).unwrap(); // 10ms
                let domain_cap = &self.domain_caps[id];
                
                // THIS is where the syscall happens
                let _ = slice.donate(domain_cap);
                
                // Domain ran and returned - check why via DCB (no syscall!)
                let dcb = DCB.get(*id);
                let state = dcb.state.load(Ordering::Acquire);
                
                if state == DomainState::Faulted as u32 {
                    let fault = dcb.fault_type.load(Ordering::Relaxed);
                    let addr = dcb.fault_addr.load(Ordering::Relaxed);
                    self.handle_fault(*id, fault, addr);
                }
            } else {
                // Nothing runnable - yield remaining budget
                drop(budget);
                budget = self.wait_for_new_budget();
            }
        }
    }
    
    /// QoS monitoring - completely syscall-free!
    fn print_qos_stats(&self) {
        println!("Domain QoS Stats:");
        println!("─────────────────────────────────────────────");
        
        for &id in &self.managed {
            let dcb = DCB.get(id);
            
            let name = core::str::from_utf8(&dcb.name)
                .unwrap_or("???")
                .trim_end_matches('\0');
            let used_ms = dcb.time_used_ns.load(Ordering::Relaxed) / 1_000_000;
            let activations = dcb.activation_count.load(Ordering::Relaxed);
            let state = dcb.state.load(Ordering::Relaxed);
            
            println!("  {:16} │ {:>8}ms │ {:>6} activations │ state={}", 
                     name, used_ms, activations, state);
        }
    }
}
```

### Security Model

```
┌─────────────────────────────────────────────────────────────────┐
│                     SECURITY MODEL                              │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  KERNEL writes DCB        USERSPACE reads DCB                   │
│  ─────────────────        ───────────────────                   │
│                                                                 │
│  ┌─────────────┐          ┌─────────────┐                       │
│  │ RW mapping  │          │ RO mapping  │                       │
│  │ (kernel)    │          │ (user)      │                       │
│  └──────┬──────┘          └──────┬──────┘                       │
│         │                        │                              │
│         │    Same physical       │                              │
│         └────── page ────────────┘                              │
│                  │                                              │
│                  ▼                                              │
│         ┌─────────────────┐                                     │
│         │ Physical DCB    │                                     │
│         │ Page            │                                     │
│         └─────────────────┘                                     │
│                                                                 │
│  User CANNOT modify DCB - any write attempt causes fault        │
│  User CAN read any DCB - information disclosure by design       │
│                                                                 │
│  This is intentional: schedulers need visibility into           │
│  child domain state for QoS decisions.                          │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

The Nemesis philosophy: **make the common case (reading state) free, pay only for mutations (syscalls).**
