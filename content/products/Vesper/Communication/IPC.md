+++
title "Cross-Domain Communication (IPC)"
+++

## Cross-Domain Communication (IPC)

Single address space enables zero-copy via shared buffers. No marshaling needed - just grant the capability.

### IPC Methods Comparison

|Method|Use Case|Latency|Details|
|---|---|---|---|
|**Buffer Sharing**|Large data (video, packets)|~50-100 cycles|Zero-copy, kernel validates cap not data|
|**Synchronous Call**|Small messages (≤6 words)|~200-500 cycles|Register-based, direct domain switch|
|**Notifications**|IRQs, wakeups, completion|~30 cycles|Bitmap-based, coalescing, non-blocking|
|**Event Counts**|Streaming, flow control|~30 cycles|Monotonic counter, exact counts|

### Buffer Sharing Pattern

```rust
// Large buffer sharing pattern (Nemesis-style)

// Producer creates buffer in shared region
let buf: BufferCap<ReadWrite> = Buffer::create(
    64 * 1024,  // 64KB
    BufferFlags::CACHED | BufferFlags::SHARED,
)?;

// Write video frame directly (no copy)
let frame_data = buf.as_mut_slice();
encoder.write_frame(frame_data);

// Derive read-only cap for consumer
let consumer_view = buf.derive(Rights::READ)?;

// Grant to consumer domain + notify
consumer_domain.grant(consumer_view)?;
consumer_notify.signal(FRAME_READY)?;

// Consumer reads same physical memory - zero copy!
```

### Buffer Pool Pattern

```
   Producer                    Consumer
┌───────────┐                ┌───────────┐
│  [Full]   │                │[Reading..]│
│  [Full]   │      ⇄         │  [Empty]  │
│[Writing..]│                │  [Empty]  │
└───────────┘                └───────────┘

Ring buffer of BufferCaps - producer fills, consumer drains.
No allocation in hot path.
```
