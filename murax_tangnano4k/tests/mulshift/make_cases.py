import sys
from pathlib import Path

values = [0, 1, 0xffffffff, 0x80000000, 0x7fffffff, 0x12345678,
          0xaaaaaaaa, 0x55555555]
mask = 0xffffffff


def signed(x):
    return x - (1 << 32) if x >> 31 else x


lines = ["cases:"]
for a in values:
    for b in values:
        words = [a, b, (a * b) & mask, (signed(a) * signed(b) >> 32) & mask,
                 (signed(a) * b >> 32) & mask, (a * b >> 32) & mask]
        lines.append("  .word " + ", ".join(hex(x) for x in words))
lines += ["cases_end:", "values:", "  .word " + ", ".join(map(hex, values)), "values_end:"]
Path(sys.argv[1]).write_text("\n".join(lines) + "\n", encoding="ascii")
