+++
title "Async Primitives: Notifications vs Event Counts"
weight 40
+++

## Async Primitives: Notifications vs Event Counts

The kernel provides two complementary async primitives, each optimized for different use cases. Both cost ~30 cycles (single atomic operation).

### When to Use Each

|Use Case|Primitive|Why|
|---|---|---|
|IRQ handling|Notification|Multiple IRQs coalesce; identity matters|
|Thread pool wakeup|Notification|"Wake any worker" semantics|
|Completion signals|Notification|Binary "done" flag sufficient|
|Video/audio streaming|Event Count|Need exact frame counts for QoS|
|Network packet queues|Event Count|Flow control requires queue depth|
|Producer-consumer rings|Event Count|Backpressure from lag detection|

```
Notification (Bitmap)                Event Count (Counter)
─────────────────────                ────────────────────
┌─────────────────────┐              ┌─────────────────────┐
│ bits: u64           │              │ value: u64          │
│ ┌─┬─┬─┬─┬─┬─┬─┬─┐   │              │ ┌─────────────────┐ │
│ │0│1│0│0│1│0│0│0│   │              │ │       47        │ │
│ └─┴─┴─┴─┴─┴─┴─┴─┘   │              │ └─────────────────┘ │
│ (64 channels)       │              │ (monotonic)         │
└─────────────────────┘              └─────────────────────┘

signal(bits): atomic OR              advance(n): atomic ADD
wait(): block, return+clear          await(n): block until >= n
poll(): non-blocking check           read(): get current value

✓ Coalescing (3 signals = 1 event)   ✓ Exact count (3 advances = 3)
✓ 64 independent channels            ✓ Built-in flow control
✓ Identity: WHICH thing happened     ✓ Sequence: HOW MANY happened
```

---

## Notifications (seL4-style Bitmap)

Word-sized bitmap for edge-triggered events. Multiple signals to the same bit coalesce — perfect for IRQs where you don't care how many times, just that it happened.

### Kernel Object

```
┌─────────────────────────────────────────────────────────────────┐
│                 Notification Kernel Object (~16 bytes)          │
├─────────────────────────────────────────────────────────────────┤
│  state: u64          // Bitmap + 2-bit state enum               │
│  waiters: WaitQueue  // Blocked domains                         │
│  bound: Option<Cap>  // Optional bound domain for fast wakeup   │
└─────────────────────────────────────────────────────────────────┘

Operations (via CapInvoke):
┌─────────────────────────────────────────────────────────────────┐
│  OP_SIGNAL  │ Atomic OR bits into bitmap (never blocks)         │
│  OP_WAIT    │ Block until any bit set, return + clear all       │
│  OP_POLL    │ Non-blocking check, return + clear all            │
└─────────────────────────────────────────────────────────────────┘
```

### NotifyCap Rust API

```rust
/// Notification capability - bitmap-based async signaling.
/// Best for: IRQs, completion events, wakeups.
pub struct NotifyCap {
    cap: Cap<Notification>,
}

impl NotifyCap {
    /// Signal: atomic OR into bitmap (always non-blocking)
    /// Multiple signals to same bit coalesce - this is a feature!
    /// ~30 cycles, no domain switch needed
    #[inline]
    pub fn signal(&self, bits: u64) {
        unsafe {
            syscall3(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                NotifyOp::Signal as u64,
                bits
            );
        }
    }
    
    /// Wait: block until any bit set, returns + clears ALL bits
    #[inline]
    pub fn wait(&self) -> u64 {
        unsafe {
            syscall2(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                NotifyOp::Wait as u64
            )
        }
    }
    
    /// Poll: non-blocking check, returns + clears bits
    #[inline]
    pub fn poll(&self) -> u64 {
        unsafe {
            syscall2(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                NotifyOp::Poll as u64
            )
        }
    }
}

#[repr(u8)]
enum NotifyOp {
    Signal = 0,
    Wait   = 1,
    Poll   = 2,
}
```

### Example: IRQ Handling

