OUTPUT_ARCH(riscv)
ENTRY(_start)
MEMORY {
  IMEM (rx) : ORIGIN = 0x00000000, LENGTH = 8K
  /* 0x2000..0x201f is reserved for results read by USER1 after hold. */
  DMEM (rw) : ORIGIN = 0x00002020, LENGTH = 4064
}
SECTIONS {
  .text : ALIGN(4) { KEEP(*(.text.start)) *(.text .text.*) } > IMEM
  __global_pointer$ = 0x00002800;
  .rodata : ALIGN(4) { *(.rodata .rodata.*) } > DMEM
  .data : ALIGN(4) { *(.sdata .sdata.*) *(.data .data.*) } > DMEM
  .bss (NOLOAD) : ALIGN(4) {
    __bss_start = .;
    *(.sbss .sbss.*) *(.bss .bss.*) *(COMMON)
    . = ALIGN(4);
    __bss_end = .;
  } > DMEM
  __stack_top = ORIGIN(DMEM) + LENGTH(DMEM);
  ASSERT(__bss_end <= __stack_top - 1024, "Less than 1 KiB stack space")
  /DISCARD/ : { *(.comment) *(.eh_frame*) *(.riscv.attributes) }
}
