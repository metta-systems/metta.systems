+++
title "System call ABI"
weight 40
+++

## Complete Syscall Interface

Minimal kernel ABI — **1 syscall total**, CapInvoke. All object-specific operations go through `CapInvoke`. Domain state queries use shared DCB pages (zero syscalls).

### CapInvoke: The Universal Object Operation

Instead of separate syscalls per object type, `CapInvoke` dispatches based on capability type:

```rust
// Kernel-side dispatch
fn handle_cap_invoke(
    slot: CapSlot,
    op: u32,
    arg0: u64,
    arg1: u64,
) -> SyscallResult {
    let cap = current_domain().cspace.lookup(slot)?;
    
    match cap.cap_type() {
        CapType::Time => time_invoke(cap, op, arg0, arg1),
        CapType::Notification => notify_invoke(cap, op, arg0),
        CapType::EventCount => event_count_invoke(cap, op, arg0),
        CapType::Endpoint => endpoint_invoke(cap, op, arg0, arg1),
        CapType::Domain => domain_invoke(cap, op, arg0, arg1),
        CapType::Buffer => buffer_invoke(cap, op, arg0, arg1),
        _ => Err(SyscallError::InvalidCapType),
    }
}

fn notify_invoke(cap: &Cap, op: u32, arg0: u64) -> SyscallResult {
    let notify = cap.as_notification()?;
    match op {
        NotifyOp::SIGNAL => {
            notify.signal(arg0);  // atomic OR
            Ok(0)
        }
        NotifyOp::WAIT => {
            Ok(notify.wait())  // blocks, returns + clears
        }
        NotifyOp::POLL => {
            Ok(notify.poll())  // non-blocking
        }
        _ => Err(SyscallError::InvalidOp),
    }
}

fn event_count_invoke(cap: &Cap, op: u32, arg0: u64) -> SyscallResult {
    let ec = cap.as_event_count()?;
    match op {
        EventOp::ADVANCE => {
            Ok(ec.advance(arg0))  // atomic ADD, returns new value
        }
        EventOp::AWAIT => {
            Ok(ec.await_ge(arg0))  // blocks until >= arg0
        }
        EventOp::READ => {
            Ok(ec.read())  // non-blocking read
        }
        _ => Err(SyscallError::InvalidOp),
    }
}

fn time_invoke(cap: &Cap, op: u32, arg0: u64, arg1: u64) -> SyscallResult {
    let time_cap = cap.as_time()?;
    match op {
        TimeOp::DONATE => {
            let target = lookup_domain_cap(arg0 as CapSlot)?;
            donate_time_and_switch(time_cap, target)
        }
        TimeOp::SPLIT => {
            let amount_us = arg0;
            let dest_slot = arg1 as CapSlot;
            split_time_cap(time_cap, amount_us, dest_slot)
        }
        TimeOp::MERGE => {
            let other_slot = arg0 as CapSlot;
            merge_time_caps(time_cap, other_slot)
        }
        TimeOp::QUERY => {
            Ok(time_cap.remaining_us())
        }
        _ => Err(SyscallError::InvalidOp),
    }
}

fn domain_invoke(cap: &Cap, op: u32, arg0: u64, arg1: u64) -> SyscallResult {
    let domain = cap.as_domain()?;
    match op {
        DomainOp::ACTIVATE => {
            // Make domain runnable (usually combined with TimeCap donation)
            domain.activate()
        }
        DomainOp::GRANT => {
            // Grant a capability to this domain's cspace
            let src_slot = arg0 as CapSlot;
            let dest_slot = arg1 as CapSlot;
            domain.grant_cap(src_slot, dest_slot)
        }
        DomainOp::SUSPEND => {
            domain.suspend()
        }
        DomainOp::RESUME => {
            domain.resume()
        }
        _ => Err(SyscallError::InvalidOp),
    }
}

#[repr(u8)]
enum DomainOp {
    Activate = 0,
    Grant    = 1,
    Suspend  = 2,
    Resume   = 3,
}
```

### Raw Syscall Implementation (AArch64)

