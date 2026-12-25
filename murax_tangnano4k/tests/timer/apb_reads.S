.section .text.start,"ax",@progbits
.global _start
_start:
    li s0, 0xe0000000
    li s1, 0xf0000000
    li s2, 0xd0000000
    li t0, 1
    sw t0, 4(s1)
    # Run Timer A to a known nonzero limit, with auto-clear disabled.
    li t1, 0x35
    sw t1, 16(s0)
    sw t0, 12(s0)
    li t2, 80
1:  addi t2, t2, -1
    bnez t2, 1b
    # A cycle read is the only access that should return a nonzero high half.
    lw t3, 24(s0)
    lw t4, 20(s0)
    lw t5, 24(s0)
    lw t6, 4(s1)
    srli t3, t3, 16
    srli t5, t5, 16
    bne t3, t1, fail
    bne t4, t1, fail
    bne t5, t1, fail
    bne t6, t0, fail
    lw t3, 24(s0)
    lw t4, 16(s0)
    lw t5, 24(s0)
    lw t6, 24(s2)
    bnez t4, fail
    bnez t6, fail
    li t1, 0x80000001
    j finish
fail:
    li t1, 0x40000001
finish:
    li t0, 0x2000
    sw t1, 0(t0)
2:  j 2b
