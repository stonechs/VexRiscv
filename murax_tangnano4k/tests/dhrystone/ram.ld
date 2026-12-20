OUTPUT_ARCH(riscv)
ENTRY(_start)
MEMORY { RAM (rwx) : ORIGIN = 0x80000000, LENGTH = 8K }
SECTIONS
{
  .text : ALIGN(4) { KEEP(*(.text.start)) *(.text .text.*) *(.rodata .rodata.*) } > RAM
  .data : ALIGN(4) { *(.sdata .sdata.*) *(.data .data.*) } > RAM
  .bss (NOLOAD) : ALIGN(4) {
    __bss_start = .;
    *(.sbss .sbss.*) *(.bss .bss.*) *(COMMON)
    . = ALIGN(4);
    __bss_end = .;
  } > RAM
  __stack_top = ORIGIN(RAM) + LENGTH(RAM);
  ASSERT(__bss_end <= __stack_top - 1024, "Less than 1 KiB stack space")
  /DISCARD/ : { *(.comment) *(.eh_frame*) *(.riscv.attributes) }
}