```rust
/// AArch64 syscall using SVC instruction.
/// 
/// Register convention:
///   x8  = syscall number
///   x0-x5 = arguments
///   x0  = return value (or error code)
///   x1  = secondary return value
#[inline(always)]
unsafe fn syscall6(
    num: Syscall,
    a0: u64, a1: u64, a2: u64,
    a3: u64, a4: u64, a5: u64,
) -> (u64, u64) {
    let ret0: u64;
    let ret1: u64;
    
    core::arch::asm!(
        "svc #0",
        in("x8") num as u64,
        inlateout("x0") a0 => ret0,
        inlateout("x1") a1 => ret1,
        in("x2") a2,
        in("x3") a3,
        in("x4") a4,
        in("x5") a5,
        // x8 is the syscall number register
        // x0-x5 are argument/return registers
        // x9-x15 are caller-saved, we don't use them
        options(nostack),
    );
    
    (ret0, ret1)
}

/// Optimized 4-argument syscall (most common case)
#[inline(always)]
unsafe fn syscall4(num: Syscall, a0: u64, a1: u64, a2: u64, a3: u64) -> u64 {
    let ret: u64;
    
    core::arch::asm!(
        "svc #0",
        in("x8") num as u64,
        inlateout("x0") a0 => ret,
        in("x1") a1,
        in("x2") a2,
        in("x3") a3,
        options(nostack),
    );
    
    ret
}

/// Optimized 2-argument syscall
#[inline(always)]
unsafe fn syscall2(num: Syscall, a0: u64, a1: u64) -> u64 {
    let ret: u64;
    
    core::arch::asm!(
        "svc #0",
        in("x8") num as u64,
        inlateout("x0") a0 => ret,
        in("x1") a1,
        options(nostack),
    );
    
    ret
}

/// Optimized 3-argument syscall  
#[inline(always)]
unsafe fn syscall3(num: Syscall, a0: u64, a1: u64, a2: u64) -> u64 {
    let ret: u64;
    
    core::arch::asm!(
        "svc #0",
        in("x8") num as u64,
        inlateout("x0") a0 => ret,
        in("x1") a1,
        in("x2") a2,
        options(nostack),
    );
    
    ret
}
```

### Kernel Entry (AArch64)