```rust
/// IRQ handler domain - receives hardware interrupts via notifications.
/// Kernel binds IRQ lines to notification bits.

// IRQ bit assignments (set by kernel during IRQ binding)
const IRQ_TIMER: u64 = 1 << 0;
const IRQ_DISK:  u64 = 1 << 1;
const IRQ_NET:   u64 = 1 << 2;
const IRQ_USB:   u64 = 1 << 3;
const IRQ_GPU:   u64 = 1 << 4;

struct IrqHandler {
    irq_notify: NotifyCap,
    
    // Device-specific handlers
    disk_handler: DiskDriver,
    net_handler: NetDriver,
    usb_handler: UsbDriver,
    gpu_handler: GpuDriver,
}

impl IrqHandler {
    /// Main IRQ handling loop
    fn run(&mut self) -> ! {
        loop {
            // Wait for any IRQ (blocks until hardware signals)
            // Multiple IRQs that fire while we're processing coalesce
            // into a single bitmap - we handle them all in one pass
            let pending = self.irq_notify.wait();
            
            // Handle all pending IRQs
            // Order matters for priority - handle timer first
            if pending & IRQ_TIMER != 0 {
                self.handle_timer();
            }
            
            if pending & IRQ_DISK != 0 {
                // Disk completed - might have multiple completions coalesced
                self.disk_handler.process_completions();
            }
            
            if pending & IRQ_NET != 0 {
                // Network packets arrived - batch process
                self.net_handler.drain_rx_ring();
            }
            
            if pending & IRQ_USB != 0 {
                self.usb_handler.handle_events();
            }
            
            if pending & IRQ_GPU != 0 {
                self.gpu_handler.handle_vsync();
            }
            
            // ACK all handled IRQs to hardware
            self.ack_irqs(pending);
        }
    }
    
    fn handle_timer(&mut self) {
        // Timer tick - update system time, check deadlines
        SYSTEM_TIME.fetch_add(TICK_NS, Ordering::Relaxed);
        
        // Wake any domains waiting on timeouts
        // (would signal their wakeup notifications)
    }
}

/// Kernel-side: binding IRQ to notification
/// Called during driver initialization
fn bind_irq_to_notification(irq: u32, notify_cap: CapSlot, bit: u8) {
    // Kernel remembers: when IRQ N fires, signal bit B of notification cap C
    IRQ_TABLE[irq as usize] = IrqBinding {
        notify_cap,
        badge: 1u64 << bit,
    };
}

/// Kernel IRQ entry point (called from interrupt vector)
fn handle_hardware_irq(irq: u32) {
    if let Some(binding) = IRQ_TABLE.get(irq as usize) {
        // Just signal the notification - domain will handle it
        // This is ~30 cycles, then we return from interrupt
        let notify = lookup_cap(binding.notify_cap);
        notify.signal(binding.badge);
    }
}
```

### Notification Patterns

**Bounded Work Queue:**

```rust
// Use high bit as "overflow" flag
const OVERFLOW: u64 = 1 << 63;

fn enqueue_work(&self, work_id: usize) {
    if work_id < 63 {
        self.notify.signal(1 << work_id);
    } else {
        // Too many pending - signal overflow
        self.notify.signal(OVERFLOW);
    }
}

fn process_work(&self) {
    let bits = self.notify.wait();
    
    if bits & OVERFLOW != 0 {
        // Overflow - scan full work queue
        self.process_overflow_queue();
    }
    
    // Process individual work items
    for id in BitIter::new(bits & !OVERFLOW) {
        self.handle_work(id);
    }
}
```

**Thread Pool Wakeup:**

```rust
// Any-worker wakeup pattern
impl ThreadPool {
    fn wake_one_worker(&self) {
        // Signal bit 0 - any waiting worker will wake
        self.worker_notify.signal(1);
    }
    
    fn worker_loop(&self, worker_id: usize) {
        loop {
            // All workers wait on same notification
            let _ = self.worker_notify.wait();
            
            // Race to grab work from queue
            if let Some(task) = self.queue.pop() {
                task.run();
            }
            // If lost race, loop back and wait again
        }
    }
}
```

---

## Event Counts (Nemesis-style Monotonic Counter)

Monotonically increasing counter for exact event counting. Based on Reed-Kanodia event counts (1979). Unlike notifications, signals never coalesce — essential for flow control and QoS.

### Kernel Object

