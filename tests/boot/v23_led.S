    .section .text.start,"ax",@progbits
    .global _start
    .option norelax
_start:
    lui t0, 0xf0000
    li t1, 1
    sw t1, 8(t0)
    li t2, 0
1:
    sw t2, 4(t0)
#ifdef VEX_VERIFY_SHORT_BOOT
    li t3, 0x1000
#else
    li t3, 0x100000
#endif
2:
    addi t3, t3, -1
    bnez t3, 2b
    xori t2, t2, 1
    j 1b
