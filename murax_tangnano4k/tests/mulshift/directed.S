.section .text.start,"ax",@progbits
.option norvc
.option norelax
.global _start
_start:
  la s0, cases
  la s1, cases_end
1:
  lw a0, 0(s0)
  lw a1, 4(s0)
  mul a2, a0, a1
  lw t0, 8(s0)
  bne a2, t0, fail
  mulh a2, a0, a1
  lw t0, 12(s0)
  bne a2, t0, fail
  mulhsu a2, a0, a1
  lw t0, 16(s0)
  bne a2, t0, fail
  mulhu a2, a0, a1
  lw t0, 20(s0)
  bne a2, t0, fail
  addi s0, s0, 24
  bne s0, s1, 1b
  # Check immediate and register forms against each other for every amount.
  la s0, values
  la s1, values_end
2:
  lw a0, 0(s0)
  .irp n,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
    li a1, \n
    slli a2, a0, \n
    sll a3, a0, a1
    bne a2, a3, fail
    srli a2, a0, \n
    srl a3, a0, a1
    bne a2, a3, fail
    srai a2, a0, \n
    sra a3, a0, a1
    bne a2, a3, fail
  .endr
  addi s0, s0, 4
  bne s0, s1, 2b
  li t1, 0x80000001
  j finish
fail:
  li t1, 0x40000001
finish:
  li t0, 0xd0000000
  sw t1, 0(t0)
3: j 3b

.section .data,"aw",@progbits
.balign 4
# Generated independently from integer arithmetic by make_cases.py.
#include "cases.inc"
