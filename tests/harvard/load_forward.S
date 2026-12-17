    .section .text.start,"ax",@progbits
    .option norvc
    .option norelax
    .global _start
_start:
    la t0, values
    lw t1, 0(t0)
    add t2, t1, t1
    li t3, 0x01fefe02
    bne t2, t3, failed
    lb t1, 2(t0)
    add t2, zero, t1
    li t3, -1
    bne t2, t3, failed
    lbu t1, 3(t0)
    add t2, t1, zero
    li t3, 128
    bne t2, t3, failed
    lh t1, 2(t0)
    add t2, t1, zero
    li t3, 0xffff80ff
    bne t2, t3, failed
    lhu t1, 2(t0)
    add t2, zero, t1
    li t3, 0x80ff
    bne t2, t3, failed
    lw t1, 4(t0)
    jalr zero, 0(t1)
    j failed
target:
    li t1, 0x80000001
    j done
failed:
    li t1, 0x40000001
done:
    li t0, 0xf0030000
    sw t1, 0(t0)
1:  j 1b
    .balign 4
values:
    .word 0x80ff7f01
    .word target
