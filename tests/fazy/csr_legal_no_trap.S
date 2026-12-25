
.section .text.start,"ax",@progbits
.global _start
_start:
  li t0, 0x80
  csrrw t1, mie, t0
  csrr t2, mie
  bne t0,t2,fail
  csrrci t1,mstatus,8
  csrsi mstatus,8
  csrr t2,mstatus
  andi t2,t2,8
  beqz t2,fail
  csrrci t1,mstatus,8
  csrr t2,mstatus
  andi t2,t2,8
  bnez t2,fail
  csrrs t1,mie,zero
  bne t1,t0,fail
  csrrc t1,mie,t0
  bne t1,t0,fail
  csrr t2,mie
  bnez t2,fail
  ecall
  ebreak
  mret
  addi s0,zero,42
  li t0,42
  bne s0,t0,fail
  li t1,0x80000001
  j finish
fail:
  li t1,0x40000001
finish:
  li t0,0x2000
  sw t1,0(t0)
  j finish
