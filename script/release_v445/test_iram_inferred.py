"""Simulate the inferred instruction RAM and check the initialized image."""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess

root = Path(__file__).resolve().parents[2]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--generated", type=Path, default=root / "build/v445_soc/generated")
parser.add_argument("--primitive", type=Path, required=True, help="Gowin gw1n/prim_sim.v")
parser.add_argument("--reference-hex", type=Path, default=root / "script/release_v442/boot.hex",
                    help="Intel HEX reference used when generated lane files are absent")
args = parser.parse_args()
generated = args.generated.resolve()
out = root / "build/iram_inferred_test"
out.mkdir(parents=True, exist_ok=True)
source = (generated / "MuraxJtag.v").read_text()
match = re.search(r"\bmodule MuraxInstructionDualPort\s*\(.*?\bendmodule", source, re.S)
if not match or "SP #(" in match.group():
    raise RuntimeError("expected inferred instruction RAM")
(out / "ram.v").write_text(match.group() + "\n")
iverilog = shutil.which("iverilog")
if not iverilog:
    raise RuntimeError("iverilog not found on PATH")
bindir = Path(iverilog).resolve().parent
env = os.environ.copy()
env["PATH"] = os.pathsep.join((str(bindir), str(bindir.parent / "lib"), env.get("PATH", "")))
subprocess.run([iverilog, "-g2012", "-s", "tb", "-o", str(out / "test.vvp"),
                str(args.primitive.resolve()), str(out / "ram.v"),
                str(root / "tests/iram_inferred/tb.v")], check=True, env=env)
simdir = out / "input"
simdir.mkdir(exist_ok=True)
for path in generated.glob("*.bin"):
    shutil.copy2(path, simdir / path.name)
lane_names = [f"MuraxJtag.v_toplevel_system_instructionRam_ram_symbol{i}.bin"
              for i in range(4)]
if all((generated / name).is_file() for name in lane_names):
    for name in lane_names:
        shutil.copy2(generated / name, simdir / name)
else:
    # Decode Intel HEX independently of the SP INIT_RAM parameters.
    memory = bytearray(8192)
    base = 0
    eof = False
    for line in args.reference_hex.read_text().splitlines():
        if not line.strip():
            continue
        if not line.startswith(":"):
            raise ValueError("invalid Intel HEX record")
        record = bytes.fromhex(line[1:].strip())
        if len(record) < 5 or len(record) != record[0] + 5 or sum(record) & 255:
            raise ValueError("invalid Intel HEX length or checksum")
        count, address, kind = record[0], int.from_bytes(record[1:3], "big"), record[3]
        data = record[4:4 + count]
        if kind == 0:
            start = base + address
            if start + count > len(memory):
                raise ValueError("reference HEX exceeds instruction RAM")
            memory[start:start + count] = data
        elif kind == 1:
            eof = True
            break
        elif kind in (2, 4):
            if count != 2:
                raise ValueError("invalid HEX address record")
            base = int.from_bytes(data, "big") << (4 if kind == 2 else 16)
        elif kind not in (3, 5):
            raise ValueError(f"unsupported Intel HEX record type {kind}")
    if not eof:
        raise ValueError("missing Intel HEX EOF")
    for lane, name in enumerate(lane_names):
        (simdir / name).write_text("".join(f"{byte:08b}\n" for byte in memory[lane::4]))
result = subprocess.run(["vvp", str(out / "test.vvp")], cwd=simdir, env=env,
                        text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
print(result.stdout, end="")
(out / "test.log").write_text(result.stdout)
if result.returncode or "PASS inferred RAM" not in result.stdout:
    raise SystemExit(1)
