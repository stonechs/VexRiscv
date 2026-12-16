"""Build a small RV32I LED heartbeat image for Murax's byte-wide RAM lanes."""
import pathlib
import sys


def addi(rd, rs, imm):
    return ((imm & 0xfff) << 20) | (rs << 15) | (rd << 7) | 0x13


def xori(rd, rs, imm):
    return ((imm & 0xfff) << 20) | (rs << 15) | (4 << 12) | (rd << 7) | 0x13


def lui(rd, upper):
    return (upper << 12) | (rd << 7) | 0x37


def sw(rs, base, offset):
    return (((offset >> 5) & 0x7f) << 25) | (rs << 20) | (base << 15) | (2 << 12) | ((offset & 31) << 7) | 0x23


def bne(rs1, rs2, offset):
    v = offset & 0x1fff
    return (((v >> 12) & 1) << 31) | (((v >> 5) & 63) << 25) | (rs2 << 20) | (rs1 << 15) | (1 << 12) | (((v >> 1) & 15) << 8) | (((v >> 11) & 1) << 7) | 0x63


def jump(offset):
    v = offset & 0x1fffff
    return (((v >> 20) & 1) << 31) | (((v >> 1) & 1023) << 21) | (((v >> 11) & 1) << 20) | (((v >> 12) & 255) << 12) | 0x6f


# GPIO output enable, output toggle and delay loop.
words = [
    lui(5, 0xf0000), addi(6, 0, 1), sw(6, 5, 8),
    sw(6, 5, 4), lui(9, 0x00800), addi(9, 9, -1),
    bne(9, 0, -4), xori(6, 6, 1), jump(-20),
]
if len(sys.argv) != 2:
    raise SystemExit("usage: build_image.py OUTPUT_DIRECTORY")
out = pathlib.Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
for lane in range(4):
    data = [(word >> (8 * lane)) & 255 for word in words]
    data += [0] * (2048 - len(data))
    path = out / f"Murax.v_toplevel_system_ram_ram_symbol{lane}.bin"
    path.write_text("".join(f"{byte:08b}\n" for byte in data), encoding="ascii")
