.section .text.start,"ax",@progbits
.option norvc
.option norelax
.global _start
.macro check reg, value, id
 li s0, \id
 li t6, \value
 bne \reg, t6, failed
.endm
_start:
 li s1, 0xf0020000
 li s2, 0xf0030000
 # Prescaler and Timer A limit registers retain 16 bits.
 li t0, 0x1234
 sw t0, 0(s1)
 lw t1, 0(s1)
 check t1, 0x1234, 1
 li t0, 0xabcd
 sw t0, 0x44(s1)
 lw t1, 0x44(s1)
 check t1, 0xabcd, 2
 sw zero, 0x40(s1)
 sw zero, 0x48(s1)
 lw t1, 0x48(s1)
 check t1, 0, 3
 # Fast prescaler and sample a fixed instruction loop.
 sw zero, 0(s1)
 li t0, 2
 sw t0, 0x40(s1)
 lw t1, 0x48(s1)
 li t2, 64
1: addi t2, t2, -1
 bne t2, zero, 1b
 lw t3, 0x48(s1)
 sub s3, t3, t1
 li s0, 4
 beq s3, zero, failed
 # Slow prescaler should produce fewer timer ticks.
 sw zero, 0x40(s1)
 li t0, 31
 sw t0, 0(s1)
 sw zero, 0x48(s1)
 li t0, 2
 sw t0, 0x40(s1)
 lw t1, 0x48(s1)
 li t2, 64
2: addi t2, t2, -1
 bne t2, zero, 2b
 lw t3, 0x48(s1)
 sub t4, t3, t1
 li s0, 5
 beq t4, zero, failed
 bgeu t4, s3, failed
 # Timer full, auto-clear, interrupt mask and acknowledge.
 sw zero, 0x40(s1)
 sw zero, 0(s1)
 li t0, 8
 sw t0, 0x44(s1)
 li t0, 1
 sw t0, 0x14(s1)
 li t0, 0x10002
 sw t0, 0x40(s1)
 li t2, 64
3: addi t2, t2, -1
 bne t2, zero, 3b
 lw t1, 0x10(s1)
 andi t1, t1, 1
 check t1, 1, 6
 sw zero, 0x40(s1)
 li t0, 1
 sw t0, 0x10(s1)
 lw t1, 0x10(s1)
 andi t1, t1, 1
 check t1, 0, 7
 # Timer B address range is unimplemented.
 li t0, 0x55aa
 sw t0, 0x50(s1)
 sw t0, 0x54(s1)
 sw t0, 0x58(s1)
 lw t1, 0x50(s1)
 check t1, 0, 8
 lw t1, 0x54(s1)
 check t1, 0, 9
 lw t1, 0x58(s1)
 check t1, 0, 10
 li t1, 0x80000001
 j done
failed:
 li t1, 0x40000000
 or t1, t1, s0
done:
 sw t1, 0(s2)
4: j 4b
