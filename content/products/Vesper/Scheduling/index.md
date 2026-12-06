+++
title "Scheduling"
weight 80
+++

#todo Clean up these paragraphs a bit, they are mixture of two similar articles from the old wiki:

Barham's thesis [@barhamDevicesMultiserviceOperating1996, §3.6] puts the case for user-level scheduling:

> Scheduling can be viewed as the process of multiplexing the CPU resource between computational tasks. The schedulable entity of an operating system often places constraints both on the scheduling algorithms which may be employed and the functionality provided to the application.
>
> The recent gain in popularity of multi-threaded programming due to languages such as Modula-3 has led many operating system designers to provide kernel-level thread support mechanisms [@accettaMachNewKernel1986]. The kernel therefore schedules threads rather than processes. Whilst this reduces the functionality required in applications and usually results in more efficient processor context-switches, the necessary thread scheduling policy decisions must also be migrated into the kernel. As pointed out in section 2.6 [of the thesis], this is highly undesirable.

Since nano-kernel avoids policies, implementing a scheduling policy inside the kernel is unadvisable.

Scheduling must be delegated to user-level scheduler and kernel should only provide thread manipulation and interrupt support functions necessary. Capability model provides a way for server holding capability to a thread to manipulate it's registers and stack.

A library OS implementation of scheduling is therefore possible.

The desire to move such decisions out of the kernel make interesting variants where actual scheduling is performed by the user-level domain scheduler upon an **upcall** from the kernel.

RT-friendly scheduling in seL4:
![seL4 Benno scheduling](../image/seL4-Benno-scheduling.png)

# Scheduling and Synchronization

 - The scheduler is a replaceable component.
 - The scheduler runs in user mode.
 - The scheduler implements all actions that may change the calling thread’s state (e.g. run → blocked and blocked → ready).
 - Threads cannot block anywhere except inside the scheduler. The scheduler knows all waiting and active threads.
 - The scheduler provides synchronization via events.

## CPU Inheritance Scheduling

 * Threads schedule "each other" by donating the CPU using "directed yield" primitive.
 * One "root scheduler thread" per CPU sources all CPU time.
 * Kernel "dispatcher" manages threads, events and CPU donation without making any scheduling policy decisions.

## The Dispatcher

 * Implements thread sleep, wakeup, schedule, etc.
 * Runs in context of currently running thread.
 * Has no notion of thread priority, CPU usage, clocks or timers.
 * Dispatcher wakes up a scheduler thread when
   * Scheduler's client blocks.
   * Event of interest to the scheduler occurs.

## The schedule() operation

`schedule(thread, control_port, sensitivity)`

Sensitivity levels:
 * SCHEDULE_ON_BLOCK  Wake the scheduler any time its client thread blocks.
 * SCHEDULE_ON_SWITCH Wake the scheduler only when a different client is requesting the CPU.
 * SCHEDULE_ON_CONFLICT  Wake the scheduler only when two or more clients are runnable at the same time.

----

[Wait-free syncronization](http://www.cs.brown.edu/~mph/publications.html) (for lock-free scheduler)

----

Upcalls let user processes make better scheduling decisions when activated by the kernel scheduler. 
In particular, the user-level scheduler in each process may choose which thread to execute now based on application-specific knowledge. 

Upcalls work much like signal handlers - there is usually ONE entry point to the domain, which is invoked by the kernel and given a bit of process context to perform userspace scheduling.

## Self-Scheduling Model

The kernel provides mechanism (time slices as capabilities). Policy lives entirely in user-space schedulers. **Time operations are capability invocations, not special syscalls.**

## Threading

Vesper provides threads to represent an execution context *and manage processor time*. A thread is represented by its thread control block object (TCB). Each TCB has an associated CapSpace and VSpace which may be shared with other threads. A TCB may also have an IPC buffer, which is used to pass extra arguments during IPC or kernel object invocation that do not fit in the architecture-defined message registers. While it is not mandatory that a thread has an IPC buffer, it will not be able to perform most kernel invocations, as they require cap transfer. Each thread belongs to exactly one security domain (*this is probably not necessary*).

#### Structures notes

  * `kern__thread_create` creates a thread in nester address space, inits thread stack to point to in-kernel thread booter. Activation is not created until first thread's upcall. Thread is added to runnable queue.

  * when scheduler donates cpu time to newly created thread, a new activation is created and thread boot upcalls into target space's thread entrypoint.

  * whenever thread returns from the entrypoint, it is about to exit – all resources are cleaned up, activations terminated and thread destroys itself. (same as calling `kern__thread_destroy`)


For modern OS a for-free thread distributability is crucial (@sa Alpha kernel).

---

 #todo these need final summarisation

#### Threads / Activations \[migrating threads model]

Migrating threads implementation. Threads start living in kernel and make excursions to user tasks and above.
Mach style - thread/activation duality with similar semantics to Mach's.

Separation between "kernel" and "glue code".

Tasks make "bindings" which declares which interfaces and calls they can perform. Security checks are performed when binding. Token revocation can happen during runtime as well at interface granularity level (?).

From [@fordInterfaceExecutionModels1999]:

scheduler activations [@andersonSchedulerActivationsEffective1992]

Quicksilver [@haskinRecoveryManagementQuickSilver1988] and Nonstop [@bartlettNonStopKernel1981] are transactional operating systems; in both of these systems, the kernel provides primitives for maintaining transactional semantics in a distributed system. In this way, transactional semantics are provided for high-level services such as ﬁle operations even though the basic kernel operations on which they are built may not be.

#### IPC

Atomic "stateless" IPC - no continuations.
Purely atomic kernel API [@fordInterfaceExecutionModels1999].

both process- and interrupt-models are possible for testing thanks to fluke architecture.
(process-model improves preemptibility, interrupt-model improves memory usage)

 * In terms of preemption latency, an interrupt-model kernel can perform as well as an equivalently conﬁgured process-model kernel, but a fully-preemptible process-model kernel provides the lowest latency.

> from sel4: (seL4 is a single kernel-stack operating system)

process-fully-preemptible model is good for low-latency desktop.
interrupt-partially-preemptible shall be fine for embedded/memory constrained devices and appliances.

> For example, Mach’s average per-thread kernel memory overhead was reduced by 85% when the kernel was changed to use a partial interrupt model [@dravesControlTransferOperating1994; @dravesUsingContinuationsImplement1991].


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
