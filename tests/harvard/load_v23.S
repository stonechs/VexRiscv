    .section .text.start,"ax",@progbits
    .option norvc
    .option norelax
    .global _start
_start:
    # A predicted JAL follows a backward branch stalled on its operand.
    # Check the JAL link PC after the stall.
    j branch_test
branch_target:
    jal ra, verify_link
resume:
    j after_branch_test
branch_test:
    li s2, 2
    li a5, 101
    bne s2, a5, branch_target
    j failed
verify_link:
    la t0, resume
    bne ra, t0, failed
    jalr zero, 0(ra)
after_branch_test:
    la t0, scratch
    li t1, 0x12345678
    sw t1, 0(t0)
    li t1, 0xab
    sb t1, 1(t0)
    li t1, 0xcdef
    sh t1, 2(t0)
    lw t2, 0(t0)
    li t3, 0xcdefab78
    bne t2, t3, failed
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
    .section .data
    .balign 4
values:
    .word 0x80ff7f01
    .word target

    .balign 4
scratch: .word 0