```
┌─────────────────────────────────────────────────────────────────┐
│                 EventCount Kernel Object (~24 bytes)            │
├─────────────────────────────────────────────────────────────────┤
│  value: u64          // Monotonically increasing counter        │
│  waiters: WaitQueue  // Domains waiting for value >= target     │
└─────────────────────────────────────────────────────────────────┘

Operations (via CapInvoke):
┌─────────────────────────────────────────────────────────────────┐
│  OP_ADVANCE │ Atomic ADD delta to counter (never blocks)        │
│  OP_AWAIT   │ Block until value >= target, return current       │
│  OP_READ    │ Non-blocking read of current value                │
└─────────────────────────────────────────────────────────────────┘
```

### EventCountCap Rust API

```rust
/// Event count capability - monotonic counter for exact event tracking.
/// Best for: streaming, flow control, producer-consumer coordination.
/// 
/// Unlike notifications, every advance() is counted - no coalescing.
/// This lets consumers know exactly how far behind they are.
pub struct EventCountCap {
    cap: Cap<EventCount>,
}

impl EventCountCap {
    /// Advance: atomically increment counter by delta.
    /// Returns new value. Never blocks. ~30 cycles.
    #[inline]
    pub fn advance(&self, delta: u64) -> u64 {
        unsafe {
            syscall3(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                EventOp::Advance as u64,
                delta
            )
        }
    }
    
    /// Await: block until value >= target.
    /// Returns current value (may be > target if producer is fast).
    #[inline]
    pub fn await_ge(&self, target: u64) -> u64 {
        unsafe {
            syscall3(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                EventOp::Await as u64,
                target
            )
        }
    }
    
    /// Read: get current value without blocking.
    #[inline]
    pub fn read(&self) -> u64 {
        unsafe {
            syscall2(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                EventOp::Read as u64
            )
        }
    }
}

#[repr(u8)]
enum EventOp {
    Advance = 0,
    Await   = 1,
    Read    = 2,
}

/// Helper: tracks consumer position for a single reader
pub struct EventCountReader {
    ec: EventCountCap,
    last_seen: u64,
}

impl EventCountReader {
    pub fn new(ec: EventCountCap) -> Self {
        let initial = ec.read();
        Self { ec, last_seen: initial }
    }
    
    /// Wait for next event(s), returns count since last wait
    pub fn wait_next(&mut self) -> u64 {
        let target = self.last_seen + 1;
        let current = self.ec.await_ge(target);
        let delta = current - self.last_seen;
        self.last_seen = current;
        delta
    }
    
    /// Check how many events pending without blocking
    pub fn pending(&self) -> u64 {
        self.ec.read() - self.last_seen
    }
}
```

### Example: Zero-Copy Video Pipeline (fbuf-style)

