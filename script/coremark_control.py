"""Run matched CoreMark images on the V4.8.29–31 Verilator builds."""
import hashlib
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[1]
images = {
    "original": (root / "src/v4819/firmware/coremark.bin", "d22119e8f839bdd5a2f3053b1dca564ba1d7e67819a30f9820bb380513044939"),
    "simple": (root / "tests/coremark/reference/coremark_simple.bin", "c4749f189a628969d7beebb5259a3d2bf810def8d538965d92309eab06b2d3d8"),
    "single": (root / "tests/coremark/reference/coremark_single.bin", "0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132"),
}

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

for version, mode in [("4829", "original"), ("4830", "original"),
                      ("4831", "original"), ("4830", "simple"), ("4831", "single")]:
    build = root / "build" / ("v" + version + "_soc")
    image, digest = images[mode]
    if sha(image) != digest:
        raise ValueError(f"Unexpected {mode} image")
    out = root / "build/coremark_control" / (version + "_" + mode)
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, "-B", root / "script/harvard/prepare_split4k.py",
                    image, out], check=True)
    for path in build.glob("MuraxJtag.v_*.bin"):
        shutil.copy2(path, out)
    with (out / "sim.log").open("w", encoding="utf8") as log:
        subprocess.run([build / "sim/obj/Vbenchmark_ram_tb.exe"], cwd=out,
                       stdout=log, stderr=subprocess.STDOUT, check=True)
    log = (out / "sim.log").read_text(encoding="utf8")
    match = re.search(r"PROFILE ticks=(\d+) retired=(\d+) raw=(\d+) dspRaw=(\d+)", log)
    if not match or tuple(map(int, match.groups())) != (260113, 250881, 0, 0) or "PASS benchmark cycles=260113" not in log:
        raise ValueError(f"Unexpected result {version} {mode}: {log[-1000:]}")
    result = dict(rtl=sha(build / "MuraxJtag.v"), image_sha256=digest,
                  mode=mode, cycles=260113, retired=250881, raw=0, dspRaw=0,
                  comparison_group="llvm23-original-computation")
    if mode != "original" or version == "4829":
        (build / "coremark_control.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf8")
    print(version, mode, "PASS", result["cycles"], result["retired"], flush=True)