```rust
// In kernel - exception vector for EL0 synchronous exceptions
#[naked]
#[no_mangle]
unsafe extern "C" fn el0_sync_handler() {
    core::arch::asm!(
        // Save user context to kernel stack
        "sub sp, sp, #272",          // Allocate frame
        "stp x0, x1, [sp, #0]",
        "stp x2, x3, [sp, #16]",
        "stp x4, x5, [sp, #32]",
        "stp x6, x7, [sp, #48]",
        "stp x8, x9, [sp, #64]",     // x8 = syscall number
        "stp x10, x11, [sp, #80]",
        "stp x12, x13, [sp, #96]",
        "stp x14, x15, [sp, #112]",
        "stp x16, x17, [sp, #128]",
        "stp x18, x19, [sp, #144]",
        "stp x20, x21, [sp, #160]",
        "stp x22, x23, [sp, #176]",
        "stp x24, x25, [sp, #192]",
        "stp x26, x27, [sp, #208]",
        "stp x28, x29, [sp, #224]",
        "str x30, [sp, #240]",       // LR
        "mrs x10, elr_el1",
        "mrs x11, spsr_el1", 
        "stp x10, x11, [sp, #248]",  // ELR, SPSR
        
        // Call Rust handler: syscall_dispatch(frame: *mut TrapFrame)
        "mov x0, sp",
        "bl syscall_dispatch",
        
        // Return values in x0, x1 are already set by handler
        // Restore context (skip x0, x1 - they hold return values)
        "ldp x2, x3, [sp, #16]",
        "ldp x4, x5, [sp, #32]",
        "ldp x6, x7, [sp, #48]",
        "ldp x8, x9, [sp, #64]",
        "ldp x10, x11, [sp, #248]",
        "msr elr_el1, x10",
        "msr spsr_el1, x11",
        "ldp x10, x11, [sp, #80]",
        "ldp x12, x13, [sp, #96]",
        "ldp x14, x15, [sp, #112]",
        "ldp x16, x17, [sp, #128]",
        "ldp x18, x19, [sp, #144]",
        "ldp x20, x21, [sp, #160]",
        "ldp x22, x23, [sp, #176]",
        "ldp x24, x25, [sp, #192]",
        "ldp x26, x27, [sp, #208]",
        "ldp x28, x29, [sp, #224]",
        "ldr x30, [sp, #240]",
        "add sp, sp, #272",
        "eret",
        options(noreturn),
    );
}

/// Rust syscall dispatcher
#[no_mangle]
extern "C" fn syscall_dispatch(frame: &mut TrapFrame) {
    let syscall_num = frame.x8 as u8;
    let args = [frame.x0, frame.x1, frame.x2, frame.x3, frame.x4, frame.x5];
    
    let result = match Syscall::try_from(syscall_num) {
        Ok(Syscall::CapInvoke) => {
            handle_cap_invoke(
                args[0] as CapSlot,  // capability slot
                args[1] as u32,      // operation
                args[2],             // arg0
                args[3],             // arg1
            )
        }
        Ok(Syscall::CapCopy) => handle_cap_copy(args[0], args[1]),
        Ok(Syscall::CapMove) => handle_cap_move(args[0], args[1]),
        Ok(Syscall::CapDelete) => handle_cap_delete(args[0]),
        Ok(Syscall::CapDerive) => handle_cap_derive(args[0], args[1], args[2]),
        Ok(Syscall::CapRevoke) => handle_cap_revoke(args[0]),
        Ok(Syscall::UntypedRetype) => {
            handle_untyped_retype(args[0], args[1], args[2])
        }
        Ok(Syscall::BufferMap) => handle_buffer_map(args[0], args[1], args[2]),
        Ok(Syscall::BufferUnmap) => handle_buffer_unmap(args[0]),
        Ok(Syscall::DebugPrint) => handle_debug_print(args[0], args[1]),
        _ => Err(SyscallError::InvalidSyscall),
    };
    
    match result {
        Ok(val) => {
            frame.x0 = 0;    // Success
            frame.x1 = val;  // Return value
        }
        Err(e) => {
            frame.x0 = e.code();  // Error code
            frame.x1 = 0;
        }
    }
}
```

---

## Safe Rust Wrappers

### Type-Safe Capability Wrappers

```rust
use core::marker::PhantomData;

/// Capability slot index - typed for safety
#[derive(Copy, Clone, Debug, PartialEq, Eq)]
#[repr(transparent)]
pub struct Cap<T> {
    slot: u32,
    _marker: PhantomData<T>,
}

impl<T> Cap<T> {
    pub const fn new(slot: u32) -> Self {
        Self { slot, _marker: PhantomData }
    }
    
    pub const fn slot(&self) -> u32 {
        self.slot
    }
}

/// Buffer capability with permission tracking in type system
pub struct BufferCap<P: Permission> {
    cap: Cap<Buffer>,
    len: usize,
    _perm: PhantomData<P>,
}

pub trait Permission {}
pub struct ReadOnly;
pub struct ReadWrite;
impl Permission for ReadOnly {}
impl Permission for ReadWrite {}

impl<P: Permission> BufferCap<P> {
    /// Map buffer into current address space
    pub fn map(&self, addr: Option<VirtAddr>) -> Result<*const u8, Error> {
        let ret = unsafe {
            syscall4(
                Syscall::BufferMap,
                self.cap.slot as u64,
                addr.map(|a| a.as_u64()).unwrap_or(0),
                self.len as u64,
                0
            )
        };
        if ret != 0 {
            Ok(ret as *const u8)
        } else {
            Err(Error::MapFailed)
        }
    }
    
    /// Get as slice (requires mapped)
    pub unsafe fn as_slice(&self, ptr: *const u8) -> &[u8] {
        core::slice::from_raw_parts(ptr, self.len)
    }
}

impl BufferCap<ReadWrite> {
    /// Derive read-only capability (like &T from &mut T)
    pub fn derive_readonly(&self, dest_slot: u32) -> Result<BufferCap<ReadOnly>, Error> {
        let ret = unsafe {
            syscall4(
                Syscall::CapDerive,
                self.cap.slot as u64,
                dest_slot as u64,
                Rights::READ.bits() as u64,
                0
            )
        };
        if ret == 0 {
            Ok(BufferCap {
                cap: Cap::new(dest_slot),
                len: self.len,
                _perm: PhantomData,
            })
        } else {
            Err(Error::from_code(ret))
        }
    }
    
    /// Get as mutable slice (requires mapped)
    pub unsafe fn as_mut_slice(&self, ptr: *mut u8) -> &mut [u8] {
        core::slice::from_raw_parts_mut(ptr, self.len)
    }
}
```

