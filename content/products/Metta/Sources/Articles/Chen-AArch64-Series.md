+++
title "AArch64 series by Raymond Chen"
+++
by Raymond Chen
from [part 1](https://devblogs.microsoft.com/oldnewthing/20220726-00/?p=106898) till [part 25](https://devblogs.microsoft.com/oldnewthing/20220830-00/?p=107069)

# 1. Introduction

[July 26th, 2022](https://devblogs.microsoft.com/oldnewthing/20220726-00/?p=106898)

The 64-bit version of the ARM architecture is formally known as AArch64. It is the 64-bit version of classic 32-bit ARM, which has been retroactively renamed AArch32.

Even though the architecture formally goes by the name AArch64, many people (including Windows) call it arm64. Even more confusing, the instruction set is called A64. (The 32-bit ARM instruction sets have also been retroactively renamed: Classic ARM is now called A32, and Thumb-2 is now called T32.)

AArch64 differs from AArch32 so much that I’m going to cover it fresh rather than treating it as an extension of AArch32. That said, I will nevertheless call out notable points of difference from AArch32.

**No more Thumb mode**

AArch64 is an extension of the classic ARM instruction set, not an extension of Thumb-2. So we’re back to fixed-size 32-bit instructions (aligned on 4-byte boundaries). No more gymnastics with low registers and high registers, or using non-intuitive instructions to avoid a 32-bit encoding, or remembering to set the bottom bit on code addresses to avoid accidentally switching into classic mode.

A note for those familiar with the classic ARM instruction set: One thing that did not get carried forward was arbitrary predication. The answers to this StackOverflow question [dig into the reasons why predication was removed](https://stackoverflow.com/questions/22168992/why-are-conditionally-executed-instructions-not-present-in-later-arm-instruction). Short version: Predication is rarely used, it consumes a lot of opcode space, it doesn’t interact well with out-of-order execution, and branch prediction is almost as good.

**Data sizes**

The architectural terms for data sizes are the same as AArch32.

|Term|Size|
|---|---|
|byte|8 bits|
|halfword|16 bits|
|word|32 bits|
|doubleword|64 bits|

The processor supports both big-endian and little-endian operation. Windows uses it exclusively in little-endian mode. AArch64 lost the Aarch32 `SETEND` instruction for switching endianness from user mode. Not that Windows supported it anyway.

**Registers**

Everything has doubled. The general-purpose registers are now 64 bits wide instead of 32. And the number of such registers has doubled from 16 to 32 okay just 31. The encoding that would correspond to register 31 has been reused for other purposes. So not quite doubled.

|Register|Preserved?|Notes|
|---|---|---|
|x0|No|Parameter 1, return value|
|x1|No|Parameter 2|
|x2|No|Parameter 3|
|x3|No|Parameter 4|
|x4|No|Parameter 5|
|x5|No|Parameter 6|
|x6|No|Parameter 7|
|x7|No|Parameter 8|
|x8|No||
|x9|No||
|x10|No||
|x11|No||
|x12|No||
|x13|No||
|x14|No||
|x15|No||
|x16 (xip0)|Volatile|Intra-procedure call scratch register|
|x17 (xip1)|Volatile|Intra-procedure call scratch register|
|x18 (xpr)|read-only|TEB|
|x19|Yes||
|x20|Yes||
|x21|Yes||
|x22|Yes||
|x23|Yes||
|x24|Yes||
|x25|Yes||
|x26|Yes||
|x27|Yes||
|x28|Yes||
|x29 (fp)|Yes|frame pointer|
|x30 (lr)|No|link register|
|register “31” usually represents sp or zr, depending on instruction|   |   |

The link register is architectural; the rest are convention.

You can refer to the least significant 32 bits of each 64-bit register by changing the leading x to a w, so we have w0 through w30. If an instruction targets a w register, the result is zero-extended to fill the x register.¹

Particularly notable is that the stack pointer sp and program counter pc are no longer general-purpose registers, like they were in AArch32. The registers still exist, but they are treated as special registers rather than being encoded in the same way as the other general-purpose registers.

In AArch64, the pc special register reads as the address of the instruction being executed, rather than being four bytes ahead, as it was in AArch32. The extra +4 in AArch32 was an artifact of the internal pipelining of the original ARM and became a backward compatibility constraint even as the pipeline depth changed.

Windows requires that the stack remain 16-byte aligned, and it enables hardware enforcement of this requirement. The 32-bit subregister of sp is called wsp, although it is of no practical use. (The 64-bit register is still called sp, not xsp. Go figure.)

There is a 16-byte red zone below the stack pointer, but it’s reserved for code analysis. Intrusive profilers inject assembly language fragments into compiled code to update profiling information, and they need some space to store two registers so they can free up some registers to do their profiling work.

The xip0 and xip1 registers are volatile because they are used to assist with branch instructions that try to branch to an address that is out of range. We’ll see later that these registers are also used by function prologues and epilogues.

There is a new xzr pseudo-register (and its 32-bit alias wzr) which reads as zero, and writes are ignored. As I noted in the above table, if an instruction encodes a register number of 31, then a special behavior kicks in, typically by treating mythical register 31 as an alias for sp or zr. Generally speaking, when being used as a base address register, imaginary register 31 represents sp, but when used for arithmetic or as a destination register, it represents zr.²

In instruction descriptions, I will use these shorthands:

|Shorthand|Meaning|
|---|---|
|`Xn`|Any x# register|
|`Xn/zr`|Any x# register or xzr|
|`Xn/sp`|Any x# register or sp|
|`Wn`|Any w# register|
|`Wn/zr`|Any w# register or wzr|
|`Wn/sp`|Any w# register or wsp|
|`Rn`|Any x# or w# register|
|`Rn/zr`|Any x# register, w# register, xzr or wzr|

The floating point registers have been reorganized. They have doubled in size (to 128 bits) as well as in number, and the single-precision registers are no longer paired up.

|Register|Preserved?|Notes|
|---|---|---|
|v0|No|Parameter 1, return value|
|v1|No|Parameter 2|
|v2|No|Parameter 3|
|v3|No|Parameter 4|
|v4|No|Parameter 5|
|v5|No|Parameter 6|
|v6|No|Parameter 7|
|v7|No|Parameter 8|
|v8 through v15|Low 64 bits only|Upper 64 bits are not preserved|
|v16 through v31|No||

Each floating point register can be viewed in multiple ways. The partial registers are stored in the least significant bits of the full register.

|Name|Meaning|Notes|
|---|---|---|
|v#|SIMD vector||
|q#|128-bit value|quad precision|
|d#|64-bit value|double precision|
|s#|32-bit value|single precision|
|h#|16-bit value|half precision|
|b#|8-bit value||

The flags register is formally known as the Application Program Status Register (APSR). The flags available to user mode are the same as in AArch32:

|Mnemonic|Meaning|Notes|
|---|---|---|
|N|Negative|Set if the result is negative|
|Z|Zero|Set if the result is zero|
|C|Carry|Multiple purposes|
|V|Overflow|Signed overflow|
|Q|Saturation|Accumulated overflow|
|GE[n]|Greater than or equal to|4 flags (SIMD)|

The overflow flag records whether the most recent operation resulted in signed overflow. The saturation flag is used by multimedia instructions to accumulate whether any overflow occurred since it was last cleared. The GE flags record the result of SIMD operations. By convention, flags are not preserved across calls.

There are a number of AArch64 features that you are extremely unlikely to see in Windows code, such as tagged pointers, tagged memory, and pointer authentication, so I won’t cover them here. I also won’t cover floating point instructions or SIMD instructions.

Next time, we’ll look at some of the weird transformations that can be performed inside an instruction.

**Additional references**:

- [Code in ARM Assembly: Registers explained](https://eclecticlight.co/2021/06/16/code-in-arm-assembly-registers-explained/). An analogous series looking at AArch64 from the Apple point of view rather than Windows.
- [Writing ARM64 Code for Apple Platforms](https://developer.apple.com/documentation/xcode/writing-arm64-code-for-apple-platforms): The Apple ABI specification for AArch64.

¹ The Windows debugger isn’t quite sure which name to use for these registers. The disassembler calls the registers xip0, xip1, and xpr, but the expression evaluator doesn’t understand those names; you have to call them `@x16`, `@x17`, and `@x18`. On the other hand, the expression evaluator does understand `@fp` and `@lr` and refuses to acknowledge the existence of the names `@x29` and `@x30`. Furthermore, the expression evaluator doesn’t understand any of the w aliases.

² AArch64’s register 31 is similar to PowerPC’s register 0, which [changes meaning depending on the instruction](https://devblogs.microsoft.com/oldnewthing/20180808-00/?p=99445). In PowerPC assembly, it was on you to keep track of which encodings treat register 0 as a value register, and which treat it as a zero register. At least AArch64 expresses the two cases differently: If an encoding uses pseudo-register 31 to mean sp, then you really must write sp. If you write xzr, you get an error.

PowerPC on the other hand would happily let you specify r0 even if the instruction treats it as zero. Which was one of the jokes from the [short-lived parody twitter account](https://twitter.com/ppcinstructions) that mocked PowerPC.

# 2. Extended register operations

[July 27th, 2022](https://devblogs.microsoft.com/oldnewthing/20220727-00/?p=106907)

There are a number of places where the instruction set permits the value in a register to be transformed before it is used. The set of valid transforms vary from instruction to instruction, but they share a common syntax.

| |Operand|Meaning|   |   |
|---|---|---|---|---|
|Shifted|`Rn/zr, LSL #n`|Logical shift left.|   |   |
|Shifted|`Rn/zr, LSR #n`|Logical (unsigned) shift right.|   |   |
|Shifted|`Rn/zr, ASR #n`|Arithmetic (signed) shift right.|   |   |
|Extended|`Wn/sp, UXTB #n`|Unsigned|extend low byte|shifted left.|
|Extended|`Wn/sp, UXTH #n`|Unsigned|extend low halfword|shifted left.|
|Extended|`Wn/sp, UXTW #n`|Unsigned|extend low word|shifted left.|
|Extended|`Xn/sp, UXTX #n`|Unsigned|extend low doubleword|shifted left.|
|Extended|`Wn/sp, SXTB #n`|Signed|extend low byte|shifted left.|
|Extended|`Wn/sp, SXTH #n`|Signed|extend low halfword|shifted left.|
|Extended|`Wn/sp, SXTW #n`|Signed|extend low word|shifted left.|
|Extended|`Xn/sp, SXTX #n`|Signed|extend low doubleword|shifted left.|

The `LSL`, `LSR`, and `ASR` transformations are formally known as _shifted registers_. They take a value in a register and shift it.

The extend+shift transformations are formally known as _extended registers_. They extract a subset of the source register, extend it either as a signed or unsigned value to the full operand size, and then shift the extended result.

Shifting the zero register isn’t particular useful since you still get zero, but the instruction encoding lets you do it. Similarly, there is no practical difference between `UXTX` and `SXTX` (unsigned and signed extension of the low doubleword of a 64-bit register) since the low doubleword of a 64-bit register is _the whole register_.

For extended registers, the assembler lets you omit the shift amount, in which case it defaults to zero. The shift amount is not optional for the shifted registers.

Before you get all excited about the possibilities, know that not all instructions support all of these transformations, and for the ones that they do, the shift amounts are limited. We’ll look at the restrictions as they arise. For now, I just wanted to introduce the concepts.

As a convenience, if you are using an instruction that accepts only extended registers, but you want to use a `LSL`, you can write `LSL #n`, and the assembler will autoconvert it to `UXTW #n` or `UXTX #n`, depending on the operand size.

Next time, we’ll start putting these transforms to use when we look at addressing modes.

# 3. Addressing modes

[July 28th, 2022](https://devblogs.microsoft.com/oldnewthing/20220728-00/?p=106912)

Every addressing mode on AArch64 begins with a base register, which can be any numbered register or sp. On top of that, you can add various sprinkles.

In the discussion, the term size refers to the size of the data being transferred, and sizeshift is the base-2 logarithm of that size:

|Operand|size|sizeshift|
|---|---|---|
|byte|1|0|
|halfword|2|1|
|word|4|2|
|doubleword|8|3|

For illustration purposes, I’ll use the `LDR` instruction, which loads a register.

**Register indirect with offset**

    ldr     x0, [Xn/sp, #imm]
    ldr     x0, [Xn/sp]         ; #0 is implied if omitted

This loads a value from the address calculated by adding the immediate to the value in the Xn register or sp.

The immediate can be a signed integer offset in the range −256 to +255, or an unsigned multiple of the operand size up to 4095 × size.

|Size|Signed reach|Unsigned reach|
|---|---|---|
|byte|−256 to +255|0 to  4095|
|halfword|0 to  8190|
|word|0 to 16380|
|doubleword|0 to 32760|

**Register indirect with pre-increment**

Putting an exclamation point after the close-bracket means that the calculated effective address is written back to the base register.

    ; load from (Xn/sp + imm)
    ; then set Xn/sp = Xn/sp + imm
    ldr     x0, [Xn/sp, #imm]!

**Register indirect with post-increment**

Putting the immediate offset outside the close-bracket means that the base register is adjusted _after_ the memory is read.

    ; load from Xn/sp
    ; then set Xn/sp = Xn/sp + imm
    ldr     x0, [Xn/sp], #imm

**PC-relative with offset**

    ldr     x0, [pc, #imm]

The PC-relative addressing mode reads memory from a position given as a signed offset from the current instruction. The offset must be a multiple of 4, and the reach is ±1MB.

This instruction is typically used to load large constants from memory, and the disassembler does the math for you and decodes it as

    ldr     x0, =imm

by calculating the effective address and fetching the value from that location.

The assembler typically generates literals into the code segment between subroutines, and the large reach of this instruction means that the need to dump literals prematurely is largely a thing of the past. (By comparison, AArch32’s PC-relative addressing mode had a reach of only ±4KB, so it was not uncommon to dump literals in the middle of a function.)

**Register indirect with index**

    ldr     x0, [Xn/sp, Rn/zr, extend]

This addressing mode takes the Rn/zr, transforms it according to the extended register operation _extend_, and adds the result to the Xn/sp register to form the final address.

For memory access, the following extended register operations are available:

- `UXTW`
- `UXTX` (aka `LSL`)
- `SXTW`
- `SXTX`

The only acceptable shifts are zero and sizeshift. This means that the index register can be treated either as a byte offset or as an element index, where the element is the size of the operand. For example, if you are loading a halfword, then the index register is either a byte offset of a halfword index.

Writing out all the possibilities produces these possible extended registers:

|Extended|Effective address|Index format|   |   |
|---|---|---|---|---|
|`[a, b, UXTW #0]`  <br>`[a, b, UXTW]`|`a + (uint32_t)b`|32-bit|unsigned|byte offset.|
|`[a, b, UXTW #sizeshift]`|`a + (uint32_t)b * size`|32-bit|unsigned|element offset.|
|`[a, b, SXTW #0]`  <br>`[a, b, SXTW]`|`a +  (int32_t)b`|32-bit|signed|byte offset.|
|`[a, b, SXTW #sizeshift]`|`a +  (int32_t)b * size`|32-bit|signed|element offset.|
|`[a, b, UXTX #0]`  <br>`[a, b, UXTX]`  <br>`[a, b, LSL #0]`  <br>`[a, b]`|`a + (uint64_t)b`|64-bit|unsigned|byte offset.|
|`[a, b, UXTX #sizeshift]`  <br>`[a, b, LSL #sizeshift]`|`a + (uint64_t)b * size`|64-bit|unsigned|element offset.|
|`[a, b, SXTX #0]`|`a +  (int64_t)b`|64-bit|signed|byte offset.|
|`[a, b, SXTX #sizeshift]`|`a +  (int64_t)b * size`|64-bit|signed|element offset.|

If no extended operation is provided, it defaults to `UXTX #0`, which means “use the whole register, no shift.”

There is no pre-increment or post-increment option for the indexed addressing modes.

Okay, so those are the addressing modes. Quite a lot to choose from. Next time, we’ll start doing arithmetic.

# 4. Addition and subtraction

[July 29th, 2022](https://devblogs.microsoft.com/oldnewthing/20220729-00/?p=106915)

Most of the binary operation instructions are of the form

    op      x, y, z         x = y op z

They take two source operands, combine them according to some operation, and put the result in the destination register.

Similarly, most of the unary operation instructions look like

    op      x, y            ; x = op y

The destination is typically a numbered register or sp, and can be a 64-bit register or a 32-bit subregister. If you use a 32-bit subregister, then the result is zero-extended to a 64-bit value.

Okay, let’s start with addition:

    add     Rd/sp, Rn/sp, #imm12
    add     Rd/sp, Rn/sp, #imm12, LSL #12

    add     Rd/zr, Rn/zr, Rm/zr, LSL #n
    add     Rd/zr, Rn/zr, Rm/zr, LSR #n
    add     Rd/zr, Rn/zr, Rm/zr, ASR #n

    add     Rd/sp, Rn/sp, Rm/zr, UXTB #n    ; 0 ≤ n ≤ 4
    add     Rd/sp, Rn/sp, Rm/zr, UXTH #n    ; 0 ≤ n ≤ 4
    add     Rd/sp, Rn/sp, Rm/zr, UXTW #n    ; 0 ≤ n ≤ 4
    add     Rd/sp, Rn/sp, Rm/zr, UXTX #n    ; 0 ≤ n ≤ 4
    add     Rd/sp, Rn/sp, Rm/zr, SXTB #n    ; 0 ≤ n ≤ 4
    add     Rd/sp, Rn/sp, Rm/zr, SXTH #n    ; 0 ≤ n ≤ 4
    add     Rd/sp, Rn/sp, Rm/zr, SXTW #n    ; 0 ≤ n ≤ 4
    add     Rd/sp, Rn/sp, Rm/zr, SXTX #n    ; 0 ≤ n ≤ 4

To ask for flags to be set based on the result, apply an `S` suffix to the opcode, producing `ADDS`.

Note that some of these encodings permit the operand to be `sp`, but others allow `zr`.

The first two versions add an immediate. It is either a 12-bit unsigned immediate (0 ≤ n ≤ 4095) or a 12-bit unsigned immediate shifted left by 12. This means that you can express constants of the form `0x00000XXX` and `0x00XXX000`. The disassembler does the `LSL #12` for you, so you won’t actually see the `#imm12, LSL #12` version disassembled as such. Instead, you’ll see the shifted constant:

    add     x0, x1, #0x123000   ; encoded as #0x123, LSL #12

The next block of variants adds a shifted register. You are allowed to shift doublewords by up to 63 positions and words up to 31 positions. You don’t need any larger shifts, because unsigned shifting by an amount greater than or equal to the operand bit size just gives you zero, so you should just have used `zr`. And signed shifting right by an amount greater than or equal to the operand size is the same as shifting right by one less than the operand bit size.

The last block lets you use the extended registers. You can use all of the extended forms, and the shift amount can be up to four positions. These extended registers with shifts are convenient for calculating array offsets:

    ; x0 = x1 + (int32_t)x2 * 16
    add     x0, x1, x2, SXTW #4

In this case, x1 is the base of an array where each element is of size 16, and x2 is a 32-bit signed array index, and we calculate the address of the element into x0.

- $ The ARM uses true carry. This means that for subtraction, the carry is clear when a borrow occurs, and subtract with carry subtracts an additional unit if inbound carry is clear.

The subtraction instruction has the same available variants as the addition instructions.

    ; calculate x = y - z
    sub     x, y, z     ; same options as add

    ; calculate x = y - z, set flags
    subs    x, y, z     ; same options as adds

Adding and subtracting with carry have only one encoding option.

    ; Rd = Rn + Rm + carry
    adc     Rd/zr, Rn/zr, Rm/zr

    ; Rd = Rn + Rm + carry, set flags
    adcs    Rd/zr, Rn/zr, Rm/zr

    ; Rd = Rn - Rm - !carry
    sbc     Rd/zr, Rn/zr, Rm/zr

    ; Rd = Rn - Rm - !carry, set flags
    sbcs    Rd/zr, Rn/zr, Rm/zr

From the addition and subtraction instructions, we can construct these pseudo-instructions, taking advantage of literal zeros and the hard-coded zero register: Reads from the zero register produce zero, and writes to the zero register are discarded.

    ; move register to/from sp
    mov     sp, Rn              ; add sp, Rn, #0
    mov     Rn, sp              ; add Rn, sp, #0

    ; move constant to register
    mov     Rn, #imm12          ; add Rn, zr, #imm12
    mov     Rn, #imm12, LSL #12 ; add Rn, zr, #imm12, LSL #12

Adding zero gives you the ability to move between sp and the general-purpose registers. And adding an immediate to the zero register loads a constant. We’ll see later that other register-to-register moves are encoded with a different pseudo-instruction, and there are plenty of options for loading constants beyond just this one.

The use of true carry permits the following group of pseudo-instructions for adding or subtracting negative numbers:

    add     a, b, #-n           ; sub  a, b, #n
    adds    a, b, #-n           ; subs a, b, #n

    sub     a, b, #-n           ; add  a, b, #n
    subs    a, b, #-n           ; adds a, b, #n

The immediate operand to the `ADD` and `SUB` instruction families is treated as unsigned, but you can switch to the opposite instruction to get negative values (provided n ≠ 0). Note that this works due to ARM’s use of true carry. (If ARM had used borrow, then this conversion would set the carry bit incorrectly.)

    cmp     x, y                ; subs zr, x, y
    cmn     x, y                ; adds zr, x, y

The compare and compare negative instructions are just subtraction and addition that set flags and throw away the result. Beware of [the lie hiding inside the CMN instruction](https://devblogs.microsoft.com/oldnewthing/20210607-00/?p=105288 "The ARM processor (Thumb-2), part 6: The lie hiding inside the CMN instruction").

    ; negate (possibly setting flags)
    neg     x, y, shift         ; sub  x, zr, y, shift
    negs    x, y, shift         ; subs x, zr, y, shift

    ; negate with carry (possibly setting flags)
    ngc     x, y, shift         ; sbc  x, zr, y, shift
    ngcs    x, y, shift         ; sbcs x, zr, y, shift

Subtracting from zero gives you the ability to negate a value. Note that these pseudo-instructions are available only with shifted registers because the corresponding subtraction instructions support zr as the first input only when the second input is a shifted register. (Of course, you can shift by #0 if you didn’t really want to shift the second input.)

That turned out to be a lot to say about addition and subtraction. Next time, we’ll look at the fancier arithmetic operations: Multiplication and division.

# 5: Multiplication and division

[August 1st, 2022](https://devblogs.microsoft.com/oldnewthing/20220801-00/?p=106922)

There are a lot of ways of multiplying two values. The most basic way is to multiply two registers of the same size, producing a result of the same size.

    ; multiply and add
    ; Rd = Ra + (Rn × Rm)
    madd    Rd/zr, Rn/zr, Rm/zr, Ra/zr

    ; multiply and subtract
    ; Rd = Ra - (Rn × Rm)
    msub    Rd/zr, Rn/zr, Rm/zr, Ra/zr

The product is then added to or subtracted from a third register.

You get some pseudo-instructions if you hard-code the third input operand to zero.

    ; multiply
    mul     a, b, c                         ; madd a, b, c, zr

    ; multiply and negate
    mneg    a, b, c                         ; msub a, b, c, zr

The next fancier way of multiplying two registers is to multiply two 32-bit registers and get a 64-bit result.

    ; unsigned multiply and add long
    ; Xd = Xa + (Wn × Wm), unsigned multiply
    umaddl  Xd/zr, Wn/zr, Wm/zr, Xa/zr

    ; unsigned multiply and subtract long
    ; Xd = Xa - (Wn × Wm), unsigned multiply
    umsubl  Xd/zr, Wn/zr, Wm/zr, Xa/zr

    ; signed multiply and add long
    ; Xd = Xa + (Wn × Wm), signed multiply
    smaddl  Xd/zr, Wn/zr, Wm/zr, Xa/zr

    ; signed multiply and subtract long
    ; Xd = Xa - (Wn × Wm), signed multiply
    smsubl  Xd/zr, Wn/zr, Wm/zr, Xa/zr

Again, the result of the multiplication is added to or subtracted from an accumulator. The naming of this opcode is a little confusing, because the word _long_ in the opcode talks about the multiplication, not the addition or subtraction. The multiplication is 32 × 32 → 64, and the result is then accumulated as a 64-bit value.

You can probably guess what the pseudo-instructions are. Just hard-code the zero register as the accumulator.

    ; unsigned multiply long
    umull   a, b, c                     ; umaddl a, b, c, zr

    ; unsigned multiply and negate long
    umnegl  a, b, c                     ; umsubl a, b, c, zr

    ; signed multiply long
    smull   a, b, c                     ; smaddl a, b, c, zr

    ; signed multiply and negate long
    smnegl  a, b, c                     ; smsubl a, b, c, zr

The last multiplication instruction gives you the missing piece of the 64 × 64 → 128 multiply.

    ; unsigned multiply high
    ; Xd = (Xn × Xm) >> 64, unsigned multiply
    umulh   Xd/zr, Xn/zr, Xm/zr

    ; signed multiply high
    ; Xd = (Xn × Xm) >> 64, signed multiply
    smulh   Xd/zr, Xn/zr, Xm/zr

These give you the upper 64 bits of a 64 × 64 → 128 multiply. If you want the full 128 bits, you combine it with the corresponding 64 × 64 → 64 multiply to get the lower 64 bits.

    ; unsigned 64 × 64 → 128
    ; r1:r0 = r2 × r3
    mul     r0, r2, r3
    umulh   r1, r2, r3

    ; signed 64 × 64 → 128
    ; r1:r0 = r2 × r3
    mul     r0, r2, r3
    smulh   r1, r2, r3

- ! Don’t be fooled by the lack of symmetry: Even though there is a `UMULL` instruction, it is not the counterpart to `UMULH`, and `SMULL` instruction is not the counterpart to `SMULH`!

Whereas there are a large variety of ways to multiple two registers, there are only two ways to divide them.

    ; unsigned divide
    ; Rd = Rn ÷ Rm, unsigned divide, round toward zero
    udiv    Rd/zr, Rn/zr, Rm/zr

    ; signed divide
    ; Rd = Rn ÷ Rm, signed divide, round toward zero
    sdiv    Rd/zr, Rn/zr, Rm/zr

- ! If you try to divide by zero, there is no exception. The result is just zero. If you want to trap division by zero, you’ll have to test for a zero denominator explicitly.

- ! There is also no exception for dividing the most negative integer by −1. You just get the most negative integer back.

- ! None of the multiplication or division operations set flags.

There is no instruction for calculating the remainder. You can do that manually by calculating r = n − (n ÷ d) × d. This can be done by following up the division with an `msub`:

    ; unsigned remainder after division
    udiv    Rq, Rn, Rm          ; Rq = Rn ÷ Rm
    msub    Rr, Rq, Rm, Rn      ; Rr = Rn - Rq × Rm
                                ;    = Rn - (Rn ÷ Rm) × Rm

    ; signed remainder after division
    sdiv    Rq, Rn, Rm          ; Rq = Rn ÷ Rm
    msub    Rr, Rq, Rm, Rn      ; Rr = Rn - Rq × Rm
                                ;    = Rn - (Rn ÷ Rm) × Rm

Next time, we’ll look at the logical operations and their extremely weird immediates.

# 6: Bitwise operations

[August 2nd, 2022](https://devblogs.microsoft.com/oldnewthing/20220802-00/?p=106927)

Bitwise logical operations are not normally particularly exciting, but for AArch64, they get exciting not so much for the operations themselves but for the immediates they can encode.

Let’s get the boring part out of the way.

    ; bitwise and with immediate
    ; Rd = Rn & imm
    and     Rd/sp, Rn/zr, #imm

    ; bitwise and with shifted register
    ; Rd = Rn & (Rm with shift)
    and     Rd/zr, Rn/zr, Rm/zr, shift

    ; bitwise and with immediate, set flags
    ; Rd = Rn & #imm, set flags
    ands    Rd/zr, Rn/zr, #imm

    ; bitwise and with shifted register, set flags
    ; Rd = Rn & (Rm with shift), set flags
    ands    Rd/zr, Rn/zr, Rm/zr, shift

    ; bitwise clear
    ; Rd = Rn & ~(Rm with shift)
    bic     Rd/zr, Rn/zr, Rm/zr, shift

    ; bitwise clear, set flags
    ; Rd = Rn & ~(Rm with shift), set flags
    bics    Rd/zr, Rn/zr, Rm/zr, shift

    ; bitwise or with immediate
    ; Rd = Rn | imm
    orr     Rd/sp, Rn/zr, #imm

    ; bitwise or with shifted register
    ; Rd = Rn | (Rm with shift)
    orr     Rd/zr, Rn/zr, Rm/zr, shift

    ; bitwise or not with shifted register
    ; Rd = Rn | ~(Rm with shift)
    orn     Rd/zr, Rn/zr, Rm/zr, shift

    ; bitwise exclusive or with immediate
    ; Rd = Rn ^ imm
    eor     Rd/sp, Rn/zr, #imm

    ; bitwise exclusive or with shifted register
    ; Rd = Rn ^ (Rm with shift)
    eor     Rd/zr, Rn/zr, Rm/zr, shift

    ; bitwise exclusive or not with shifted register¹
    ; Rd = Rn ^ ~(Rm with shift)
    eon     Rd/zr, Rn/zr, Rm/zr, shift

There are a lot of combinations here. Let’s put them in a table.

|Instruction|Immediate|   |Shifted register|   |
|---|---|---|---|---|
|to Rd/sp  <br>no flags|to Rd/zr  <br>with flags|to Rd/zr  <br>no flags|to Rd/zr  <br>with flags|
|`AND`|•|•|•|•|
|`BIC`|||•|•|
|`ORR`|•||•||
|`ORN`|||•||
|`EOR`|•||•||
|`EON`|||•||

For the instructions that set flags, the N and Z flags represent the result of the operation, and the C and V flags are cleared.²

Stare at this table a bit and you start to see patterns.

All of the bitwise operations support a shifted register, which could be a `LSL #0` to mean “no shift”. The operations that do not complement the second input operand support an immediate. (There’s no need to support an immediate for the complement versions, because you can just complement the immediate.) And the `AND`-like operations are the only ones which support flags. We’ll see workarounds for the lack of flags support in the other bitwise operations when we get to control transfer.

With these instructions, we can create some pseudo-instructions:³

    tst     Rn/zr, #imm             ; ands zr, Rn/zr, #imm
    tst     Rn/zr, Rm/zr, shift     ; ands zr, Rn/zr, Rm/zr, shift

    mov     Rd, #imm                ; orr  Rd, zr, #imm
    mov     Rd, Rn/zr, shift        ; orr  Rd, zr, Rn/zr, shift

    mvn     Rd, Rn/zr, shift        ; orn  Rd, zr, Rn/zr, shift

The `TST` pseudo-instruction performs a bitwise _and_ of its arguments and sets flags, but discards the result. It’s common to use a power-of-two immediate here, to test a specific bit.

The `MOV` instruction set a register equal to the value of another register or a supported immediate.

The `MVN` instruction sets a register to the bitwise inverse of another register.

Okay, so about those immediates.

The bitwise operations encode the immediates in a very strange way. If that’s the sort of thing that interests you, I encourage you to read [Dominik Inführ’s explanation of how they are formed](https://dinfuehr.github.io/blog/encoding-of-immediate-values-on-aarch64/) for the gory details.

The short version is that the immediate can encode

- a 2-bit pattern repeated 32 times,
- a 4-bit pattern repeated 16 times,
- an 8-bit pattern repeated 8 times,
- a 16-bit pattern repeated 4 times,
- a 32-bit pattern repeated 2 times, or
- a 64-bit pattern repeated 1 time.

The pattern consists of a bunch of right-justified 1’s, with leading bits filled with 0’s.

Finally, after concatenating the copies of the pattern, you can rotate the whole thing to the right by any amount.

For example, single bits are expressible in this format, because you can ask for a 64-bit pattern consisting of a single rightmost set bit, and then rotate that single bit into the position you like.

Conversely, all bits set except one can be generated by asking for a 64-bit pattern consisting of 63 rightmost set bits (a single clear bit in position 63), and then rotate that 0 bit into the position you like.

Interestingly, you cannot generate all ones or all zeros with this pattern. Fortunately, you don’t need to. You can use zr for zero and the complement instruction with zr for ones. And operations with all ones or all zeroes can often be simplified to another instruction anyway, often avoiding a register dependency.

|Missing instruction|Replacement|Note|
|---|---|---|
|`and Rd, Rn, #0`|`mov Rd, #0`|AND with zero is zero|
|`and Rd, Rn, #-1`|`mov Rd, Rn`|AND with -1 is unchanged|
|`orr Rd, Rn, #0`|`mov Rd, Rn`|OR with zero is unchanged|
|`orr Rd, Rn, #-1`|`orn Rd, zr, zr`|OR with -1 is -1|
|`eor Rd, Rn, #0`|`mov Rd, Rn`|EOR with zero is unchanged|
|`eor Rd, Rn, #-1`|`orn Rd, zr, Rn`|EOR with -1 is bitwise negation|

Okay, so that’s it for the bitwise logical operations. Next time, we’ll look at bit shifting.

¹ The `EON` instruction is new for AArch64. AArch32 does not have this opcode.

² AArch32 left C and V unchanged. My guess is that AArch64 forces both bits clear in order to avoid partial flags updates, which creates unintended dependencies among instructions.

³ AArch64 lost the `TEQ` instruction from AArch32, which I noted was [of limited utility](https://devblogs.microsoft.com/oldnewthing/20210608-00/?p=105290).

# 7: Bitfield manipulation

[August 3rd, 2022](https://devblogs.microsoft.com/oldnewthing/20220803-00/?p=106941)

Recall that the PowerPC had [the magical `rlwinm` instruction which was the Swiss army knife of bit operations](https://devblogs.microsoft.com/oldnewthing/20180810-00/?p=99465). Well, AArch64 has its own all-purpose instruction, known as `UBFM`, which stands for _unsigned bitfield move_.

    ; unsigned bitfield move
    ;
    ; if immr ≤ imms:
    ;   take bits immr through imms and rotate right by immr
    ;
    ; if immr > imms:
    ;   take imms+1 low bits and rotate right by immr

    ubfm    Rd/zr, Rn/zr, #immr, #imms

This instruction hurts my brain. Although the description of the instruction appears to be two unrelated cases, they are handled by the same complex formula internally. It’s just that the formula produces different results depending on which case you’re in. The complex formula is the same one that is used to generate immediates for logical operations, so I’ll give the processor designers credit for the clever way they reduced transistor count.

Fortunately, you never see this instruction in the wild. The two cases are split into separate pseudo-instructions, which re-express the immr and imms values in a more intuitive way.

    ; unsigned bitfield extract
    ; (used when immr ≤ imms)
    ; extract w bits starting at position lsb
    ubfx    Rd/zr, Rn/zr, #lsb, #w

The `UBFX` instruction handles the case of `UBFM` where immr ≤ imms and reinterprets it as a bitfield extraction:

![raymond_chen_part7_ubfx](../../image/raymond_chen_part7_ubfx.png)

Since immr ≤ imms, the right-rotation by immr is the same as a right-shift by immr.

And then we have the other case, where immr > imms:

    ; unsigned bitfield insert into zeroes
    ; (used when immr > imms)
    ; extract low-order w bits and shift left by lsb
    ubfiz   Rd/zr, Rn/zr, #lsb, #w

The `UBFIZ` instruction reinterprets the `UBFM` as a bitfield insertion, and reinterprets the right-rotation as a left-shift. This reinterpretation is valid because immr > imms, so we are always rotating more bits than we extracted.

![raymond_chen_part7_ubfiz](../../image/raymond_chen_part7_ubfiz.png)


There is also a signed version of this instruction:

    ; signed bitfield move
    ;
    ; if immr ≤ imms:
    ;   take bits immr through imms and rotate right by immr
    ;   sign-fill upper bits
    ;
    ; if immr > imms:
    ;   take imms+1 low bits and rotate right by immr
    ;   sign-fill upper bits

    sbfm    Rd/zr, Rn/zr, #immr #imms

This behaves the same as the unsigned version, except that the upper bits are filled with the sign bit of the bitfield. Like `UBFM`, the `SBFM` instruction is also never seen in the wild; it is always replaced by a pseudo-instruction.

    ; signed bitfield extract
    ; (used when immr ≤ imms)
    ; extract w bits starting at position lsb
    ; sign-fill upper bits
    sbfx    Rd/zr, Rn/zr, #lsb, #w

    ; signed bitfield insert into zeroes
    ; (used when immr > imms)
    ; extract low-order w bits and shift left by lsb
    ; sign-fill upper bits
    sbfiz   Rd/zr, Rn/zr, #lsb, #w

Here is the operation of `SBFX` in pictures:

![raymond_chen_part7_sbfx](../../image/raymond_chen_part7_sbfx.png)


And here is `SBFIZ`:

![raymond_chen_part7_sbfiz](../../image/raymond_chen_part7_sbfiz.png)

Note that in the case of `SBFIZ`, the lower bits are still zero-filled.

The last bitfield opcode is `BFM`, which follows the same pattern, but just combines the results differently:

    ; bitfield move
    ;
    ; if immr ≤ imms:
    ;   take bits immr through imms and rotate right by immr
    ;   merge with existing bits in destination
    ;
    ; if immr > imms:
    ;   take imms+1 low bits and rotate right by immr
    ;   merge with existing bits in destination

    bfm     Rd/zr, Rn/zr, #immr #imms

Again, you will never see this instruction in the wild because it always disassembles as a pseudo-instruction:

    ; bitfield extract and insert low
    ; (used when immr ≤ imms)
    ; replace bottom w bits in destination
    ; with w bits of source starting at lsb
    ;
    ; Rd[w-1:0] = Rn[lsb+w-1:lsb]
    ;
    bfxil   Rd/zr, Rn/zr, #lsb, #w

The `BFXIL` instruction is like the `UBFX` and `SBFX` instructions, but instead of filling the unused bits with zero or sign bits, the original bits of the destination are preserved.

![raymond_chen_part7_bfxil](../../image/raymond_chen_part7_bfxil.png)

    ; bitfield insert
    ; (used when immr > imms)
    ; replace w bits in destination starting at lsb
    ; with low w bits of source
    ;
    ; Rd[lsb+w-1:lsb] = Rn[w-1:0]
    ;
    bfi     Rd/zr, Rn/zr, #lsb, #w

The `BFI` instruction is like the `UBFIZ` and `SBFIZ` instructions, but instead of filling the unused bits with zero or sign bits, the original bits of the destination are preserved.

![raymond_chen_part7_bfi](../../image/raymond_chen_part7_bfi.png)

    ; bitfield clear
    ; replace w bits in destination starting at lsb
    ; with zero
    ;
    ; Rd[lsb+w-1:lsb] = 0
    ;
    bfc     Rd/zr, #lsb, #w     ; bfi Rd/zr, zr, #lsb, #w

The `BFC` instruction just inserts zeroes.

![raymond_chen_part7_bfc](../../image/raymond_chen_part7_bfc.png)

The last instruction in the bitfield manipulation category is word/doubleword extraction.

    ; extract a register from a pair of registers
    ;
    ; Wd = ((Wn << 32) | Wm)[lsb+31:lsb]
    ; Xd = ((Xn << 64) | Xm)[lsb+63:lsb]
    ;
    extr    Rd/zr, Rn/zr, Rm/zr, #lsb

The _extract register_ instruction treats its inputs as a register pair and extracts a register-sized stretch of bits from them. This can be used to synthesize multiword shifts.

![raymond_chen_part7_extr](../../image/raymond_chen_part7_extr.png)

Note that the two input registers are concatenated in big-endian order.

It turns out that a lot of other operations can be reinterpreted as bitfield extractions. We’ll look at some of them next time.

**Bonus chatter**: AArch32 also had instructions `bfi`, `bfc`, `ubfx`, and `sbfx`, but each was treated as a unique instruction. AArch64 generalizes them to cover additional scenarios, leaving the classic instructions as special cases of the generalized instructions.

# 8: Bit shifting and rotation

[August 4th, 2022](https://devblogs.microsoft.com/oldnewthing/20220804-00/?p=106945)

Bit shifting and rotation instructions on AArch64 fall into two general categories: Hard-coded shift amounts and variable shifts.

The hard-coded shifts are done by repurposing the versatile [bitfield manipulation instructions](https://devblogs.microsoft.com/oldnewthing/20220803-00/?p=106941 "The AArch64 processor (aka arm64), part 7: Bitfield manipulation").

    ; logical shift left by fixed amount
    ; ubfiz Rd, Rn, #(size-shift), #shift
    lsl     Rd/zr, Rn/zr, #shift

    ; logical shift right by fixed amount
    ; ubfx  Rd, Rn, #(size-shift), #shift
    lsr     Rd/zr, Rn/zr, #shift

    ; arithmetic shift right by fixed amount
    ; sbfx  Rd, Rn, #(size-shift), #shift
    asr     Rd/zr, Rn/zr, #shift

Left shifting is done by doing a bit insertion of the surviving bits into the upper bits of the destination. It’s the special case where the number of bits is exactly equal to the register size minus the shift amount.

![raymond_chen_part8_lsl](../../image/raymond_chen_part8_lsl.png)

Right shifting is the same thing, but using the unsigned bitfield extract instruction to go in the opposite direction:

![raymond_chen_part8_lsr](../../image/raymond_chen_part8_lsr.png)

And arithmetic right shifting uses the signed bitfield extract in order to get sign-extension behavior.

![raymond_chen_part8_asr](../../image/raymond_chen_part8_asr.png)

Rotation can be synthesized from double-register extraction by using the rotation source as both of the source registers for extraction.

    ; rotate right by fixed amount
    ; extr  Rd, Rs, Rs, #shift
    ror     Rd/zr, Rs/zr, #shift

![raymond_chen_part8_ror](../../image/raymond_chen_part8_ror.png)

Note that there is no “rotate with carry” instruction. The AArch32 `rrx` instruction does not exist in AArch64.¹ It would have been handy for [finding the average of two unsigned integers without overflow](https://devblogs.microsoft.com/oldnewthing/20220207-00/?p=106223).

The variable shifts have their own dedicated instructions.

    ; logical shift left variable
    ; Wd = Wn << (Wm & 31)
    ; Xd = Xn << (Xm & 63)
    lslv    Rd/zr, Rn/zr, Rm/zr

    ; logical shift right variable
    ; Wd = Wn >> (Wm & 31), unsigned shift
    ; Xd = Xn >> (Xm & 63), unsigned shift
    lsrv    Rd/zr, Rn/zr, Rm/zr

    ; arithmetic shift right variable
    ; Wd = Wn >> (Wm & 31), signed shift
    ; Xd = Xn >> (Xm & 63), signed shift
    asrv    Rd/zr, Rn/zr, Rm/zr

    ; rotate right variable
    ; Rd = Rn rotated right by Rm positions
    rorv    Rd/zr, Rn/zr, Rm/zr

Note that the shift amount is taken modulo the bit size of the operand. (This doesn’t really matter for `RORV` since rotating by the operand bit size has no effect.)

The pseudo-instructions `LSL`, `LSR`, `ASR`, and `ROR` accept a register as the second input operand and convert it to the corresponding `V` instruction. This means that when writing assembly, you can just write `LSL` and let the assembler figure out which real opcode it corresponds to.

There are no `S` variants to the bit shifting instructions. They never update flags, unlike AArch32, which updated the carry with the last bit shifted out. If you want to know what bit got shifted out, you’ll have to calculate it yourself, say by shifting the same value again, but by one less position, and then inspecting the top/bottom bit (depending on the shift direction).

I have my guesses as to why the designers removed the flags behavior from these instructions: First, it removes a partial register update (flags), which creates a usually-unwanted dependency on the previous flags. Second, no major programming language gives you access to the bit that was shifted out, so it wasn’t used in practice anyway.

**Exercise**: Suppose there was no double-register extraction instruction or variable rotation instruction. Synthesize fixed and variable rotation from other instructions. (Answer below.)

**Bonus chatter**: In AArch32, the bottom 8 bits of the shift-count register were used. But in AArch64, only the bottom 5 (for 32-bit operands) or 6 (for 64-bit operands) bits are used.

**Answer to exercise**: You can synthesize a fixed rotation from a shift and a bitfield insertion.

    ; rotate r1 left by #imm, producing r0
                                        ; r1 = ABCDEFGH
    lsl     r0, r1, #imm                ; r0 = EFGH0000
    bfxil   r0, r1, #(size-imm), #imm   ; r0 = EFGHABCD

A variable rotation can be synthesized from a pair of shifts.

    ; rotate r1 left by r2, producing r0
    ; (destroys r2)
                                        ; r1 = ABCDEFGH
    lslv    r0, r1, r2                  ; r0 = EFGH0000
    mvn     r2, r2                      ; r2 = leftover bits
    lsrv    r2, r1, r2                  ; r2 = 0000ABCD
    orr     r0, r0, r2                  ; r0 = EFGHABCD

¹ Although it doesn’t explicitly have a “rotate left through carry” instruction, you can still do it in a single instruction:

    adcs    r0, r1, r1  ; r0 = r1 rotated left through carry

# 9: Sign and zero extension

[August 5th, 2022](https://devblogs.microsoft.com/oldnewthing/20220805-00/?p=106948)

AArch64 does not have dedicated sign and zero-extension instructions because they can be synthesized as pseudo-instructions from the bitfield extraction instructions.

    ; unsigned extend byte
    ; Rd = (uint8_t)Rn
    uxtb    Rd/zr, Rn/zr        ; ubfx Rd, Rn, #0, #8

    ; unsigned extend halfword
    ; Rd = (uint16_t)Rn
    uxth    Rd/zr, Rn/zr        ; ubfx Rd, Rn, #0, #16

    ; signed extend byte
    ; Rd = (int8_t)Rn
    sxtb    Rd/zr, Rn/zr        ; sbfx Rd, Rn, #0, #8

    ; signed extend halfword
    ; Rd = (int16_t)Rn
    sxth    Rd/zr, Rn/zr        ; sbfx Rd, Rn, #0, #16

    ; unsigned extend word
    mov     Wd, Wn

    ; signed extend word
    sxtw    Xd/zr, Xn/zr        ; sbfx Xd, Xn, #0, #32

The odd man out here is the lack of an unsigned extend word pseudo-instruction, but a `MOV` works just as well, because the rule for 32-bit destinations is that they are zero-extended to a 64-bit value. So just moving a 32-bit register secretly zero-extends it. In practice, you can usually get the zero-extension for free by using a 32-bit register as the destination for the original calculation.

You can avoid having using these instructions if you can merge it into a subsequent extended register operation:

    ; as two instructions, using r3 as scratch register
    uxtb    r3, r2              ; r3 = (uint8_t)r2
    add     r0, r1, r3          ; r0 = r1 + r3

    ; merged into one instruction, avoids scratch register
    add     r0, r1, r2, uxtb    ; r0 = r1 + (uint8_t)r2

For extending a word to a doubleword, you can synthesize that easily enough:

    ; unsigned extend word in Xd to doubleword in Xd/X(d+1)
    mov     X(d+1), #0

    ; signed extend word in Xd to doubleword in Xd/X(d+1)
    asr     X(d+1), Xd, #63 ; copy sign bits to all bits

Next time, we’ll look at ways of loading constants.

# 10: Loading constants

[August 8th, 2022](https://devblogs.microsoft.com/oldnewthing/20220808-00/?p=106953)

Since AArch64 uses fixed-size 32-bit instructions, you have to exercise some creativity to load a 64-bit constant.

    ; move wide with zero
    ; Rd = imm16 << n
    ; n can be 0, 16, 32, or 48
    movz    Rd, #imm16, LSL #n

    ; move wide with not
    ; Rd = ~(imm16 << n)
    ; n can be 0, 16, 32, or 48
    movn    Rd, #imm16, LSL #n

    ; move wide with keep
    ; Rd[n+15:n] = imm16
    movk    Rd, #imm16, LSL #n

The `MOVZ` instruction loads a 16-bit unsigned value into one of the four lanes of a 64-bit destination, or one of the two lanes of a 32-bit destination. All the remaining lanes are set to zero.

The `MOVN` instruction does the same thing as `MOVZ`, except the whole thing is bitwise negated. (Be careful not to confuse `MOVN` with `MVN`.)

The `MOVK` instruction does the same thing as `MOVZ`, except that instead of setting the other lanes to zero, the other lanes are left unchanged.

Loading a 32-bit value can be done in two instructions by using `MOVZ` to load 16 bits into half of the register, then the `MOVK` into the other half.

    movz    r0, #0x1234             ; r0 = 0x00001234
    movk    r0, #0xABCD, LSL #16    ; r0 = 0xABCD1234

This technique can be extended to load a 64-bit value in four steps, but that’s getting quite unwieldy. The compiler is more likely to store the value in the code segment and use a pc-relative addressing mode to load it.

    ; special syntax for pc-relative loads
    ldr     x0, =0x123456789ABCDEF0 ; load 64-bit value
    ldr     w0, =0x12345678         ; load 32-bit value

As I noted in the discussion of addressing modes, the assembler and disassembler use this special equals-sign notation to represent a pc-relative load. It means that the value is stored in a literal pool in the code segment, and a pc-relative load is being used to fetch it. The assembler batches up all of these literals and emits them between functions. The pc-relative load has a reach of ±1MB, so you are unlikely to run into the problem that you had on AArch32, where the reach was only ±4KB, and you had to find a safe place to dump the literals in the middle of the function.

There are quite a number of instructions that generate constants, and if you use the `MOV` pseudo-instruction, the assembler will try to find one that works.

    ; load up a constant somehow
    mov     Rd, #imm

|Instruction|Used for|
|---|---|
|`add Rd, zr, #imm12`|``0x00000000`00000XXX``|
|`add Rd, zr, #imm12, LSL #12`|``0x00000000`00XXX000``|
|`sub Wd, wzr, #imm12`|``0x00000000`FFFFFXXX``|
|`sub Wd, wzr, #imm12, LSL #12`|``0x00000000`FFXXXFFF``|
|`sub Xd, xzr, #imm12`|``0xFFFFFFFF`FFFFFXXX``|
|`sub Xd, xzr, #imm12, LSL #12`|``0xFFFFFFFF`FFXXXFFF``|
|`movz Rd, #imm16`|``0x00000000`0000XXXX``|
|`movz Rd, #imm16, LSL #16`|``0x00000000`XXXX0000``|
|`movz Rd, #imm16, LSL #32`|``0x0000XXXX`00000000``|
|`movz Rd, #imm16, LSL #48`|``0xXXXX0000`00000000``|
|`movn Wd, #imm16`|``0x00000000`FFFFXXXX``|
|`movn Wd, #imm16, LSL #16`|``0x00000000`XXXXFFFF``|
|`movn Xd, #imm16`|``0xFFFFFFFF`FFFFXXXX``|
|`movn Xd, #imm16, LSL #16`|``0xFFFFFFFF`XXXXFFFF``|
|`movn Xd, #imm16, LSL #32`|``0xFFFFXXXX`FFFFFFFF``|
|`movn Xd, #imm16, LSL #48`|``0xXXXXFFFF`FFFFFFFF``|
|`orr Xd, xzr, #imm`|Value can be expressed as a Bitwise operation constant|
|`orr Wd, wzr, #imm`|Value can be expressed as lower 32 bits of a Bitwise operation constant|

A common type of sort-of constant is the address of a global variable. It’s a constant whose value isn’t discovered until runtime. We’ll look at those next time.

# 11: Loading addresses

[August 9th, 2022](https://devblogs.microsoft.com/oldnewthing/20220809-00/?p=106955)

Loading the address of a variable can be tricky on AArch64, seeing as you have to somehow get a 64-bit value into a register, and you don’t even know the value until the module is loaded and relocated in memory.

The way to do this is with the help of the `ADR` and `ADRP` instructions.

    ; form pc-relative address to nearby label (±1MB)
    ; Xn = pc + offset
    adr     Xn, label

    ; form pc-relative address to nearby 4KB page (±4GB)
    ; Xn = (pc & ~4095) + (offset * 4096)
    adrp    Xn, label

The `ADR` instruction adds a 21-bit signed immediate to the current instruction’s address.

The `ADRP` instruction takes a 21-bit signed immediate, shifts it left 12 positions, and then adds it to the address of the starting byte of the page the current instruction is on. The result is the address of the starting byte of a page nearby.

Since modules are unlikely to be bigger than 4GB, the ±4GB reach should be enough to cover accesses to any global variables in the module from any code in that same module.

You can use `ADRP` with offset addressing to access any global variable in two instructions.

    ; first, set x0 to point to the start of the page
    ; that holds the global
    adrp    x0, global

    ; then use a positive offset to access the global
    ldr     w0, [x0, #PageOffset(global)]

All of the register offset addressing modes support offsets up to 4095 (most go even higher), so you are sure to be able to get it in two instructions.

If all you need is the address of a global variable, rather that its value, then you can use an `ADD` instruction:

    ; first, set x0 to point to the start of the page
    ; that holds the global
    adrp    x0, global

    ; then add the page offset to get the address of the global
    add     x0, x0, #PageOffset(global)

Both the unsigned offset in the `[Rn, #imm]` addressing mode as well as the unsigned immediate in the `add` instruction are 12 bits long, which is certainly-not-coincidentally exactly the number of bits in a page offset.

The Microsoft compiler goes to some effort to consolidate address calculations for global variables. For example, if it knows for sure that two global variables are laid out in memory that is a known distance apart, then it will use an `ADRP` to get the address of one, and then use that fixed offset from the first variable to get the second.

```c
// global variables
int a, b;

// code generation for calling
f(&a, b);
```

    ; x0 points to start of page containing variable "a"
    adrp    x0, a

    ; adjust to point directly at "a"
    add     x0, a, #PageOffset(a)

    ; "b" is right next to "a", so load w1 via register offset
    ldr     w1, [x0, #8]

    ; ready to call "f"
    bl      f

(We’ll learn more about the calling convention later.)

Note that this optimization is not available if `a` and `b` were declared `extern`, since the compiler doesn’t know anything about the layout of the memory in that case.

Using pc-relative addresses makes it easier to generate position-independent code. I don’t know whether Windows requires AArch64 code to be position-independent, but doing so reduces the number of fixups needed, so it’s still a good thing even if not required.

# 12: Memory access and alignment

[August 10th, 2022](https://devblogs.microsoft.com/oldnewthing/20220810-00/?p=106958)

Accessing memory is done primarily through load and store instructions.

    ; load word or doubleword register
    ldr     Rn/zr, [...]

    ; load unsigned byte
    ldrb    Wn/zr, [...]

    ; load signed byte
    ldrsb   Rn/zr, [...]

    ; load unsigned halfword
    ldrh    Wn/zr, [...]

    ; load signed halfword
    ldrsh   Rn/zr, [...]

    ; load signed word
    ldrsw   Xn/zr, [...]

    ; load pair of registers
    ldp     Rd1/zr, Rd2/zr, [...]

    ; load pair of registers as signed word
    ldpsw   Xd1/zr, Xd2/zr, [...]

AArch64 does not have AArch32’s `LDM` instruction for loading up to 13 registers at once. As a consolation present, it gives you a `LDP` instruction for loading two registers, either 32-bit or 64-bit, from consecutive bytes of memory. (The first register uses the lower address.) The `LDP` instruction is commonly used with the 64-bit registers to load spilled registers from the stack.

There is a corresponding selection of instructions for storing to memory, but obviously the sign extension variations are not relevant.

    ; store word or doubleword register
    str     Rn/zr, [...]

    ; store byte
    strb    Wn/zr, [...]

    ; store halfword
    strh    Wn/zr, [...]

    ; store pair of registers
    stp     Rd1/zr, Rd2/zr, [...]

Not all addressing modes are available for all variations. This is not something you worry about when reading assembly language, but it’s something you need to keep in mind when writing it.

|Size|`[Xn/sp, #imm]`  <br>(−256 … +255)|`[Xn/sp, #imm]`  <br>`[Xn/sp, #imm]!`  <br>`[Xn/sp], #imm`|`[pc, #imm]`  <br>(±1MB)|`[Xn/sp, Rn/zr, extend]`|
|---|---|---|---|---|
|byte|•|•||•|
|halfword|•|•||•|
|word|•|•|loads only|•|
|doubleword|•|•|loads only|•|
|pair||•|||

The reach of the second column is is (0 … 4095) × size, except that the reach of the the register pairs is (−64 … 63) × size.

All operand sizes support register indirect with offset. Only word and doubleword support pc-relative (and even those are supported only for loads). And register pairs support only register indirect with offset.

There are some ambiguous encodings, because a constant offset in the range 0 … 255 that is a multiple of the operand size can be encoded either as a 9-bit signed byte offset, or as a 12-bit unsigned element offset. By default, assemblers will use the 12-bit unsigned element offset, but you can force the 9-bit signed byte offset by changing the opcode from `LDxxx` and `STxxx` to `LDUxxx` and `STUxxx`. The `U` stands for _unscaled_.

Windows enables automatic unaligned access fixups. Simple unaligned memory accesses are fixed up automatically by the processor, but you lose atomicity: It is possible for an unaligned memory access to read a torn value. Any such tearing is at the byte level.

![raymond_chen_part12_misread](../../image/raymond_chen_part12_misread.png)

The misaligned halfword read from processor 1 could produce `34|56`, `34|EF`, `CD|56`, or `CD|EF`. But it won’t produce `3D|EF`.

You can still take alignment faults if the misaligned memory access is fancy, such as a locked load, store exclusive, or a load with a memory barrier. We’ll learn about these special memory accesses next time.

# 13: Atomic access

[August 11th, 2022](https://devblogs.microsoft.com/oldnewthing/20220811-00/?p=106963)

Atomic operations are performed by the traditional RISC-style _load locked_/_store conditional_ pattern.

    ; load exclusive register byte
    ldxrb   Rd/zr, [Xn/sp]

    ; load exclusive register halfword
    ldxrh   Rd/zr, [Xn/sp]

    ; load exclusive register
    ldxr    Rd/zr, [Xn/sp]

    ; load exclusive register pair
    ldxp    Rd1/zr, Rd2/zr, [Xn/sp]

These instructions atomically load a byte, halfword, word, doubleword, or pair of registers from memory. The instruction also tells the processor to monitor the memory address to see if any other processor writes to that same address, or addresses in the same “exclusive reservation granule”. (Implementations are allowed to have granules as large as 2KB.)

Note that the atomicity guarantee is only partial if you use `LDXP` to load a pair of 64-bit registers.¹ The entire 128-bit value is not loaded atomically; instead, each 64-bit portion is loaded atomically separately. You can still get tearing between the two registers.

The only supported addressing mode is register indirect. No offsets or indexes allowed.

After an exclusive load, you can attempt to store a value back to the same address:

    ; store exclusive register byte
    stxrb   Rs/zr, Rt/zr, [Xn/sp]

    ; store exclusive register halfword
    stxrh   Rs/zr, Rt/zr, [Xn/sp]

    ; store exclusive register
    stxr    Rs/zr, Rt/zr, [Xn/sp]

    ; store exclusive register pair
    stxp    Rs/zr, Rt1/zr, Rt2/zr, [Xn/sp]

If the reservation obtained by the previous `LDX` instruction is still valid, then the value in Rt/zr is stored to memory, and Rs is set to 0. Otherwise, no store is performed, and Rs is set to 1.

Whether the store succeeds or fails, the `STX` instructions clears the reservation.

- ! For these exclusive load and store instructions, the address must be a multiple of the number of bytes being loaded. If not, then the behavior is undefined: There is no requirement that an exception be raised.

So don’t do that.

It is also required that the `STX` match the `LDX` both in address and operand sizes. You cannot perform an `LDX` for one address and follow up with a `STX` to a different address. You also cannot perform a `LDXR` and follow up with a `STXRH` to the same address. You aren’t even allowed to do a `LDXP` with two 32-bit registers and follow up with a `STXR` with a single 64-bit register. Again, the behavior is undefined if you break this rule.

The last instruction allows you to hit the reset button:

    ; clear exclusive
    clrex

The `CLREX` discards any active reservation, and forces any subsequent `STX` to fail. This typically happens as part of interrupt handling or context switching to ensure that undefined behavior doesn’t occur if the thread was interrupted while it was in the middle of a `LDX`/`STX` sequence.

These instructions are usually coupled with memory barriers, which we’ll look at soon, but the next entry will be a little diversion.

**Bonus chatter**: There is an optional instruction set extension (mandatory starting in version 8.4) which includes a large set of atomic read-modify-write operations.

    ; atomic read-modify-write operation
    ; Rt = previous value of [Xr]
    ; [Xr] = Rt op Rs
    ldadd   Rs/zr, Rt/zr, [Xr/sp]       ; add
    ldclr   Rs/zr, Rt/zr, [Xr/sp]       ; and not
    ldeor   Rs/zr, Rt/zr, [Xr/sp]       ; exclusive or
    ldset   Rs/zr, Rt/zr, [Xr/sp]       ; or
    ldsmax  Rs/zr, Rt/zr, [Xr/sp]       ; signed maximum
    ldsmin  Rs/zr, Rt/zr, [Xr/sp]       ; signed minimum
    ldumax  Rs/zr, Rt/zr, [Xr/sp]       ; unsigned maximum
    ldumin  Rs/zr, Rt/zr, [Xr/sp]       ; unsigned minimum

By default, there is no memory ordering. You can add the suffix `a` to load with acquire, the suffix `l` to store with release, or the suffix `al` to get both. Note, however, that the acquire suffix is ignored if the destination register Rt is zr.

Furthermore, you can suffix `b` for byte memory access or `h` for halfword memory access.

The overall syntax is therefore

|Prefix|Op|Acquire|Release|Size|
|---|---|---|---|---|
|`ld`|`add`  <br>`clr`  <br>`eor`  <br>`set`  <br>`smax`  <br>`smin`  <br>`umax`  <br>`umin`|(none)  <br>`a`|(none)  <br>`l`|(none)  <br>`b`  <br>`h`|

For example, the instruction `ldclrlh` means

- `ld`: Atomic load/modify/store
- `clr`: Clear bits
- (blank): No acquire on load
- `l`: Release on store
- `h`: Halfword size.

If you don’t care about the previous value, then you can use a pseudo-instruction that uses zr as the destination.

    ; atomic read-modify-write operation
    ; [Xr] = [Xr] op Rs
    stadd   Rs/zr, [Xr/sp]       ; add
    stclr   Rs/zr, [Xr/sp]       ; and not
    steor   Rs/zr, [Xr/sp]       ; exclusive or
    stset   Rs/zr, [Xr/sp]       ; or
    stsmax  Rs/zr, [Xr/sp]       ; signed maximum
    stsmin  Rs/zr, [Xr/sp]       ; signed minimum
    stumax  Rs/zr, [Xr/sp]       ; unsigned maximum
    stumin  Rs/zr, [Xr/sp]       ; unsigned minimum

You can add the `l` suffix for store with release, and you can add `b` and `h` suffixes to operate on smaller sizes. You cannot request acquire on load for these instructions because the acquire is ignored due to the destination being zr.

The optional instruction set extension also provides for atomic exchanges:

    ; swap
    ; write Rs and return previous value in Rt (atomic)
    swp     Rs/zr, Rt/zr, [Xn/sp]       ; word or doubleword
    swpb    Ws/zr, Wt/zr, [Xn/sp]       ; byte
    swph    Ws/zr, Wt/zr, [Xn/sp]       ; halfword

    ; compare and swap
    ; if value is Rs, then write Rt; Rs receives previous value
    ; (atomic)
    cas     Rs/zr, Rt/zr, [Xn/sp]       ; word or doubleword
    casb    Ws/zr, Wt/zr, [Xn/sp]       ; byte
    cash    Ws/zr, Wt/zr, [Xn/sp]       ; halfword
    casp    Rs/zr, Rt/zr, [Xn/sp]       ; register pair
                                        ; Rs,R(s+1) and Rt,R(t+1)

    ; also a, l, and al versions for acquire/release semantics

The memory order modifiers go between the `swp`/`cas` prefix and the size suffix, _except_ that they go after the `p`. So you have `casab` (compare and swap with acquire, byte size) but `caspa` (compare and swap pair with acquire).

As with the `ld` instructions, requests to aquire on load are ignored if the destination register is zr.

The memory operand must be writable, even if the comparison fails. If no value is stored, then any requested release semantics are ignored.

**Bonus reading**: [Atomics in AArch64](https://cpufun.substack.com/p/atomics-in-aarch64).

¹ The load is required to be fully atomic starting with version 8.4 of the AArch64. On older processors, Windows uses `CASP` instead of `LDXP`/`STXP`.

# 14: Barriers

[August 12th, 2022](https://devblogs.microsoft.com/oldnewthing/20220812-00/?p=106968)

Barriers are important on ARM-family systems because [it has a weak memory model](https://randomascii.wordpress.com/2020/11/29/arm-and-lock-free-programming/) compared to the x86 series that most people are familiar with.

We start with the explicit barrier instructions:

    dmb     ish     ; data memory barrier
    dsb     ish     ; data synchronization barrier
    isb     sy      ; instruction synchronization barrier

- The data memory barrier ensures that all preceding writes are issued before any subsequent memory operations (including speculative memory access). In acquire/release terms, it is a **full barrier**. The instruction does not stall execution; it just tells the memory controller to preserve externally-visible ordering. This is probably the only barrier you will ever see in user-mode code.

- The data synchronization barrier is a data memory barrier, but with the additional behavior of stalling until all outstanding writes have completed. This is typically used before changing memory mappings, such as during context switches, to ensure that any outstanding writes complete to the original memory before it gets unmapped.

- The instruction synchronization barrier flushes instruction prefetch. This is typically used if you have generated new code, say by jitting it or paging it in from disk.

All of these barrier instructions take a parameter known as the _synchronization domain_. In practice, they will be the values I gave in the examples above.

There are some other niche barriers like the “consumption of speculative data barrier” (`CSDB`) and “physical speculative store bypass barrier” (`PSSBB`), which I won’t bother going into because you’re not going to see them.

By default, the memory access instructions do not impose any special ordering. But there are variations that let you request acquire or release semantics. We saw the general pattern in the bonus chatter last time:

- `A` – perform the load with acquire semantics
- `L` – perform the store with release semantics
- `AL` – perform the load with acquire semantics and the store with release semantics

The `AL` version applies only to load-modify-store instructions, which are all optional. But the acquire load and release store are supported by all processors.

    ; load acquire
    ldarb   Wt/zr, [Xn/sp]          ; byte
    ldarh   Wt/zr, [Xn/sp]          ; halfword
    ldar    Rt/zr, [Xn/sp]          ; word or doubleword
    ; no register-pair version

    ; load acquire exclusive
    ldaxrb  Wt/zr, [Xn/sp]          ; byte
    ldaxrh  Wt/zr, [Xn/sp]          ; halfword
    ldaxr   Wt/zr, [Xn/sp]          ; word or doubleword
    ldaxp   Rt/zr, [Xn/sp]          ; pair

    ; store release
    stlrb   Wt/zr, [Xn/sp]          ; byte
    stlrh   Wt/zr, [Xn/sp]          ; halfword
    stlr    Wt/zr, [Xn/sp]          ; word or doubleword
    ; no register-pair version

    ; store release exclusive
    stlxrb  Ws/zr, Wt/zr, [Xn/sp]   ; byte
    stlxrh  Ws/zr, Wt/zr, [Xn/sp]   ; halfword
    stlxr   Ws/zr, Wt/zr, [Xn/sp]   ; word or doubleword
    stlxp   Rs/zr, Wt/zr, [Xn/sp]   ; pair

These special acquire and release versions are handy in the load-locked/store-conditional pattern because they reduce the need for issue explicit barriers.

Here’s how the gcc compiler generates the code:

```asm
    ; sequential consistency interlocked increment and
    ; acquire-release interlocked increment
@@: ldaxr   w8, [x0]                ; load acquire from x0
    add     w8, w8, 1               ; increment
    stlxr   w9, w8, [x0]            ; store it back with release
    cbnz    @B                      ; if failed, try again
```

```asm
    ; acquire-only interlocked increment
@@: ldaxr   w8, [x0]                ; load acquire from x0
    add     w8, w8, 1               ; increment
    stxr   w9, w8, [x0]             ; store it back (no release)
    cbnz    @B                      ; if failed, try again
```

```asm
    ; release-only interlocked increment
@@: ldxr    w8, [x0]                ; load (no acquire) from x0
    add     w8, w8, 1               ; increment
    stlxr   w9, w8, [x0]            ; store it back with release
    cbnz    @B                      ; if failed, try again
```

```asm
    ; relaxed interlocked increment
@@: ldxr    w8, [x0]                ; load from x0
    add     w8, w8, 1               ; increment
    stxr    w9, w8, [x0]            ; store it back
    cbnz    @B                      ; if failed, try again
```

On the other hand, the Microsoft compiler adds additional barriers:

```asm
    ; sequential consistency interlocked increment and
    ; acquire-release interlocked increment
@@: ldaxr   w8, [x0]                ; load acquire from x0
    add     w8, w8, 1               ; increment
    stlxr   w9, w8, [x0]            ; store it back with release
    cbnz    @B                      ; if failed, try again
    dmb     ish                     ; memory barrier (?)
```

```asm
    ; acquire-only interlocked increment
@@: ldaxr   w8, [x0]                ; load acquire from x0
    add     w8, w8, 1               ; increment
    stxr    w9, w8, [x0]            ; store it back
    cbnz    @B                      ; if failed, try again
    dmb     ish                     ; memory barrier (?)
```

```asm
; release-only interlocked increment
@@: ldaxr   w8, [x0]                ; load acquire from x0 (?)
    add     w8, w8, 1               ; increment
    stlxr   w9, w8, [x0]            ; store it back with release
    cbnz    @B                      ; if failed, try again
```

```asm
    ; no-fence interlocked increment
@@: ldxr    w8, [x0]                ; load from x0
    add     w8, w8, 1               ; increment
    stxr    w9, w8, [x0]            ; store it back
    cbnz    @B                      ; if failed, try again
```

Older versions of the Microsoft compiler used a spurious release on the `stlxr` when generating an acquire-only interlocked increment, but it appears to be fixed in 19.14. The spurious acquire on the release-only interlocked increment, and the mystery memory barrier instructions, are still there in 19.32.

- ? Not sure what the extra barriers are for. Maybe there’s something special about the Windows ABI that requires them? Maybe there’s some subtlety in the architecture that I’m not aware of? I don’t know.

While I’m here, I may as well mention this other instruction that isn’t a barrier, but it’s closely related:

    ; prefetch memory
    prfm    kind, [...]
    prfum   kind, [...]             ; force unscaled offset

The addressing mode can include pre- and post-increment.

The kind is a concatenation of a Type, Target, and Policy.

| Category | Value    | Meaning                             |
| -------- | ---------| ----------------------------------- |
| Type     | `PLD`    | Prefetch for load                   |
|          | `PLI`    | Prefetch instruction                |
|          | `PLS`    | Prefetch for store                  |
| Target   | `L1`     | L1 cache                            |
|          | `L2`     | L2 cache                            |
|          | `L3`     | L3 cache                            |
| Policy   | `KEEP`   | Temporal (load into cache normally) |
|          | `STRM`   | Streaming, non-temporal (data will be used only once) |

For example, `PLDL3STRM` means “Prefetch for load into L3 cache for one-time use.”

# 15: Control transfer

[August 15th, 2022](https://devblogs.microsoft.com/oldnewthing/20220815-00/?p=106975)

We start with the unconditional relative branch.

    b       label       ; unconditional branch

The reach of the relative branch is around ±128MB. If the branch target is more than 128MB away, then the linker will modify the relative branch to point to a “trampoline”, which we’ll discuss a little later.

The relative branch instruction can be conditionalized on the status flags. They are the same status flags used by AArch32.

|Condition|Meaning|Evaluation|Notes|
|---|---|---|---|
|`EQ`|equal|Z = 1||
|`NE`|not equal|Z = 0||
|`CS`|carry set|C = 1||
|`HS`|high or same|unsigned greater than or equal|
|`CC`|carry clear|C = 0||
|`LO`|low|unsigned less than|
|`MI`|minus|N = 1|signed negative|
|`PL`|plus|N = 0|signed positive or zero|
|`VS`|overflow set|V = 1|signed overflow|
|`VC`|overflow clear|V = 0|no signed overflow|
|`HI`|high|C = 1 and Z = 0|unsigned greater than|
|`LS`|low or same|C = 0 or Z = 1|unsigned less than or equal|
|`GE`|greater than or equal|N = V|signed greater than or equal|
|`LT`|less than|N ≠ V|signed less than|
|`GT`|greater than|Z = 0 and N = V|signed greater than|
|`LE`|less than or equal|Z = 1 or N ≠ V|signed less than|
|`AL`|always|always true|unconditional|

Aside from `AL`,¹ the conditions come in pairs, and toggling the bottom bit negates the condition, which is conveniently kept in the bottom bit of the instruction, so if you want to reverse the sense of a branch, you can toggle the bottom bit. And if you want to replace the condition, you can replace the bottom nibble.

The conditions are named after the behavior that is expected if they come directly after a `CMP` instruction. For example, a `BEQ` instruction that comes directly after a `CMP` is a conditional branch that is taken if the comparison was between two equal values.

The conditional relative branches have a reach of ±1MB.

There are special conditional branch instructions for testing whether a register or bit is zero.

    ; compare and branch if zero/nonzero
    cbz     Rn, label       ; branch if Rn == 0
    cbnz    Rn, label       ; branch if Rn != 0

    ; test bit and branch if zero/nonzero
    tbz     Rn, #imm, label ; branch if Rn & (1 << imm) == 0
    tbnz    Rn, #imm, label ; branch if Rn & (1 << imm) != 0

The `CBZ`/`CBNZ` instructions have a reach of ±1MB,² and the `TBZ`/`TBNZ` instructions have a reach of ±32KB.

You can synthesize a “branch if negative / nonnegative” from `TBZ` and `TBNZ` by testing the sign bit.

    ; For 64-bit values, the sign bit is bit 63.
    tbz     Xn, #63, label  ; branch if nonnegative
    tbnz    Xn, #63, label  ; branch if negative

    ; For 32-bit values, the sign bit is bit 31.
    tbz     Wn, #31, label  ; branch if nonnegative
    tbnz    Wn, #31, label  ; branch if negative

The `CBZ`/`CBNZ` and `TBZ`/`TBNZ` instructions help compensate for the absence of some flags-setting bitwise operations.

    ; you want to write
    eor     x0, x1, x2
    bmi     negative
    bne     nonzero

    ; alternative
    eor     x0, x1, x2
    tbnz    x0, #63, negative
    cbnz    nonzero

In addition to relative jumps, we have a register indirect jump:

    ; branch to register
    br      Xn/zr

The processor allows you to hard-code the zero register here, but that is not particularly useful unless your goal is to fault on the next cycle. (Better would be to use a permanently undefined instruction, which we’ll see later. That way the crash points at the offending instruction instead of at address 0.)

Subroutine calls are performed by branching to the first instruction of the subroutine and putting the return address in the x30 register.

    ; branch with link (can reach ±128MB)
    bl      label           ; x30 = return address
                            ; execution resumes at label

    ; branch with link to register
    blr     Xn/zr           ; x30 = return address
                            ; execution resumes at Xn

The branch-with-link instructions predict a subroutine call.

And of course your subroutine will probably want to return:

    ; return from subroutine
    ret     Xn/zr           ; resume execution at Xn
    ret                     ; resume execution at x30

The `RET` instruction is functionally equivalent to `BR` because they both perform a branch to an address held in a register. The difference is that `RET` predicts a subroutine return.

Okay, now about trampolines. A trampoline is a fragment of code that jumps to the final destination. To help generate the jump instruction, the code fragment is permitted to clobber the x16 and x17 registers, also known as xip0 and xip1. Here’s an example:

```
    ; original code was "bl toofar", but toofar is too far away.
    bl      toofar_trampoline

...

toofar_trampoline:
    adrp    xip0, toofar
    add     xip0, xip0, PageOffset(toofar)
    br      xip0
```

Next time, we’ll look at the collection of branchless conditional execution operations.

**Bonus chatter**: AArch64 drops the table branch instructions which were present in AArch32. The table branch instructions were used in AArch32 primarily for dense switch statements. We’ll see later how dense switch statements are handled in AArch64.

¹ There is a mystery 16th condition code, and if you follow the pattern of the existing condition codes, the missing one should be `NV` for _never_, the opposite of `AL` (always). However, if you try to use it, you’ll find that it behaves the same as `AL`. This is architecturally documented behavior. So you could say that on ARM, _never_ is the same as _always_.

² In AArch32, the `CBZ` and `CBNZ` instructions were limited to forward branches, but in AArch64 they can go both forward and backward.

# 16: Conditional execution

[August 17th, 2022](https://devblogs.microsoft.com/oldnewthing/20220817-00/?p=106998)

The AArch64 provides a handful of branchless conditional instructions.

First up are the conditional assignments.

    ; condition select
    ; Rd = cond ? Rn : Rm
    csel    Rd/zr, Rn/zr, Rm/zr, cond

    ; conditional select invert
    ; Rd = cond ? Rn : ~Rm
    csinv   Rd/zr, Rn/zr, Rm/zr, cond

    ; conditional select negate
    ; Rd = cond ? Rn : -Rm
    csneg   Rd/zr, Rn/zr, Rm/zr, cond

    ; conditional select increment
    ; Rd = cond ? Rn : (Rm + 1)
    csinc   Rd/zr, Rn/zr, Rm/zr, cond

These operations assign a value based on a condition. If the condition is met, then the first input operand is assigned to the destination. Otherwise, some function of the second input operand is assigned.

The condition is any of the same condition codes used by the conditional branch instruction.

By passing the same register as both input operands, you get some interesting pseudo-instructions:

    ; conditional invert
    ; Rd = cond ? Rn : ~Rn    
    cinv    Rd/zr, Rn/zr, cond  ; csinv Rd, Rn, Rn, cond

    ; conditional increment
    ; Rd = cond ? (Rn + 1) : Rn
    cinc    Rd/zr, Rn/zr, cond  ; csinc Rd, Rn, Rn, !cond

    ; conditional negate
    ; Rd = cond ? Rn : -Rn
    cneg    Rd/zr, Rn/zr, cond  ; csneg Rd, Rn, Rn, !cond

Since the interesting operation occurs to the second input operand, we have to reverse the sense of the condition. (The assembler doesn’t accept `!` to negate the condition. You’ll have to write it out by hand.)

Finally, we get some interesting pseudo-instructions if we hard-code both input registers to zero.

    ; conditional set
    ; Rd = cond ? 1 : 0
    cset    Rd/zr, cond         ; csinc Rd, zr, zr, !cond

    ; conditional set mask
    ; Rd = cond ? -1 : 0        ; -1 is all bits set
    csetm   Rd/zr, cond         ; csinv Rd, zr, zr, !cond

The next set of conditional operations is the conditional comparisons, which let you combine the results of multiple comparisons so you can perform a single test at the end.

Recall that Itanium accomplished this by [predicating a comparison instruction](https://devblogs.microsoft.com/oldnewthing/20150803-00/?p=91191), which had the effect of accumulating (either by AND or OR) multiple predicates into a single predicate register. And PowerPC did this by having [eight sets of flags on which you can perform boolean operations](https://devblogs.microsoft.com/oldnewthing/20180807-00/?p=99435), so that you can combine the flags in the way you like to produce a single result bit at the end.

AArch64 does it by letting you make a comparison instruction conditional and also specify the artificial result if the condition is not met.

    ; conditional compare
    ; if (cond) then set flags as if "cmp a, b"
    ;           else set flags to #nzcv
    ccmp    Rd/zr, #imm5, #nzcv, cond
    ccmp    Rd/zr, Rn/zr, #nzcv, cond

    ; conditional compare negative
    ; if (cond) then set flags as if "cmn a, b"
    ;           else set flags to #nzcv
    ccmn    Rd/zr, #imm5, #nzcv, cond
    ccmn    Rd/zr, Rn/zr, #nzcv, cond

The immediate is an unsigned 5-bit value, so it can cover the range 0 … 31.

If the condition is met, then the flags are set according to the underlying comparison instruction. And if the condition is not met, then the flags are set to the bits you specify. The flags are expressed as a 4-bit value, corresponding to this arrangement of the flag bits:

|   |   |   |   |
|---|---|---|---|
|N|Z|C|V|

The pattern for combining two results via AND is

    ; branch if a1 op1 b1 && a2 op2 b2

    cmp     a1, b1
    ccmp    a2, b2, #op2-fail, op1
    bop2    both_true

You start with the first comparison. Then you follow up with a `CCMP` where the condition is the thing you want the first comparison to be. The register operands are the arguments to the second comparison. And the `nzvc` value is chosen so that it fails the `Bop2`.

For example,

    ; branch if r0 ge 0 and r1 lt 5
    cmp     r0, #0
    ccmp    r1, #5, #0, ge
    blt     both_true

Let’s walk through this code. The important aspect of the magic value `#0` is that it corresponds to N = 0 and V = 0, which is the flags result of a comparison that reports “greater than or equal to”. (You can consult the condition chart from last time to see what each condition tests.)

|Instruction|Flags|   |
|---|---|---|
|If r0 ≥ 0|If r0 < 0|
|`cmp r0, #0`|GE|LT|
|`ccmp r1, #5, #0, ge`|`cmp r1, #5`|GE|

If the first comparison results in `GE`, then we perform the second comparison, and if it results in `LT` then we branch, satisfied that both conditions were met.

If the first comparison does not produce `GE`, then we force the nzcv to zero, which acts like `GE`, and do not perform the second comparison. We just force it to fail. The branch fails, because we forced the flags to the opposite of `LT`.

Similarly, the pattern for combining two comparisons via OR is

    ; branch if a1 op1 b1 && a2 op2 b2

    cmp     a1, b1
    ccmp    a2, b2, #op2-succeed, !op1
    bop2    either_true

If the first comparison is not the desired `op1`, then we try again with the second comparison. But if the first comparison was what we wanted, then we force the flags to be something that causes the conditional branch to succeed.

This strikes me as a clever solution for allowing multiple conditions to be combined and tested with a single conditional branch at the end, and therefore consume only a single branch prediction slot. It gives you the results in a single flags register, rather than having to create multiple flags registers or predicates and then invent instructions that combine them. It works only for straight-line expressions (not things like `(a && b) || (c && d)`), but that’s probably good enough.

**Bonus chatter**: The Windows debugger disassembles these instructions differently from how they are listed in the ARM reference manual. Instead of putting the condition at the end of the instruction, the condition is appended to the opcode.

    csel    w0, w8, wzr, eq     ; ARM reference manual
    cseleq  w0, w8, wzr         ; Windows debugger

    ccmp    x0, #0x1c, #0, le   ; ARM reference manual
    ccmple  x0, #0x1c, #0       ; Windows debugger

# 17: Manipulating flags

[August 18th, 2022](https://devblogs.microsoft.com/oldnewthing/20220818-00/?p=107005)

There is a pair of instructions for moving values into and out of the flags registers.

    ; move register from system register
    ; Rt = system_register
    mrs     Rt/zr, system_register

    ; move system register from register
    ; system_register = Rt
    msr     system_register, Rt/zr

There are a few system registers available. The one you want for accessing flags has the convenient name nzcv, which is named after the four bits it holds: Negative, Zero, Carry, and Overflow.

The only meaningful bits in nzcv are bits 28 through 31:

|   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|6  <br>3|6  <br>2|6  <br>1|6  <br>0|5  <br>9|5  <br>8|5  <br>7|5  <br>6|5  <br>5|5  <br>4|5  <br>3|5  <br>2|5  <br>1|5  <br>0|4  <br>9|4  <br>8|4  <br>7|4  <br>6|4  <br>5|4  <br>4|4  <br>3|4  <br>2|4  <br>1|4  <br>0|3  <br>9|3  <br>8|3  <br>7|3  <br>6|3  <br>5|3  <br>4|3  <br>3|3  <br>2|
||   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
|3  <br>1|3  <br>0|2  <br>9|2  <br>8|2  <br>7|2  <br>6|2  <br>5|2  <br>4|2  <br>3|2  <br>2|2  <br>1|2  <br>0|1  <br>9|1  <br>8|1  <br>7|1  <br>6|1  <br>5|1  <br>4|1  <br>3|1  <br>2|1  <br>1|1  <br>0|9|8|7|6|5|4|3|2|1|0|
|N|Z|C|V||   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |

The choice of bit positions is historical. That’s where AArch32 put the bits in its version of the flags register, called APSR. And AArch32 put the bits there because, well, consider the story incorporated by reference.

The flag you typically want to manipulate is the carry, since it is an input to the `ADC` and `SBC` instructions. Forcing carry set or clear could be useful as a way to set initial conditions for multi-precision arithmetic.

One way to manipulate carry is to load the desired value into a register and write it to nzcv. But maybe we can find a cheaper way.

    ; clear carry by calculating 0+0
    adds    wzr, wzr, #0

    ; equivalently...
    cmn     wzr, #0

    ; set carry by calculating 0-0
    subs    wzr, wzr, #0

    ; equivalently...
    cmp     wzr, #0

Adding zero to zero does not incur unsigned overflow, so that clears carry. And subtracting zero from zero does not incur borrow, and since ARM uses true carry, this leaves carry set.

|Instruction|N|Z|C|V|
|---|---|---|---|---|
|`cmn wzr, #0`|0|1|0|0|
|`cmp wzr, #0`|0|1|1|0|
|`cmp wzr, #1`|1|0|0|0|

For fun, I also showed how to force the N flag set and force the Z flag clear. But I don’t see how to force the V flag set in just one instruction.

If you want to toggle the carry bit, you can couple this with a conditional comparison.

    ; toggle carry (damages other flags)
    ccmp wzr, #0, #0, cc

If carry is clear, then we perform a `cmp wzr, #0` which sets carry. If carry is set, then the nzcv value of zero is used, which clears carry (and everything else).

This trick tells us how we could set all the flags to any desired combination (including those not found in nature like “zero and negative”), but it’ll take two instructions.

    ; clear carry to force next ccmp to fail
    cmn     wzr, #0

    ; carry is clear, so the cmp never happens
    ; instead, flags are set to #n
    ccmp    wzr, #0, #n, cs

First, we force carry clear with the magic `cmn wzr, #0` instruction. Then we perform a conditional comparison on carry set: Since carry is not set, the comparison is not performed, and instead, the flags are set according to `#n`.

When I introduced the condition codes, I noted that there is an encoding for _never_, but it doesn’t work. Which is too bad, because a “never” encoding would have let us set flags to an arbitrary combination in a single instruction:

    ; This doesn't work
    ccmp    wzr, #0, #n, nv

If this had worked, then the result would have been that the “never” test always fails, so we would always set the flags according to `#n`.

But it doesn’t work, so [oh well](https://stackoverflow.com/q/67963692/902497).

Next time, we’ll look at some miscellaneous instructions that didn’t fit easily into any of the categories so far.

**Bonus chatter**: An optional extension adds a few instructions for directly manipulating flags.

    ; carry flag invert (toggle carry flag)
    ; leaves other flags unchanged
    cfinv

    ; rotate mask and insert flags
    ; set flags from 4 bits of a register
    ;
    ; if (mask & 8) N = Xn[lsb + 3];
    ; if (mask & 4) Z = Xn[lsb + 2];
    ; if (mask & 2) C = Xn[lsb + 1];
    ; if (mask & 1) V = Xn[lsb + 0];
    ;
    rmif    Xn/zr, #lsb, #mask

    ; set flags based on 8-bit value
    ;
    ; N = Wn[7]
    ; Z = Wn[7:0] == 0
    ; C unchanged
    ; V = Wn[8] ^ Wn[7]
    setf8   Wn/zr

    ; set flags based on 16-bit value
    ;
    ; N = Wn[15]
    ; Z = Wn[15:0] == 0
    ; C unchanged
    ; V = Wn[16] ^ Wn[15]
    setf16  Wn/zr

It looks like the `SETF8` and `SETF16` instructions are for setting flags after performing arithmetic on sign-extended bytes or halfwords. You perform the arithmetic on the sign-extended value, and then use `SETF` on the result register to revise the flags to reflect the 8-bit or 16-bit result.

    ; load two sign-extended halfwords
    ldrsh   r1, [r3]
    ldrsh   r2, [r4]

    ; add them as words
    add     r0, r1, r2

    ; set flags to match the halfword result
    setf16  r0

    bvs     signed_halfword_overflow

If you are going to be doing more signed sub-register math with the result, you probably want to perform an extra

    ; sign-extend the result so we can continue doing more math
    sxth    r0, r0

**Bonus chatter 2**: Another special register is `PMCCNTR_EL0`, which is a 64-bit cycle counter.

# 18: Return address protection

[August 19th, 2022](https://devblogs.microsoft.com/oldnewthing/20220819-00/?p=107020)

The ARMv8.3-A version of the instruction set introduces some new instructions that make it harder for attackers to modify return addresses on the stack. It is a special case of a feature called _pointer authentication_.

Even though pointers on AArch64 are 64-bit values, not all of the bits are used for addressing. The architecture supports using some of these bits in data pointers as “tag” bits (a feature Windows does not use, as far as I’m aware), and the remaining bits are required to contain canonical values: Zeroes for user-mode addresses, and ones for kernel-mode addresses.

Bits that must contain canonical values can therefore be reconstructed from the other bits of the address. This means that as long as we don’t intend to use them to address memory, we can scramble those bits temporarily, as long as we restore the canonical values before using the pointer as an address.

For the purpose of this discussion, I will use the term “non-redundant” to refer to bits that are in positions not considered canonical. I am avoiding the term “non-canonical” because that could be interpreted as meaning “bits in canonical positions but which do not hold canonical values”.

The first half of pointer authentication is scrambling the bits. There are many variations of this instruction, but this is the one that Windows uses:

    ; generate pointer authentication code
    ; for instruction address using key B
    ; and sp register
    pacibsp

This instruction takes as input three values:

- non-redundant bits of lr register,
- 128-bit value in secret register “instruction-B”,
- 64-bit value in sp register.

It hashes all of these values together and uses the result to replace the redundant canonical bits in the lr register.¹

The reverse instruction is

    ; authenticate and restore instruction address
    ; that was encoded with key B and sp register
    autibsp

This instruction takes the same inputs as the `pacibsp` instruction, runs them through the same hash function, and verifies that the redundant bits in the lr register still match the hash. If so, then it restores the canonical bits, thereby recovering the original value in lr. If not, then it puts intentionally invalid values in the canonical bits, so that attempting to return to lr immediately takes an access violation.

The idea is that you use `pacibsp` to hash the return address and the stack pointer (and some invisible state) before you store the return address to memory. After you load the return address from memory, you use `autibsp` with the same stack pointer (and the same invisible state) to confirm that the value has not been tampered with.

This pair of instructions makes it harder to carry out an exploit that involves overwriting the return address or building a [return-oriented programming](https://en.wikipedia.org/wiki/Return-oriented_programming) attack: The attacker must not only obtain a return address (already made harder due to [address space layout randomization](https://en.wikipedia.org/wiki/Address_space_layout_randomization)), but they must also figure out the correct hash value to put in the redundant bits of the address so that the address will pass the `autibsp` check that occurs after the return address is loaded from memory.

The other flavors of the pointer authentication instructions all follow the same pattern. They just vary in letting you specify

- Whether you are encoding or decoding,
- The register that contains the pointer,
- Whether it should be interpeted as an instruction or data address,
- Which secret register to use,
- What to use for the 64-bit value to mix in (a register, sp, or zr).

There are five secret registers:

- `IA` = “instruction-A”
- `IB` = “instruction-B”
- `DA` = “data-A”
- `DB` = “data-B”
- `GA` = “generic-A”

The “instruction” versions are used for encoding and decoding instruction pointers. The “data” versions are used for encoding and decoding data pointers. The “generic” version calculates and returns the raw hash, and it’s up to you to do your own encoding and decoding. (For example, you might store the hash next to the pointer.)

These new instructions were placed in an existing block of instructions architecturally labeled `hint`: Processors are required to treat any unrecognized instructions in this block as if they were `nop`. That way, new code can start using these instructions without having to check for processor support: The older processors just ignore the instruction, so code that uses the instructions still run fine; they just don’t get any added protection.

There are no user mode instructions for reading the secret registers directly. The only thing you can do with the secret register is ask it to encode or decode a pointer.

There are also some new instructions for pointer authentication. For these, you _do_ have to check for processor support. (They can’t go in the `hint` space, because they actually do things.)

    ; Stripping PAC bits and restoring canonical bits
    xpaci   Xn   ; restore canonical bits to instruction address
    xpaclri      ; restore canonical bits to instruction address in lr
    xpacd   Xn   ; restore canonical bits to data address

    ; Combo instructions (also have "b" variants)
    ; Decoded address is discarded after use (not stored back)
    retaa                        ; autiasp + ret
    braa    Xn                   ; autia + br
    blraa   Xn                   ; autia + blr
    ldra    Xt, [Xn/sp, #imm]    ; autda + ldr, reach 8 × (-512..511)

The Microsoft Visual C++ compiler does not generate these instructions due to the lack of backward compatibility. Furthermore, I wouldn’t be surprised if the ABI requires that functions return with a traditional `ret` instruction.

**Bonus chatter**: Since return addresses are not valid across processes, Windows gives each process a different value in the secret register “B”, thereby making it even trickier to generate false return addresses from outside the process.²

**Bonus bonus chatter**: The Windows debugger understands that return addresses on the stack are encoded, and when it generates a stack trace, it restores the canonical values in the return addresses.

¹ If the canonical bits in the lr register were not set properly on entry, then it puts an intentionally corrupt hash in the redundant canonical bits on exit, ensuring that the subsequent `autibsp` will fail.

² By comparison, when you fork a process in Unix, the secret registers³ are shared between the child and the parent, because the child still has return addresses on the stack created by the parent. The system has to wait until the “exec” to change the values in the secret registers.

³ I don’t know whether linux uses secret register “A” or secret register “B” for return address protection.

# 19: Miscellaneous instructions

[August 22nd, 2022](https://devblogs.microsoft.com/oldnewthing/20220822-00/?p=107032)

There are far more instructions than I’m going to cover here in this series. I’ve skipped over the floating point instructions, the SIMD instructions, and specialty instructions that I haven’t yet seen come out of the compiler. I’m also largely skipping over the instructions that are not part of the core instruction set but are available only in optional extensions.

Here are a few that are still interesting, even if I haven’t seen the compiler generate them.

    ; count leading zeroes (high order bits)
    clz     Rd, Rm          ; Rd = number of leading zeroes in Rm

    ; count leading sign bits (high order bits)
    cls     Rd, Rm          ; Rd = number of leading sign bits in Rm

    ; reverse bits in register
    rbit    Rd, Rm          ; Rd = Rm bitwise reversed

    ; reverse bytes in register
    rev     Rd, Rm          ; Rd = Rm bytewise reversed

    ; reverse bytes in each halfword
    rev16   Rd, Rm

    ; reverse bytes in each word
    rev32   Rd, Rm

    ; reverse bytes in doubleword
    ; (pseudo-instruction, equivalent to rev with 64-bit register)
    rev64   Rd, Rm

A few miscellaneous bit-fiddling instructions. The reversal instructions are primarily for changing data endianness. AArch64 lost the `REVSH` instruction from AArch32.

The next few instructions provide multiprocessing hints.

    ; yield to other threads
    yield

    ; wait for interrupt (privileged instruction)
    wfi

The `YIELD` instruction is a hint to multi-threading processors that the current thread should be de-prioritized in favor of other threads. You typically see this instruction dropped into spin loops, via the intrinsic `__yield()`.

The `WFI` instruction instructs the processor to go into a low-power state until an interrupt occurs. There are other instructions related to “events” which I won’t bother going into.

The next few instructions are for communicating with the operating system:

        hlt     #imm16      ; halt
        svc     #imm16      ; system call
        brk     #imm16      ; software breakpoint
        udf     #imm16      ; undefined opcode

The instructions carry a 16-bit immediate that the operating system can choose to use for whatever purpose it desires.

The undefined opcode is a range of instructions from `0x00000000` through `0x0000ffff` that are architecturally set aside as permanently undefined instructions.¹

Windows uses `BRK` for special operations.

        brk     #0xf000     ; breakpoint
        brk     #0xf001     ; assertion failure
        brk     #0xf002     ; debug service
        brk     #0xf003     ; fastfail
        brk     #0xf004     ; divide by zero

The divide-by-zero breakpoint is emitted by the compiler if it detects a zero denominator.

```
    cbnz    w0, @F          ; jump if denominator is nonzero
    brk     #0xf004         ; oops: manually raise div0 exception
@@: sdiv    w0, w1, w2      ; signed divide
```

And of course, we have this guy:

    nop

The `NOP` instruction does nothing but occupy space. Use it to pad code to meet alignment requirements, but do not use it for timing.

Now that we have the basic instruction set under our belt, we’ll look at the calling convention next time.

¹ This means that zero encodes `udf #0`, which will trap on an invalid instruction. This is different from classic ARM, where zero encodes `andeq r0, r0, r0` which is functionally a nop, and Thumb-2, where zero is the `movs r0, r0` instruction, which is a mostly-nop except that it sets flags. Personally, I’m a big fan of having zero encode an invalid instruction. It helps post-mortem debugging a lot.

# 20: The classic calling convention

[August 23rd, 2022](https://devblogs.microsoft.com/oldnewthing/20220823-00/?p=107041)

For AArch64, Windows employs two calling conventions. One is for classic 64-bit ARM code and the other (named ARM64EC) is for 64-bit ARM code that is intended to interoperate with x64 emulation. The EC stands for “Emulation Compatible”. We’ll look at the ARM64EC calling convention later.

The classic calling convention follows [the Procedure Call Standard for the ARM 64-bit Architecture](https://static.docs.arm.com/100986/0000/abi_sve_aapcs64_100986_0000_00_en.pdf). This is a rather lengthy document, [summarized on MSDN](https://docs.microsoft.com/en-us/cpp/build/arm64-windows-abi-conventions?view=msvc-160), and which I will further simplify here. If you need to dig into the details for weirdo edge cases, go to the other documents.

Integer and pointer parameters are passed in x0 through x7, and floating point parameters go into v0 through v7.

If a parameter does not fill its assigned register or memory, then the value goes into the low-order bits and the upper bits are _uninitialized_.

If a parameter is a large structure (larger than 16 bytes), then it is passed by address. Small structures are passed by value, packed into integer registers. (Exception: If the small structure consists entirely of floats or entirely of doubles, then it is passed in floating point registers, one for each member.)

Each parameter is assigned the next available register for its value class (integer/pointer or floating point). Since the value goes into the low-order bits, this means that floats are effectively passed in s# and doubles in d#.

If a parameter is a 128-bit integer, it consumes an even/odd register pair. This may force an odd-numbered integer register to be skipped.

There is no backfilling, as occurred on AArch32. If a floating point register is used to hold a float, the remaining bits are left unused and cannot be used to hold a later float parameter.

If you run out of registers for a particular value class, future parameters go onto the stack. However, parameters of the other value class can still go into registers if registers are still available.

If a structure does not fit entirely in registers, then it goes completely on the stack.

There is no parameter home space on the stack. At function entry, the first stack-based parameter is stored directly at the top of the stack.

The return value is placed in x0/x1 or v0/v1, depending on its value class. Again, if the return value doesn’t fill the output register, the unused bits are left uninitialized. If the return value doesn’t fit in two registers, then the caller passes as a secret first parameter a pointer to a block of memory that receives the return value.

All stack parameters are caller-clean. In practice, instead of cleaning the stack after every call, the caller preadjusts the stack pointer in its prologue to reserve space for all outbound stack-based parameters and just reuses the space for each function call, doing the cleanup in the epilogue.

Here are some examples:

```c
void f(int8_t a, int64_t b, int16_t c);

    ; x0[ 7:0] = a
    ; x1[63:0] = b
    ; x2[15:0] = c
```

The parameters that are smaller than a 64-bit register occupy the low-order bits of the 64-bit register, and the upper bits are garbage. The recipient may not assume that the upper bits are the zero-extension or sign-extension of the formal parameter.

```c
void f(float a, int b, double c, float d)

    ; s0       = a
    ; x0[31:0] = b
    ; d1       = c
    ; s2       = d
```

Notice that parameter b goes into x0 since it is the first integer/pointer parameter. The fact that s0 was taken by a is irrelevant.

Note also that parameter d goes into s2 rather than sneaking into the unused upper bits of v0.

Since integer/pointer and floating point parameters are allocated independently, you can have multiple signatures that all use the same underlying calling convention.

```c
void f(int i1, float f1);
void f(float f1, int i1);
```

In the next example, the structure `T` is a so-called _homogeneous floating-point aggregate_: It consists of a series of identical floating point types. It therefore is passable in floating point registers.

```c
struct T { float x; float y; float a[2]; };
void f(T t1, float f1, T t2, float f2, int i);

    ; s0 = t1.x
    ; s1 = t1.y
    ; s2 = t1.a[0]
    ; s3 = t1.a[1]
    ; s4 = f
    ; t2 on the stack
    ; f2 on the stack
    ; w0 = i
```

The first parameter t1 is passed in registers s0 through s3. Next comes a float, which goes into s4. And then comes another `T`, but there are not enough registers remaining, so t2 goes onto the stack. Note that f2 also goes on the stack; it does not backfill into s5. On the other hand, we haven’t run out of integer registers, so i can get passed in the low 32 bits of x0.

Variadic functions follow a different set of register assignment rules: Floating point registers are not used by variadic functions. All floating point parameters are passed as if they were integer parameters: A single-precision floating point parameter is passed as if it were a 32-bit integer, and a double-precision floating point parameter is passed as if it were a 64-bit integer. This rule applies even to the non-variadic parameters.

Next time, we’ll look at how these parameter passing rules are implemented in code.

# 21: Classic function prologues and epilogues

[August 24th, 2022](https://devblogs.microsoft.com/oldnewthing/20220824-00/?p=107043)

Classic function prologues in Windows on AArch64 follow a common pattern. I’ll present the full prologue, and then we’ll take it apart instruction by instruction.

    ; return address protection
    pacibsp

    ; saving registers
    stp     fp, lr, [sp, #-0x30]!
    stp     x19, x20, [sp, #0x10]
    str     x21, [sp, #0x20]

    ; establishing frame chain
    mov     fp, sp

    ; initializing [GS cookie](https://docs.microsoft.com/en-us/cpp/build/reference/gs-buffer-security-check)
    bl      __security_push_cookie

    ; local variables and outbound parameters
    sub     sp, sp, #0x80

The prologue breaks up into five sections, as marked off by comments above.

On entry to the function, we have this:

![raymond_chen_part21_entry_stack](../../image/raymond_chen_part21_entry_stack.png)

The first order of business is to apply return address protection.

Next, we save nonvolatile registers. We build the next stack frame by pushing fp and lr onto the stack into adjacent locations. The frame pointer and link register are always stored next to each other because that’s what stack walking requires. The “push” onto the stack is done by using a pre-incrementing store,¹ so that the stack pointer is adjusted, and then the values written to the adjusted stack pointer.

Let’s walk through that “push” again:

    stp     fp, lr, [sp, #-0x30]!

The effective address is sp − `0x30`, which is `0x30` bytes below the current stack pointer. At that location, we store the fp and lr registers, and then the effective address is written back to the base register sp.

![raymond_chen_part2_stack_frame1](../../image/raymond_chen_part2_stack_frame1.png)

The next instruction stores the x19 and x20 registers into the register save area we just created.

    stp     x19, x20, [sp, #0x10]

![raymond_chen_part2_stack_frame2](../../image/raymond_chen_part2_stack_frame2.png)

And the last instruction in the set saves the lone x21 register.

    str     x21, [sp, #0x20]

![raymond_chen_part2_stack_frame3](../../image/raymond_chen_part2_stack_frame3.png)

- ! The stack must remain 16-byte aligned, which means that space must be reserved in multiples of 2 registers. We have an odd number of registers to save, so one of the spaces we reserved for the register save area goes to waste. (In theory, the compiler could decide to use it to record a local variable, but in practice it doesn’t.)

The second part of the prologue re-establishes the frame chain.

    ; link this frame onto the frame chain
    mov     fp, sp

![raymond_chen_part2_stack_frame4](../../image/raymond_chen_part2_stack_frame4.png)

If the function contains a stack-based array, then the prologue inserts the [GS cookie](https://docs.microsoft.com/en-us/cpp/build/reference/gs-buffer-security-check) onto the stack so that a buffer overflow from the stack-based array is likely to corrupt the cookie before it gets to the saved return address.

    bl      __security_push_cookie

Even though the cookie is only the size of a register, the function pushes 16 bytes onto the stack due to the requirement that the stack remain 16-byte aligned.

The cookie management functions use the xip0 and xip1 registers to do the work of calculating or validating the cookie. These registers are volatile and are assumed to be modified by any branch instruction, and we used a branch instruction to get to the start of the prologue, so we know that xip0 and xip1 cannot be used to pass information from the caller to the callee, not even for a nonstandard calling convention.

Finally, the prologue allocates space for stack-based local variables and outbound parameters.

    sub     sp, sp, #0x80

We then reach the function body with this stack layout:

![raymond_chen_part2_stack_frame5](../../image/raymond_chen_part2_stack_frame5.png)

When the function returns, the above steps are reversed.

    add     sp, sp, #0x80           ; discard local stack area
    bl      __security_pop_cookie   ; validate and pop GS cookie
    ldr     x21, [sp, #0x20]        ; restore register
    ldp     x19, x20, [sp, #0x10]   ; restore registers
    ldp     fp, lr, [sp], #0x30     ; restore register and pop
    autibsp                         ; validate return address
    ret                             ; return

The final `ldp` uses the post-increment addressing mode so that the stack pointer is increased by `0x30` after the registers are loaded.

Restoring the fp register unlinks the current stack frame from the frame chain. And restoring the lr register puts the return address back into lr, which we validate, and then use in the `ret` instruction to return to the caller.²

Not all of these steps will be present in all function prologues. A function that has no stack-based local variables or outbound parameters will not create a local stack area. A function that has no stack-based arrays will not create a GS cookie. And a lightweight leaf function won’t even bother saving any registers or protecting the return address.

Next time, we’ll look at special cases that will diverge from this traditional prologue/epilogue pattern.

¹ Though since the offset is negative, you can think of it as a pre-_decrementing_ store.

² In AArch64, the program counter pc is not a general-purpose register, so you don’t see the trick popular in AArch32 where the return address is popped into the pc register to return to the caller. For AArch64, we see the more traditional pattern of restoring the return address into lr and then explicitly returning to it.

# 22: Other kinds of classic prologues and epilogues

[August 25th, 2022](https://devblogs.microsoft.com/oldnewthing/20220825-00/?p=107050)

Last time, we looked at traditional classic function prologues in Windows on AArch64. But there are variations.

For variadic functions, there is a small adjustment to the traditional prologue: The top of the register save area contains spill space for the variadic register parameters. The variadic register parameters are at the top so that they nestle directly against the stack-based parameters, so that the entire variadic parameter list can be accessed uniformly in memory.

For example, a function whose prototype is

```c
int something(int a, int b, ...);
```

could have a prologue that goes something like

    ; return address protection
    pacibsp

    ; saving registers + variadic parameters
    stp     fp, lr, [sp, #-0x50]!
    str     x19, [sp, #0x10]
    stp     x2, x3, [sp, #0x20]     ; variadic registers go here
    stp     x4, x5, [sp, #0x30]     ; variadic registers go here
    stp     x6, x7, [sp, #0x40]     ; variadic registers go here

    ; establishing frame chain
    mov     fp, sp

    ; initializing [GS cookie](https://docs.microsoft.com/en-us/cpp/build/reference/gs-buffer-security-check)
    bl      __security_push_cookie

    ; local variables and outbound parameters
    sub     sp, sp, #0x80

for a combined stack layout of

![raymond_chen_part22_variadic_stack](../../image/raymond_chen_part22_variadic_stack.png)

There is no change to the epilogue because variadic inbound register parameters don’t need to be preserved across the call.

Another type of function that has a different prologue and epilogue is the lightweight leaf function. This is a function that does not catch any exceptions, does not use any stack (beyond the stack space provided by inbound stack-based parameters), and does not modify any nonvolatile registers. These functions do not need to set up a stack frame or declare exception unwind codes. Conversely, the operating system assumes that any function that lacks exception unwind codes is a lightweight leaf function.¹ If the operating system needs to unwind an exception that occurs in a lightweight leaf function, it just unwinds to the address held in the lr register without updating any registers.

A third category of function is the shrink-wrapped function. This function starts out with a minimal stack frame (possibly none, posing as a lightweight leaf function), but conditionally optionally expands to a full stack frame. This is typically used for functions that have a fast early-exit.

And of course, for any of these functions, the `RET` could turn into a `B` or `BR` if a tail call optimization is in effect. Since the calling convention is caller-clean with many register-based parameters, tail call optimization doesn’t require the tail-called function to have an identical signature as the calling function. The tail call is in play as long as the tail-called function’s stack parameter size is less than or equal to the stack parameter size of the calling function.

Okay, so that’s the prologue and epilogue. Next time, we’ll look at some code patterns you’ll see in the function body itself.

¹ This clause always catches out people who are trying to write Windows programs in assembly language. If you fail to declare unwind codes, then the operating system assumes you are a lightweight leaf function: It assumes that the return address is in the lr register, and it will continue stack walking at whatever address happens to be in that register, with whatever stack happens to be active, and with whatever values happen to be in the nonvolatile registers. This prevents the exception handlers installed by outer frames from running, or at least from running correctly. If you’re lucky, the program is declared “corrupted, possible malware” by the kernel when it notices that the frame chain is nonsense. If you’re not lucky, the handler is called with invalid registers and an invalid stack, and things spiral out of control. And if you’re super-unlucky, an attacker may be able to use this for a remote code execution attack.

# 23: Common patterns

[August 26th, 2022](https://devblogs.microsoft.com/oldnewthing/20220826-00/?p=107059)

Let’s look at some common patterns in compiler-generated code. We’ll start with a simple function call.

```c
extern DWORD CreateWidget(WIDGETINFO const* info, int flags, HWIDGET* widget);
extern WIDGETINFO c_info;

if (CreateWidget(&c_info, WidgetFlags::FailIfExists,
                 &widget) != NO_ERROR) ...
```

    mov     w1, #1          ; WidgetFlags::FailIfExists
    adrp    x0, unrelated_global ; top 52 bits of pointer to c_info
    add     x0, x0, #0x320  ; lower 12 bits of pointer to c_info
    add     x2, sp, #0x40   ; x2 -> widget
    bl      CreateWidget    ; call it
    cbnz    w0, error       ; branch if nonzero return value

The parameters are loaded into the x0 through x2 registers, though not necessarily in that order. In this case, w1 is the flags parameter, and it gets a hard-coded constant.

The info parameter is a pointer to a global, so we use the `ADRP` + `ADD` sequence to get its address. Note that the name of the `c_info` variable appears nowhere in the disassembly. We just have to realize that `c_info` is `0x320` bytes after `unrelated_global`.

The last parameter is a pointer to a local variable, so we calculate its address by adding the appropriate offset to the stack pointer.

After the function returns, we branch if it returned a nonzero value in w0, which is the return value register for 32-bit integers.

If `Create­Widget` is a naïvely-imported function, then that `BL` will call the import stub, which looks like this:

```asm
CreateWidget:
    adrp        xip0, _imp_ResetDoodad
    ldr         xip0, [xip0, #0x8E8]
    br          xip0
```

This is an import stub that uses the xip0 scratch register to look up the import address entry for `_imp_CreateWidget` by loading the doubleword that is `0x8E8` bytes after `_imp_ResetDoodad`. Again, since we are building the address in two parts, the actual destination variable is not visible in the disassembly.

If the `Create­Widget` function had been declared with `__declspec(dllimport)`, then the compiler would call indirectly through the import address table:

    mov     w1, #1          ; WidgetFlags::FailIfExists
    adrp    x0, unrelated_global ; top 52 bits of pointer to c_info
    add     x0, x0, #0x320  ; lower 12 bits of pointer to c_info
    add     x2, sp, #0x40   ; x2 -> widget

    adrp    x8, _imp_ResetDoodad
    ldr     x8, [x8, #0x8E8] ; load CreateWidget function pointer
    blr     x8              ; call it

    cbnz    w0, error       ; branch if nonzero return value

Virtual method calls also require obtaining the destination function pointer at runtime, this time from the vtable.

```cpp
p->method(42);
```

    ; assume x19 holds "p"

    mov     x0, x19         ; x0 = this
    ldr     x8, [x19]       ; x8 -> vtable
    mov     w1, #42         ; parameter 1
    ldr     x8, [x8, #8]    ; load function pointer for p->method
    br      x8              ; call it

If control flow guard is active, then there will be a call to validate the call target before using it.

    ldr     x8, [x19]       ; x8 -> vtable
    ldr     x20, [x8, #8]   ; x20 = function pointer for p->method
    adrp    x8, unrelated_symbol+0x4280 ; page that contains __guard_check_icall_fptr
    ldr     x8, [x8, #0x820] ; x8 -> __guard_check_icall_fptr
    mov     x15, x20        ; x15 = address to check
    
    mov     x0, x19         ; x0 = this
    mov     w1, #42         ; parameter 1
    br      x20             ; call the function

The `__guard_check_icall_fptr` function uses a nonstandard calling convention: It takes the pointer to be checked in the x15 register instead of x0.

The last interesting code generation is the table-based dispatch for dense switch statements.

    ; switch on value in w19
    cmp     w19, #9         ; beyond end of table?
    bhi     do_default      ; Yes, then go to default case
    adr     x9, switch_table
    ldrsw   x8, [x9, w19 uxtw #2] ; load offset from table
    adr     x9, some_code   ; some code address in the middle of the cases
    add     x8, x9, x8, lsl #2 ; move forward by this many instructions
    br      x8              ; and jump there

First, we reject values which don’t correspond to an entry in our table. In more complex scenarios, the `BHI` might take us to code that tests some straggler values, or possible even tests a different jump table.

If the value has an entry in our switch table, we use `ADR` to get the address of the table, which is stored in the code segment somewhere nearby (probably after the end of the function). Then we use `LDRSW` to load a signed word from the table, using the value in w19 as an unsigned index, shifted left by 2, which makes it a word index.

Okay, so we now have an offset loaded from the table.

Next, we set x9 to point to some code and use the offset as an instruction count (shift left by 2 since each instruction is 4 bytes) relative to the code address. That produces a new code address which we branch to.

Depending on how much code exists in each of the cases, the jump table could be a table of bytes, halfwords, or (in this case) words.

Sometimes the compiler is super-clever, and it puts the jump table close to the code. That way, it doesn’t need to load an anchor code address. _The jump table itself serves as the anchor_.

    ; switch on value in w19
    cmp     w19, #9         ; beyond end of table?
    bhi     do_default      ; Y: then go to default case
    adr     x9, switch_table
    ldrsw   x8, [x9, w19 uxtw #2] ; load offset from table
    ;   don't need to reload x9
    add     x8, x9, x8, lsl #2 ; move forward by this many instructions relative to table
    br      x8              ; and jump there

In principle, the compiler could have a jump table of code pointers rather than a jump table of instruction offsets. Although it costs an extra instruction or two (to add the offset to an anchor code address), it does allow for a smaller table, since each entry is only a word, or possibly as small as a byte. It also makes the code position-independent, which means fewer relocations are needed.

We’ll wrap up the series with the traditional line-by-line walkthrough of a simple function.

# 24: Code walkthrough

[August 29th, 2022](https://devblogs.microsoft.com/oldnewthing/20220829-00/?p=107066)

As is traditional, I wrap up the processor overview series with an annotated walkthrough of a simple function. Here’s the function again:

```c
extern FILE _iob[];

int fclose(FILE *stream)
{
    int result = EOF;

    if (stream->_flag & _IOSTRG) {
        stream->_flag = 0;
    } else {
        int index = stream - _iob;
        _lock_str(index);
        result = _fclose_lk(stream);
        _unlock_str(index);
    }

    return result;
}
```

Here we go.

This function takes a single pointer parameter, which is therefore passed in the x0 register. No parameters are passed on the stack.

```c
; int fclose(FILE *stream)
```

    stp     x19, x20, [sp,#-0x20]!
    str     x21, [sp,#0x10]
    stp     fp, lr, [sp,#-0x10]!
    mov     fp, sp

We start with the function prologue, which creates the stack frame and saves nonvolatile registers that we will be using inside the function.

The first instruction reserves 32 bytes of stack and stores x19 and x20 into the first two slots. The pre-increment addressing mode (signaled by the exclamation point) updates the base register sp with the effective address, so this both stores the registers to memory as well as moving the stack pointer.

The second instruction stores the x21 variable into the memory that follows x20. The last 8 bytes are not used; they were allocated in order to preserve 16-byte stack pointer alignment.

The third instruction pushes the frame pointer and link register into the stack. Notice that this function adjusted the stack pointer twice. I’m not sure how the compiler decides whether to reserve stack space all at once, or whether to reserve it little by little, like we did here.

After all the registers have been stored, we set fp to the current stack pointer, which makes it point to where we stored the previous fp, thereby linking a new node onto the chain of stack frames.

Now that the prologue is out of the way, we can start with the function body.

    mov     x20, x0             ; x20 = stream

The compiler takes the stream parameter, which was received in x0, and saves it in the nonvolatile register x20 so it can be preserved across function calls.

```c
; int result = EOF;
; if (stream->_flag & _IOSTRG) {
```

    ldr     w8, [x20, #0xC]     ; w8 = stream->_flag
    mov     w21, #-1            ; w21 = EOF
    tbz     x8, #6, nostring    ; branch if _IOSTRG bit is zero

The work for the next two lines of code are interleaved. The compiler appears to have chosen to use w21 to hold the `result` variable, so it initializes it to `-1`. The disassembler shows it as a `MOV`, but the raw instruction is really a `MOVN w21, #0, LSL #0`.

The initialization of the `result` variable is sandwiched between the test for the `_IOSTRG` bit. We load the value of `_flag` into the w8 register and test bit 6, which is the bit that corresponds to `_IOSTRG`, branching if the bit is clear (test bit zero).

```c
;    stream->_flag = 0;
; } else {
```

    str     wzr, [x20, #0xC]    ; set _flag to zero
    b       done                ; end of "true" branch

If the branch is not taken, we fall through and store a 32-bit zero to `_flag`. That’s the end of the “true” branch.

```c
;   int index = stream - _iob;
```

```asm
nostring:
    adrp    x8, sample+0x2000   ; load high bits of pointer
    add     x8, x8, #0x0180     ; x8 -> _iob
    sub     x9, x20, x8         ; calculate byte offset
    asr     x19, x9, #4         ; x19 = convert to element offset
```

In the “false” branch, we calculate the stream index. First, we load up the address of the `_iob`. This takes two instructions, the first to load up the page that holds the `_iob` variable, and the second to find the `_iob` within that page.

Subtract the `_iob` from the `stream` to get the byte offset, and convert it to an index by dividing by the size of a single `FILE`, which happens to be 16, so dividing can be done by shifting. The index is kept in x19.

```c
;   _lock_str(index);
```

    mov     w0, w19             ; parameter is the index
    bl      _lock_str

The index is the sole parameter to `_lock_str`, so we put it into w0 and call the function.

```c
;   result = _fclose_lk(stream);
```

    mov     x0, x20             ; parameter is the stream
    bl      _fclose_lk          ; call _fclose_lk
    mov     w21, w0             ; save the result

Next up is calling `_fclose_lk` with the stream as the parameter. We save the return value into w21 which represents the `result` variable.

```c
;   _unlock_str(index);
; }
```

    mov     w0, w19             ; parameter is the index
    bl      _unlock_str

Unlocking the string is done by index, which is fortunately still sitting around in the w19 register.

```c
; return result;
```

```asm
done:
    mov     w0, w21
```

The function return value goes into x0, so we move w21 (representing `result`) into the lower 32 bits of the x0 register.

```c
; }
```

```asm
    ldp     fp, lr, [sp], #0x10
    ldr     x21, [sp, #0x10]
    ldp     x19, x20, [sp], #0x20
    ret
```

And we’re done. Now it’s time to clean up. We pop off the previous frame pointer and return address, the restore and pop the other nonvolatile registers we had saved. Finally we perform a `ret` to jump back to the return address in lr.

When I do these walkthrough, I look to see if there was anything I could do to tighten up the code. The interesting thing that the compiler failed to recognize is that the lifetimes of `result` and `stream` do not overlap in any meaningful way, so they could share the same register. This reduces the number of registers by one, which saves 16 bytes of stack since we no longer need to save x21.

Another trick is to fold the `asr` into the `mov` instruction that sets up the `index` parameter, saving an instruction.

```c
; int fclose(FILE *stream)
```

```asm
    stp     x19, x20, [sp,#-0x10]!  ; NEW! Need only 0x10 bytes
                                    ; NEW! Don't need to save x21
    stp     fp, lr, [sp,#-0x10]!
    mov     fp, sp

    mov     x20, x0             ; x20 = stream
```

```c
; int result = EOF;
; if (stream->_flag & _IOSTRG) {
```

```asm
    ldr     w8, [x20, #0xC]     ; w8 = stream->_flag
    tbz     x8, #6, nostring    ; branch if _IOSTRG bit is zero
```

```c
;    stream->_flag = 0;
; } else {
```

```asm
    str     wzr, [x20, #0xC]    ; set _flag to zero
                                ; NEW! "stream" is dead, so
                                ;      w20 now represents "result"
    mov     w20, #-1            ; result = EOF
    b       done                ; end of "true" branch
```

```c
;   int index = stream - _iob;
```

```asm
nostring:
    adrp    x8, sample+0x2000   ; load high bits of pointer
    add     x8, x8, #0x0180     ; x8 -> _iob
    sub     x19, x20, x8        ; calculate byte offset (x19)
```

```c
;   _lock_str(index);
```

```asm
                                ; NEW! Convert byte offset to index
                                ;      on the fly
    asr     w0, w19, #4         ; parameter is the index
    bl      _lock_str
```

```c
;   result = _fclose_lk(stream);
;   _unlock_str(index);
; }
```

```asm
    mov     x0, x20             ; parameter is the stream
    bl      _fclose_lk          ; call _fclose_lk

                                ; NEW! "stream" is dead, so
                                ;      w20 now represents "result"
    mov     w20, w0             ; save the result

                                ; NEW! Convert byte offset to index
                                ;      on the fly
    asr     w0, w19, #4         ; parameter is the index
    bl      _unlock_str
```

```c
; return result;
```

```asm
done:
    mov     w0, w20
```

```c
; }
```

```asm
    ldp     fp, lr, [sp], #0x10
                                ; NEW! Don't need to restore x21
    ldp     x19, x20, [sp], #0x10
    ret
```

This is really just recreational optimization at this point. The extra few instructions in the compiler-generated code is not going to be noticeable here, seeing as the `fclose` function is probably going to do things like close file handles, which are far more expensive than just a few instructions.

This concludes our quick overview of the ARM processor in 64-bit mode. Now when you have to look at a crash dump on an ARM64 system, you might have a clue about what you’re looking at.

# 25. The ARM64EC ABI

[August 30th, 2022](https://devblogs.microsoft.com/oldnewthing/20220830-00/?p=107069)

I mentioned that Windows has a second ABI for AArch64 named ARM64EC. The “EC” stands for “Emulation Compatible”, and its purpose is to [make it easier for ARM64 and x86-64 code to coexist within a single process](https://blogs.windows.com/windowsdeveloper/2021/06/28/announcing-arm64ec-building-native-and-interoperable-apps-for-windows-11-on-arm/).

The idea here is that you have a program written for x86-64, and you’re porting it to 64-bit ARM, but you can’t or don’t want to do a complete port. You might not be able to do a complete port because some of the libraries you’re using are available only for x86-64 and x86-32. And you may not want to do a complete port because the performance of the x86-64 emulator on 64-bit ARM systems is good enough for most of your usage scenarios, but there are a few performance-critical functions that you want to recompile as 64-bit ARM to avoid the emulation overhead. Or maybe your program has a plug-in model, and you want to be able to load plug-ins that were written for x86-64. Those plug-ins will run under emulation, but the rest of your program runs natively as AArch64.

What you do is you port some of your program to 64-bit ARM and leave the rest in x86-64. The x86-64 parts run in the emulator, and the AArch64 parts run natively.

The design of ARM64EC aligns the AArch64 conventions to match the x86-64 conventions, in order to minimize the mismatch at the architecture boundaries.

One way to reduce the mismatch is to assign each AArch64 register a buddy x86-64 register. The AArch64 register uses its buddy’s slot in the `CONTEXT` structure, so that an x86-64 `CONTEXT` can be used to hold either an x86-64 context or an AArch64 context.

|AArch64|x86-64|Notes|
|---|---|---|
|x0|rcx|Function parameter 1|
|x1|rdx|Function parameter 2|
|x2|r8|Function parameter 3|
|x3|r9|Function parameter 4|
|x4|r10||
|x5|r11||
|x6|fp(1)|Bottom 64 bits of fp(1)|
|x7|fp(2)|Bottom 64 bits of fp(2)|
|x8|rax|Return value|
|x9|fp(3)|Bottom 64 bits of fp(3)|
|x10|fp(4)|Bottom 64 bits of fp(4)|
|x11|fp(5)|Bottom 64 bits of fp(5)|
|x12|fp(6)|Bottom 64 bits of fp(6)|
|x13||Off-limits|
|x14||Off-limits|
|x15|fp(7)|Bottom 64 bits of fp(7)|
|x16|fp(0..3)|High 16 bits of fp(0) to f(3)|
|x17|fp(4..7)|High 16 bits of fp(4) to f(7)|
|x18||TEB|
|x19|r12||
|x20|r13||
|x21|r14||
|x22|r15||
|x23||Off-limits|
|x24||Off-limits|
|x25|rsi||
|x26|rdi||
|x27|rbx||
|x28||Off-limits|
|fp|rbp||
|lr|fp(0)|Bottom 64 bits of fp(0)|
|sp|rsp||
|pc|rip||
|Flags|Flags||
|v0..v15|xmm0..xmm15||
|v16..v31||Off-limits|

There are some sneaky tricks happening here.

The classic 8087 floating point registers are 80-bit values, so they end up split into chunks. The lower-order 64 bits map to the buddy AArch64 register, and the upper 16 bits are gathered in groups of four to form a 64-bit value that gets stored in a helper register.

The AArch64 integer register mappings are chosen so that they have the same register preservation policies as their x86-64 buddies. For example, x19 is a preserved register in the classic ARM calling convention, and its buddy r12 is a preserved register in the x86-64 calling convention.

There are a few extra AArch64 registers that do not have an x86-64 buddy. These registers are off-limits to ARM64EC code. Do not use them, because their values are not preserved across context switches or asynchronous exceptions. (There’s nowhere to save them!)

Notice that the classic AArch64 calling convention uses r0 to hold both the first integer parameter as well as the return value, whereas x86-64 uses different registers for those two purposes. This means that the match is imperfect, and we’ll have to do some extra work later to get the return values to line up.

Okay, so that aligns the registers. The next rule is that ARM64EC follows x86-64 data alignment rules. This makes structures binary-compatible between the two.

A third rule is that when an ARM64EC function calls an x86-64 function or vice versa, the call goes through a “thunk” that manages the last bit of mismatch between the two architectures. For example, the exit thunk for returning from x86-64 code to AArch64 code will move r8 (buddy to rax) to r0, so that the return value is in a place that AArch64 code expects.

That’s the whirlwind tour of ARM64EC. There’s a lot more, but those are the parts you will notice when you’re debugging compiler-generated code. For even more details about ARM64EC, you can read [Understanding Arm64EC ABI and assembly code](https://docs.microsoft.com/en-us/windows/arm/arm64ec-abi) on docs.microsoft.com.

**Bonus chatter**: When you compile your code as ARM64EC, [the architecture preprocessor symbols will say that you are compiling for x86-64](https://techcommunity.microsoft.com/t5/windows-kernel-internals-blog/getting-to-know-arm64ec-defines-and-intrinsic-functions/ba-p/2957235 "Getting to Know ARM64EC: #Defines and Intrinsic Functions"). There’s a reason for this. See the linked article for the answer.

**Bonus reading**: [Arm64EC is now officially supported by the Microsoft Visual C++ compiler](https://devblogs.microsoft.com/cppblog/official-support-for-arm64ec-is-here/ "Official Support for Arm64EC is Here").
