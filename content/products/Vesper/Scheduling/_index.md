+++
title = "Scheduling"
draft = true
+++

## Self-Scheduling Model

The kernel provides mechanism (time slices as capabilities). Policy lives entirely in user-space schedulers. **Time operations are capability invocations, not special syscalls.**

### TimeCap: Time as a First-Class Capability

```
┌─────────────────────────────────────────────────────────────────┐
│                    TimeCap Kernel Object                        │
├─────────────────────────────────────────────────────────────────┤
│  remaining_us: u64        // Microseconds remaining             │
│  deadline: Instant        // Absolute deadline (for preemption) │
│  parent: Option<CapSlot>  // Derivation tree (for revocation)   │
└─────────────────────────────────────────────────────────────────┘

Invocation Operations (via CapInvoke syscall):
┌─────────────────────────────────────────────────────────────────┐
│  OP_DONATE  │ Transfer time + switch to target domain           │
│  OP_SPLIT   │ Carve off portion into new TimeCap                │
│  OP_MERGE   │ Combine two TimeCaps (must share parent)          │
│  OP_QUERY   │ Read remaining microseconds                       │
└─────────────────────────────────────────────────────────────────┘
```

### Scheduling Flow

```
┌──────────────┐                      ┌──────────────┐
│  Scheduler   │   invoke(timecap,    │   Worker     │
│  Domain      │   OP_DONATE, worker) │   Domain     │
│              │ ────────────────────→│              │
│  (blocks)    │                      │  (running)   │
│              │                      │              │
│              │←─────────────────────│              │
│  (resumes)   │   time exhausted     │  (blocked)   │
│              │   OR cap deleted     │              │
└──────────────┘                      └──────────────┘
```

### TimeCap Rust API

```rust
/// Time capability - represents a slice of CPU time.
/// Implements Rust ownership: donate() consumes self, preventing double-donate.
pub struct TimeCap {
    cap: Cap<Time>,
}

impl TimeCap {
    /// Donate this time slice to target domain.
    /// Consumes self - you cannot use this TimeCap after donation.
    /// Current domain blocks until target exhausts time or yields.
    pub fn donate(self, target: &DomainCap) -> Result<(), SchedError> {
        let ret = unsafe {
            syscall4(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                TimeOp::Donate as u64,
                target.cap.slot as u64,
                0
            )
        };
        // self is consumed (moved) - prevents double-donate at compile time
        core::mem::forget(self);  // Don't run Drop
        Error::from_code(ret)
    }
    
    /// Split off `amount_us` microseconds into a new TimeCap.
    /// Self retains the remainder. Returns error if amount > remaining.
    pub fn split(&mut self, amount_us: u64) -> Result<TimeCap, SchedError> {
        let new_slot = cspace_alloc()?;
        let ret = unsafe {
            syscall4(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                TimeOp::Split as u64,
                amount_us,
                new_slot as u64
            )
        };
        if ret == 0 {
            Ok(TimeCap { cap: Cap::new(new_slot) })
        } else {
            cspace_free(new_slot);
            Err(SchedError::from_code(ret))
        }
    }
    
    /// Merge another TimeCap into this one.
    /// Other must share the same parent in derivation tree.
    /// Consumes other.
    pub fn merge(&mut self, other: TimeCap) -> Result<(), SchedError> {
        let ret = unsafe {
            syscall4(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                TimeOp::Merge as u64,
                other.cap.slot as u64,
                0
            )
        };
        core::mem::forget(other);  // Consumed by kernel
        Error::from_code(ret)
    }
    
    /// Query remaining time in microseconds.
    #[inline]
    pub fn remaining(&self) -> u64 {
        unsafe {
            syscall4(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                TimeOp::Query as u64,
                0, 0
            )
        }
    }
}

/// Dropping a TimeCap returns remaining time to parent scheduler.
/// This is how "yield" works - just drop your time cap.
impl Drop for TimeCap {
    fn drop(&mut self) {
        unsafe {
            syscall2(Syscall::CapDelete, self.cap.slot as u64, 0);
        }
        // Kernel returns remaining time to parent in derivation tree
    }
}

#[repr(u8)]
enum TimeOp {
    Donate = 0,
    Split  = 1,
    Merge  = 2,
    Query  = 3,
}
```

