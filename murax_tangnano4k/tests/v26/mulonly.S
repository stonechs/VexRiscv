    .section .text.start,"ax",@progbits
    .option norvc
    .option norelax
    .global _start
    .macro check op, a, b, expected, id
    li s0, \id
    li t0, \a
    li t1, \b
    \op t2, t0, t1
    li t3, \expected
    bne t2, t3, failed
    .endm
_start:
    check mul, -7, 3, -21, 1
    check mul, 0x80000000, 2, 0, 2
    check mulh, -7, 3, -1, 3
    check mulh, 0x80000000, 0x80000000, 0x40000000, 4
    check mulhsu, -2, 0xffffffff, 0xfffffffe, 5
    check mulhu, 0xffffffff, 0xffffffff, 0xfffffffe, 6
    # Check immediate dependencies and destination overlap.
    li t0, 7
    li t1, 3
    mul t2, t0, t1
    add t2, t2, t1
    li t3, 24
    li s0, 7
    bne t2, t3, failed
    li t0, -2
    li t1, 3
    mulh t0, t0, t1
    mulhu t1, t0, t1
    li t3, 2
    li s0, 8
    bne t1, t3, failed
    li t1, 0x80000001
    j done
failed:
    li t1, 0x40000000
    or t1, t1, s0
done:
    li t0, 0xf0030000
    sw t1, 0(t0)
1:  j 1b
