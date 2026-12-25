"""Compare linked CoreMark function bytes using RISC-V GNU nm and objdump."""
import argparse
import json
import re
import subprocess
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("base", type=Path, help="Directory containing coremark.elf and coremark.bin")
parser.add_argument("candidate", type=Path)
parser.add_argument("--tool-bin", type=Path, required=True)
parser.add_argument("--disassembly", type=Path)
args = parser.parse_args()

def functions(folder):
    symbols = subprocess.check_output(
        [args.tool_bin / "riscv-none-elf-nm.exe", "-S", "-n", folder / "coremark.elf"], text=True)
    data = (folder / "coremark.bin").read_bytes()
    result = {}
    for addr, size, name in re.findall(r"^([0-9a-f]+) ([0-9a-f]+) [tT] (\S+)$", symbols, re.M):
        a, n = int(addr, 16), int(size, 16)
        result[name] = (a, n, data[a:a+n])
    return result

base, candidate = functions(args.base), functions(args.candidate)
rows = {}
for name in sorted(base.keys() & candidate.keys()):
    a, n, data = base[name]
    b, m, other = candidate[name]
    rows[name] = dict(base_address=hex(a), candidate_address=hex(b),
                      base_size=n, candidate_size=m, same_bytes=data == other)
if args.disassembly:
    args.disassembly.mkdir(parents=True, exist_ok=True)
    for label, folder in [("base", args.base), ("candidate", args.candidate)]:
        with (args.disassembly / (label + ".txt")).open("w", encoding="utf8") as out:
            subprocess.run([args.tool_bin / "riscv-none-elf-objdump.exe", "-d", "-M",
                            "no-aliases", folder / "coremark.elf"], stdout=out, check=True)
print(json.dumps(rows, indent=2))
