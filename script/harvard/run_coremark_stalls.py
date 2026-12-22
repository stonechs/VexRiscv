"""Run the CoreMark stall trace with an existing split4k image and generated RTL."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--rtl", required=True, type=Path, help="Directory containing MuraxJtag.v and RAM bins")
    p.add_argument("--image", required=True, type=Path, help="Directory containing i0..i3.hex and d0..d3.hex")
    p.add_argument("--out", required=True, type=Path)
    p.add_argument("--suite", default="C:/Users/maco/AppData/Local/oss-cad-suite", type=Path)
    p.add_argument("--model", default="C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v", type=Path)
    args = p.parse_args()
    root = Path(__file__).resolve().parents[2]
    rtl, image, out, suite = (x.resolve() for x in (args.rtl, args.image, args.out, args.suite))
    obj = out / "obj"
    obj.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    env["VERILATOR_ROOT"] = str(suite / "share/verilator")
    env["PATH"] = os.pathsep.join((str(suite / "bin"), str(suite / "lib"), env["PATH"]))
    for f in list(image.glob("*.hex")) + list(rtl.glob("*.bin")):
        shutil.copy2(f, out / f.name)
    subprocess.run([str(suite / "bin/verilator_bin.exe"), "--cc", "--main", "--timing",
                    "-Wno-fatal", "--top-module", "coremark_stall_trace_tb", "--Mdir", str(obj),
                    str(rtl / "MuraxJtag.v"), str(args.model.resolve()),
                    str(root / "tests/coremark/coremark_stall_trace_tb.v")], env=env, check=True)
    # Verilator's Windows make recipe may fail while assembling its archive.
    # Build the same generated model as one translation unit.
    sources = sorted(obj.glob("Vcoremark_stall_trace_tb*.cpp"))
    combined = obj / "model_combined.cpp"
    combined.write_text("\n".join(f'#include "{f.name}"' for f in sources) + "\n", encoding="ascii")
    inc = suite / "share/verilator/include"
    cmd = ["g++", "-Os", "-std=gnu++17", "-DVL_TIME_CONTEXT", "-fcoroutines",
           "-DVERILATOR=1", "-DVM_TIMING=1", "-DVM_DPI=1", "-DVM_TRACE=0",
           f"-I{inc}", f"-I{inc / 'vltstd'}", "-I.", str(combined)]
    cmd += [str(inc / (name + ".cpp")) for name in
            ("verilated", "verilated_dpi", "verilated_timing", "verilated_dpi_call", "verilated_threads")]
    cmd += ["-lpthread", "-latomic", "-o", "trace.exe"]
    subprocess.run(cmd, cwd=obj, env=env, check=True)
    subprocess.run([str(obj / "trace.exe")], cwd=out, env=env, check=True)
    subprocess.run([os.sys.executable, str(root / "script/harvard/analyze_coremark_stalls.py"),
                    str(out / "pipeline.csv")], check=True)


if __name__ == "__main__":
    main()
