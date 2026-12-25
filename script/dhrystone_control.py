"""Run the original Dhrystone images on the three matched RTL builds."""
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
hashes = {
    "100": "226e6773aa19aa6037b018e551a6c5644d85dca68474ea3f96d13cfb28bf82b2",
    "50000": "0a474743e530730293ee99795da8df9e163662e0e0ee06b4ee90e41a65403450",
}
expected = {"100": (38215, 36213), "50000": (19150015, 18150013)}

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def run(case):
    version, iterations = case
    build = root / "build" / ("v" + version + "_soc")
    image = root / "src/v4819/firmware" / ("dhrystone_" + iterations + ".bin")
    if sha(image) != hashes[iterations]:
        raise ValueError("Unexpected Dhrystone image")
    out = root / "build/dhrystone_control" / (version + "_" + iterations)
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, "-B", root / "script/harvard/prepare_split4k.py",
                    image, out], stdout=subprocess.DEVNULL, check=True)
    for path in build.glob("MuraxJtag.v_*.bin"):
        shutil.copy2(path, out)
    with (out / "sim.log").open("w", encoding="utf8") as log:
        subprocess.run([build / "sim/obj/Vbenchmark_ram_tb.exe"], cwd=out,
                       stdout=log, stderr=subprocess.STDOUT, check=True)
    log = (out / "sim.log").read_text(encoding="utf8")
    match = re.search(r"PROFILE ticks=(\d+) retired=(\d+) raw=(\d+) dspRaw=(\d+)", log)
    cycles, retired = expected[iterations]
    if not match or tuple(map(int, match.groups())) != (cycles, retired, 0, 0) or f"PASS benchmark cycles={cycles}" not in log:
        raise ValueError(f"Unexpected result {case}: {log[-1000:]}")
    result = dict(version=version, iterations=int(iterations), cycles=cycles,
                  retired=retired, image_sha256=sha(image),
                  rtl_sha256=sha(build / "MuraxJtag.v"))
    (out / "result.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf8")
    print(version, iterations, cycles, retired, "PASS", flush=True)
    return result

with ThreadPoolExecutor(max_workers=3) as pool:
    results = list(pool.map(run, [(v, n) for n in ("100", "50000") for v in ("4829", "4830", "4831")]))
(root / "build/dhrystone_control/results.json").write_text(json.dumps(results, indent=2) + "\n", encoding="utf8")
