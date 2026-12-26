.section .text.start,"ax",@progbits
.global _start
_start:
    # Exercise CSR read/write suppression and immediate/register operands.
    csrw mie, zero
    csrr t0, mie
    bnez t0, fail
    li t1, 0x80
    csrrw t2, mie, t1
    bnez t2, fail
    csrrs t2, mie, zero
    bne t2, t1, fail
    csrrci t2, mstatus, 8
    csrr t3, mstatus
    andi t3, t3, 8
    bnez t3, fail
    csrsi mstatus, 8
    csrr t3, mstatus
    andi t3, t3, 8
    beqz t3, fail
    csrrc t2, mstatus, t1
    csrrci zero, mstatus, 8
    csrrsi t2, mie, 0
    bne t2, t1, fail
    csrrc t2, mie, t1
    bne t2, t1, fail
    csrr t2, mie
    bnez t2, fail
    csrrw zero, mstatus, zero
    csrrs t2, mstatus, zero
    andi t2, t2, 8
    bnez t2, fail
    .rept 120
    addi zero, zero, 0
    .endr
    li t1, 0x80000001
    j finish
fail:
    li t1, 0x40000001
finish:
    li t0, 0x2000
    sw t1, 0(t0)
    j finish