### DomainCap Wrapper

```rust
/// Domain capability - handle to a protection domain.
/// State queries use shared DCB (no syscall), mutations use CapInvoke.
pub struct DomainCap {
    cap: Cap<Domain>,
    id: DomainId,
}

impl DomainCap {
    /// Create a new domain from untyped memory.
    /// Convenience wrapper around UntypedRetype.
    pub fn create(
        untyped: &mut UntypedCap,
        dest_slot: CapSlot,
    ) -> Result<Self, Error> {
        let ret = unsafe {
            syscall4(
                Syscall::UntypedRetype,
                untyped.cap.slot as u64,
                ObjectType::Domain as u64 | (12 << 8), // 4KB size
                dest_slot as u64,
                0
            )
        };
        
        if ret == 0 {
            // Domain ID is returned in secondary return value
            // (or we query it from the newly created DCB)
            Ok(DomainCap {
                cap: Cap::new(dest_slot),
                id: DomainId(/* ... */),
            })
        } else {
            Err(Error::from_code(ret))
        }
    }
    
    /// Get domain state from shared DCB (NO SYSCALL!)
    #[inline]
    pub fn state(&self) -> DomainState {
        let dcb = DCB.get(self.id);
        DomainState::try_from(dcb.state.load(Ordering::Acquire))
            .unwrap_or(DomainState::Inactive)
    }
    
    /// Get time used from shared DCB (NO SYSCALL!)
    #[inline]
    pub fn time_used_ns(&self) -> u64 {
        let dcb = DCB.get(self.id);
        dcb.time_used_ns.load(Ordering::Relaxed)
    }
    
    /// Get pending notifications from shared DCB (NO SYSCALL!)
    #[inline]
    pub fn pending_notifications(&self) -> u64 {
        let dcb = DCB.get(self.id);
        dcb.pending_notifications.load(Ordering::Relaxed)
    }
    
    /// Activate domain (make runnable) - requires syscall
    pub fn activate(&self) -> Result<(), Error> {
        let ret = unsafe {
            syscall3(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                DomainOp::Activate as u64,
                0
            )
        };
        Error::from_code(ret)
    }
    
    /// Grant a capability to this domain - requires syscall
    pub fn grant<T>(&self, cap: &Cap<T>, dest_slot: CapSlot) -> Result<(), Error> {
        let ret = unsafe {
            syscall4(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                DomainOp::Grant as u64,
                cap.slot() as u64,
                dest_slot as u64
            )
        };
        Error::from_code(ret)
    }
    
    /// Suspend domain - requires syscall
    pub fn suspend(&self) -> Result<(), Error> {
        let ret = unsafe {
            syscall3(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                DomainOp::Suspend as u64,
                0
            )
        };
        Error::from_code(ret)
    }
    
    /// Resume suspended domain - requires syscall
    pub fn resume(&self) -> Result<(), Error> {
        let ret = unsafe {
            syscall3(
                Syscall::CapInvoke,
                self.cap.slot as u64,
                DomainOp::Resume as u64,
                0
            )
        };
        Error::from_code(ret)
    }
}
```
