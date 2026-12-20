.section .text
.global _start
_start:
  li t0, 0x2000
  li t1, 0x12345678
  sw t1, 0(t0)
  li t2, 0x40002000
  lw t3, 0(t2)
  bne t1, t3, fail
  li t2, 0x60002000
  lw t3, 0(t2)
  bne t1, t3, fail
  li t0, 0xf0000000
  li t1, 1
  sw t1, 8(t0)
  sw t1, 4(t0)
  lw t3, 4(t0)
  bne t1, t3, fail
  li t2, 0xf1234004
  lw t3, 0(t2)
  bne t1, t3, fail
  lw t3, 8(t0)
  bne t1, t3, fail
  li t0, 0xe0000000
  li t1, 0x1234
  sw t1, 0(t0)
  lw t3, 0(t0)
  bne t1, t3, fail
  li t1, 0x4321
  sw t1, 16(t0)
  lw t3, 16(t0)
  bne t1, t3, fail
  li t2, 0xe1234000
  lw t3, 0(t2)
  li t1, 0x1234
  bne t1, t3, fail
  li t0, 0xd0000000
  li t1, 0x13579bdf
  sw t1, 0(t0)
  lw t3, 0(t0)
  bne t1, t3, fail
  lw t3, 4(t0)
  li t1, 1
  bne t1, t3, fail
  li t2, 0xd1234000
  lw t3, 4(t2)
  bne t1, t3, fail
  li t0, 0xf000000c
  lw t3, 0(t0)
  li t0, 0xe0000018
  lw t3, 0(t0)
  li t0, 0xd000000c
  lw t3, 0(t0)
  la t2, alias_entry
  li t1, 0x40000000
  or t2, t2, t1
  jalr zero, 0(t2)
alias_entry:
  li t0, 0xd0000000
  li t1, 0x80000001
  sw t1, 0(t0)
done: j done
fail:
  li t0, 0xd0000000
  li t1, 0xc0000001
  sw t1, 0(t0)
  j done
