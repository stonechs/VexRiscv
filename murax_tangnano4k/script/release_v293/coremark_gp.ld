OUTPUT_ARCH(riscv)
ENTRY(_start)
MEMORY {
  IMEM (rx) : ORIGIN = 0x80000000, LENGTH = 8K
  DMEM (rw) : ORIGIN = 0x80002000, LENGTH = 4K
}
SECTIONS {
  .text : ALIGN(4) { KEEP(*(.text.start)) *(.text .text.*) } > IMEM
  __global_pointer$ = ORIGIN(DMEM) + 0x800;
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
