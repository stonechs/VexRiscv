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
    check div, -7, 3, -2, 7
    check rem, -7, 3, -1, 8
    check div, 7, -3, -2, 9
    check rem, 7, -3, 1, 10
    check div, 0x80000000, -1, 0x80000000, 11
    check rem, 0x80000000, -1, 0, 12
    check div, -7, 0, -1, 13
    check rem, -7, 0, -7, 14
    check divu, 0xffffffff, 3, 0x55555555, 15
    check remu, 0xfffffffe, 3, 2, 16
    check divu, 123, 0, -1, 17
    check remu, 123, 0, 123, 18
    # Immediately consume and reuse the result.
    li t0, 21
    li t1, 2
    div t2, t0, t1
    add t2, t2, t1
    li t3, 12
    li s0, 19
    bne t2, t3, failed
    li t0, 7
    li t1, 3
    mul t2, t0, t1
    add t2, t2, t1
    li t3, 24
    li s0, 20
    bne t2, t3, failed
    li t0, 81
    li t1, 9
    div t0, t0, t1
    mul t1, t0, t1
    rem t1, t1, t0
    li t3, 0
    li s0, 21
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