```rust
/// Video pipeline using event counts for precise flow control.
/// Based on Nemesis IO channels and Druschel's fbufs.
/// 
/// Key insight: event counts let producer and consumer each know
/// exactly how far ahead/behind they are with a single subtraction.

struct VideoPipeline {
    // Ring of frame buffers (shared memory, pre-allocated)
    frames: [FrameBuffer; 4],
    
    // Two event counts form the flow control mechanism:
    // - produced: incremented when camera writes a frame
    // - consumed: incremented when encoder finishes a frame
    produced: EventCountCap,  // camera increments
    consumed: EventCountCap,  // encoder increments
    
    // Scheduling
    encoder_domain: DomainCap,
}

impl VideoPipeline {
    /// Ring buffer index from sequence number
    #[inline]
    fn slot(&self, seq: u64) -> usize {
        (seq % self.frames.len() as u64) as usize
    }
    
    /// How many frames are in flight (written but not encoded)
    #[inline]
    fn in_flight(&self) -> u64 {
        self.produced.read() - self.consumed.read()
    }
    
    /// Is ring full?
    #[inline]
    fn is_full(&self) -> bool {
        self.in_flight() >= self.frames.len() as u64
    }
}

// ─────────────────────────────────────────────────────────────
// Producer (camera driver domain)
// ─────────────────────────────────────────────────────────────

fn camera_loop(pipe: &VideoPipeline, mut time_budget: TimeCap) {
    let mut seq = pipe.produced.read();
    
    loop {
        // ┌─────────────────────────────────────────────────────┐
        // │ FLOW CONTROL: Check if ring is full                 │
        // │ This is the key advantage of event counts!          │
        // │ With bitmaps, we'd need separate tracking state.    │
        // └─────────────────────────────────────────────────────┘
        let consumed = pipe.consumed.read();
        
        if seq - consumed >= pipe.frames.len() as u64 {
            // Ring full! Wait for encoder to free at least one slot.
            // We know exactly how far behind: (seq - consumed) frames.
            pipe.consumed.await_ge(seq - (pipe.frames.len() as u64 - 1));
        }
        
        // Write to slot (sequence number determines position)
        let idx = pipe.slot(seq);
        camera_dma_capture(&mut pipe.frames[idx]);
        
        // Signal: one more frame available
        // Unlike bitmap signal, this is NOT lost if encoder is slow
        pipe.produced.advance(1);
        seq += 1;
        
        // Give encoder time to process
        if time_budget.remaining() > 5000 {
            let encoder_time = time_budget.split(5000).unwrap();
            let _ = encoder_time.donate(&pipe.encoder_domain);
        }
    }
}

// ─────────────────────────────────────────────────────────────
// Consumer (encoder domain)
// ─────────────────────────────────────────────────────────────

fn encoder_loop(pipe: &VideoPipeline) {
    let mut seq = pipe.consumed.read();
    
    loop {
        // Wait for next frame
        seq += 1;
        let produced = pipe.produced.await_ge(seq);
        
        // ┌─────────────────────────────────────────────────────┐
        // │ QoS MONITORING: We know exactly how far behind!     │
        // │ This enables adaptive quality decisions.            │
        // └─────────────────────────────────────────────────────┘
        let pending = produced - seq + 1;
        if pending > 1 {
            log!("Encoder behind: {} frames pending", pending);
            // Could: drop frames, reduce quality, request more CPU time
        }
        
        // Process frame (zero-copy read from shared memory)
        let idx = pipe.slot(seq - 1);
        hardware_encode(&pipe.frames[idx]);
        
        // Signal: one slot freed
        // Camera is now allowed to write to this slot
        pipe.consumed.advance(1);
    }
}
```

### Pipeline Visualization

```
                    EVENT COUNT FLOW CONTROL
┌─────────────────────────────────────────────────────────────────┐
│                                                                 │
│   Camera                    Ring                    Encoder     │
│   ┌─────┐     produced=47   ┌─┬─┬─┬─┐              ┌─────┐      │
│   │ DMA │ ──────────────────│3│0│1│2│──────────────│ CPU │      │
│   └─────┘     consumed=45   └─┴─┴─┴─┘              └─────┘      │
│       │                       ⇧ ⇧                       │       │
│       │                       │ │                       │       │
│       │         in_flight = 47 - 45 = 2 frames          │       │
│       │                       │ │                       │       │
│       ▼                       │ └── idx = seq % 4       │       │
│   if in_flight >= 4:          │                         │       │
│     await consumed            └── seq tracked per-side  │       │
│                                                         ▼       │
│                                                    pending =    │
│                                                    produced-seq │
│                                                    (QoS metric) │
└─────────────────────────────────────────────────────────────────┘

Camera KNOWS:  "Ring has 2 slots free, I can write"
Encoder KNOWS: "I'm 2 frames behind, maybe reduce quality"
```

### Example: Network Packet Queue

```rust
/// High-performance network RX using event counts.
/// Handles packet batching naturally.

struct NetRxQueue {
    ring: [PacketBuffer; 256],
    
    // Hardware increments 'received' via DMA descriptor writeback
    // Software increments 'processed' after handling packets
    received: EventCountCap,   // NIC/DMA updates
    processed: EventCountCap,  // Driver updates
}

impl NetRxQueue {
    /// Process incoming packets with adaptive batching
    fn process_packets(&mut self) {
        let mut seq = self.processed.read();
        
        loop {
            // Wait for at least one packet
            seq += 1;
            let available = self.received.await_ge(seq);
            
            // Batch process: grab everything that's arrived
            // Event count tells us exactly how many!
            let batch_size = available - seq + 1;
            
            for i in 0..batch_size {
                let idx = ((seq - 1 + i) % 256) as usize;
                self.handle_packet(&self.ring[idx]);
            }
            
            // Update processed count (frees slots for NIC)
            self.processed.advance(batch_size);
            seq = available;
        }
    }
    
    /// Flow control: how many packets can NIC write?
    fn available_slots(&self) -> u64 {
        256 - (self.received.read() - self.processed.read())
    }
}
```
