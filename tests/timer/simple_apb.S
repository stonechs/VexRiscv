.section .text.start,"ax",@progbits
.global _start
_start:
    li s0, 0xe0000000
    li s1, 0xf0000000
    li s2, 0xd0000000
    li t0, 1
    sw t0, 4(s1)
    sw zero, 4(s0)
    lw t1, 24(s0)
    bnez t1, fail
    sw zero, 0(s0)
    li t2, 80
1:  addi t2, t2, -1
    bnez t2, 1b
    lw t3, 24(s0)
    beqz t3, fail
    sw t0, 24(s0)
    lw t4, 24(s0)
    bltu t4, t3, fail
    lw t5, 4(s1)
    bne t5, t0, fail
    lw t6, 24(s2)
    bnez t6, fail
    sw zero, 4(s0)
    lw t1, 24(s0)
    bnez t1, fail
    li t1, 0x80000001
    j finish
fail:
    li t1, 0x40000001
finish:
    li t0, 0x2000
    sw t1, 0(t0)
2:  j 2b