### User-Space Scheduler Example

```rust
/// Composite-style user-level scheduler
struct Scheduler {
    /// Domains we schedule, with their time budgets
    runqueue: VecDeque<SchedEntity>,
    /// Idle domain (runs when nothing else ready)
    idle: DomainCap,
    /// Notification for wakeup events
    wakeup_notify: NotifyCap,
}

struct SchedEntity {
    domain: DomainCap,
    priority: u8,
    slice_us: u64,  // How much time to give per activation
}

impl Scheduler {
    /// Main scheduler loop - receives time from parent, distributes to children
    fn run(&mut self, mut budget: TimeCap) -> ! {
        loop {
            // Check for wakeup events (non-blocking)
            let woken = self.wakeup_notify.poll();
            self.handle_wakeups(woken);
            
            match self.pick_next() {
                Some(entity) => {
                    // Carve off time slice for this domain
                    match budget.split(entity.slice_us) {
                        Ok(slice) => {
                            // Donate slice to domain (blocks until return)
                            let _ = slice.donate(&entity.domain);
                            // Domain ran and returned - re-enqueue if runnable
                            self.runqueue.push_back(entity);
                        }
                        Err(_) => {
                            // Not enough time left - give everything
                            let _ = budget.donate(&entity.domain);
                            // Budget exhausted, will receive new one from parent
                            budget = self.receive_new_budget();
                        }
                    }
                }
                None => {
                    // Nothing runnable - wait for wakeup or donate to idle
                    if budget.remaining() > 1000 {
                        // Donate to idle, will return on timer
                        let _ = budget.donate(&self.idle);
                    } else {
                        // Almost out of time, just drop it
                        drop(budget);
                        budget = self.receive_new_budget();
                    }
                }
            }
        }
    }
    
    fn pick_next(&mut self) -> Option<SchedEntity> {
        // Priority-based selection
        self.runqueue.pop_front()
    }
}
```

### Hierarchical Scheduling

```
                     ┌─────────────────────┐
                     │   Root Scheduler    │
                     │   budget: 100ms     │
                     └──────────┬──────────┘
                                │
            ┌───────────────────┼───────────────────┐
            │ split(40ms)       │ split(40ms)       │ split(20ms)
            ▼                   ▼                   ▼
    ┌───────────────┐   ┌───────────────┐   ┌───────────────┐
    │ RT Scheduler  │   │  BE Scheduler │   │  IRQ Handler  │
    │ budget: 40ms  │   │ budget: 40ms  │   │  budget: 20ms │
    └───────┬───────┘   └───────┬───────┘   └───────────────┘
            │                   │
    ┌───────┴───────┐   ┌───────┴───────┐
    │split(20ms)    │   │  (dynamic)    │
    ▼               ▼   ▼               ▼
┌───────┐       ┌───────┐  ┌───────┐  ┌───────┐
│ Audio │       │ Video │  │ App1  │  │ App2  │
│ 20ms  │       │ 20ms  │  │  ??   │  │  ??   │
└───────┘       └───────┘  └───────┘  └───────┘

Each scheduler owns TimeCaps and distributes via split+donate.
Revocation flows down the tree - parent can revoke children.
```

### Preemption via Capability Revocation

```
    Parent Scheduler               Child Domain
    ────────────────               ────────────────
         │                              │
         │  donate(timecap)             │
         └─────────────────────────────→│ (running)
                                        │
         â†‘                              │
         │  Timer IRQ!                  │
         │  (deadline in timecap)       │
         │                              │
    ┌────┴────────────────────┐         │
    │ Kernel checks deadline: │         │
    │ timecap.deadline passed │←────────┘
    │                         │
    │ Action: revoke timecap  │
    │ Return control to donor │
    └────┬────────────────────┘
         │
         ▼
    (parent resumes,
     child's timecap
     now invalid)
```

The kernel enforces deadlines but **policy** (what deadline to set, what to do after preemption) remains in userspace.
