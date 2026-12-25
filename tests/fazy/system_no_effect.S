
.section .text.start,"ax",@progbits
.global _start
_start:
  li s0,0x12345678
  li t0,0x87654321
  csrrw s0,mstatus,t0
  li t1,0x12345678
  bne s0,t1,fail
  csrrs s0,mie,t0
  bne s0,t1,fail
  csrrc s0,mtvec,t0
  bne s0,t1,fail
  csrrwi s0,mstatus,3
  bne s0,t1,fail
  csrrsi s0,mie,2
  bne s0,t1,fail
  csrrci s0,mtvec,1
  bne s0,t1,fail
  ecall
  ebreak
  mret
  li t0,42
  li t1,42
  bne t0,t1,fail
  li t1,0x80000001
  j finish
fail:
  li t1,0x40000001
finish:
  li t0,0x2000
  sw t1,0(t0)
1: j 1b
