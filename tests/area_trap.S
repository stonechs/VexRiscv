# Hold MTIP high in the testbench. The handler must mask it, observe the
# correct cause and resume the interrupted stream with MRET exactly once.
.section .text.start,"ax",@progbits
.global _start
_start:
    j start
.org 0x20
handler:
    auipc t0, 0
    li t1, 0x20
    bne t0, t1, fail
    csrw mie, zero
    csrr t0, mcause
    li t1, 0x80000007
    bne t0, t1, fail
    addi s2, s2, 1
    mret
start:
    li s1, 0
    li s2, 0
    li t0, 0x80
    csrw mie, t0
    csrsi mstatus, 8
    .rept 120
    addi s1, s1, 1
    .endr
    li t0, 120
    bne s1, t0, fail
    li t0, 1
    bne s2, t0, fail
    csrr t0, mstatus
    andi t0, t0, 8
    beqz t0, fail

    # Exercise the JALR low carry, high alias and architectural link PC.
    la t0, target
    li t1, 0x1fff
    add t0, t0, t1
    jalr ra, 1(t0)
link:
    j fail
target:
    la t0, link
    bne ra, t0, fail
    li t1, 0x80000001
    j finish
fail:
    li t1, 0x40000001
finish:
    li t0, 0x2000
    sw t1, 0(t0)
    j finish
