"""Generate a bare-metal RV32I GPIO/mailbox probe linked at 0x80000000."""
import pathlib
import struct
import sys

# GPIO enable, toggle LED, increment mailbox, delay, repeat.
words = [
    0xf00002b7,  # lui  x5, 0xf0000
    0x00100313,  # addi x6, x0, 1
    0x0062a423,  # sw   x6, 8(x5)
    0xf00303b7,  # lui  x7, 0xf0030
    0x00000513,  # addi x10, x0, 0
    0x0062a223,  # sw   x6, 4(x5)
    0x00150513,  # addi x10, x10, 1
    0x00a3a023,  # sw   x10, 0(x7)
    0x001004b7,  # lui  x9, 0x00100
    0xfff48493,  # addi x9, x9, -1
    0xfe049ee3,  # bne  x9, x0, -4
    0x00134313,  # xori x6, x6, 1
    0xfe5ff06f,  # jal  x0, -28 (back to word 5)
]
if len(sys.argv) not in (2, 3) or (len(sys.argv) == 3 and sys.argv[2] != '--full-ram'):
    raise SystemExit('usage: build_board_probe.py OUTPUT.bin [--full-ram]')
image = bytearray(struct.pack('<' + 'I' * len(words), *words))
if len(sys.argv) == 3:
    # Exercise every RAM word while retaining the executable at the start.
    for offset in range(len(image), 8192, 4):
        image.extend(struct.pack('<I', (0xA5C39E17 ^ (offset * 0x10204081)) & 0xffffffff))
pathlib.Path(sys.argv[1]).write_bytes(image)
