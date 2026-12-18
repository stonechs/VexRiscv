.section .text.start,"ax",@progbits
.option norvc
.option norelax
.global _start
.macro check actual, expected
  li t6, \expected
  bne \actual,t6,fail
  addi s0,s0,1
.endm
_start:
 li s0,1
 la s1,values
 # load to both ALU source positions
 lw t0,0(s1)
 add t1,t0,t0
 check t1,0x2468
 lw t0,4(s1)
 sub t1,zero,t0
 check t1,7
 # shift data and shift amount dependencies
 lw t0,8(s1)
 slli t1,t0,2
 check t1,48
 lw t0,8(s1)
 li t2,3
 sll t1,t2,t0
 check t1,12288
 li t0,-16
 lw t1,8(s1)
 sra t2,t0,t1
 check t2,-1
 slli t0,t2,3
 srl t1,t0,t2
 check t1,1
 # load-to-branch, load-to-load address
 lw t0,8(s1)
 beq t0,zero,fail
 lw t0,12(s1)
 lw t1,0(t0)
 check t1,0x1234
 # load-to-store data and address
 lw t0,16(s1)
 lw t1,0(s1)
 sw t1,0(t0)
 lw t2,16(s1)
 lw t3,0(t2)
 check t3,0x1234
 # signed/unsigned byte and halfword
 lb t0,20(s1)
 check t0,-128
 lbu t0,20(s1)
 check t0,128
 lh t0,22(s1)
 check t0,-32767
 lhu t0,22(s1)
 check t0,32769
 # consecutive writes to same destination, use newest
 li t0,1
 addi t0,t0,2
 addi t0,t0,4
 add t1,t0,t0
 check t1,14
 lw t0,0(s1)
 lw t0,4(s1)
 addi t1,t0,1
 check t1,-6
 # shift boundaries and consecutive dependent shifts
 li t0,0x80000001
 slli t1,t0,0
 check t1,0x80000001
 slli t1,t0,31
 check t1,0x80000000
 srli t1,t0,31
 check t1,1
 srai t1,t0,31
 check t1,-1
 li t2,32
 sll t1,t0,t2
 check t1,0x80000001
 li t2,63
 srl t1,t0,t2
 check t1,1
 sra t1,t0,t2
 check t1,-1
 li t0,1
 slli t0,t0,4
 srli t0,t0,2
 slli t0,t0,3
 check t0,32
 lw t0,8(s1)
 slli t0,t0,1
 srli t0,t0,2
 check t0,6
 lw t0,8(s1)
 sll t0,t0,t0
 check t0,49152
 # Adjacent independent shifts, then a dependent shift chain
 li t0,3
 li t2,128
 slli t1,t0,3
 srli t3,t2,2
 check t1,24
 check t3,32
 slli t0,t0,2
 srli t0,t0,1
 check t0,6
 li t1,0x80000001
 j done
fail:
 li t1,0x40000000
 or t1,t1,s0
done:
 li t0,0xf0030000
 sw t1,0(t0)
1: j 1b
.section .data,"aw",@progbits
.balign 4
values:
 .word 0x1234,-7,12,values,scratch
 .byte 0x80,0
 .half 0x8001
scratch: .word 0
