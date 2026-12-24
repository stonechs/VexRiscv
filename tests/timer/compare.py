"""Compare timer writes, counting, interrupts and the retained read ports."""
import argparse
import os
from pathlib import Path
import re
import subprocess


def module(text, name):
    match = re.search(r"^module " + name + r" \(.*?^endmodule", text, re.M | re.S)
    if not match:
        raise ValueError(f"Missing generated module {name}")
    return match[0]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    baseline = args.baseline.read_text(encoding="utf8")
    candidate = args.candidate.read_text(encoding="utf8")
    old = module(baseline, "MuraxCompactTimer").replace(
        "module MuraxCompactTimer (", "module MuraxCompactTimerBaseline (", 1)
    # Keep the reference counter independent when the candidate replaces
    # the stock Timer with a DSP accumulator. Both use the same IRQ logic.
    old = re.sub(r"\bTimer\s+timer_", "TimerBaseline timer_", old)
    old_timer = module(baseline, "Timer").replace("module Timer (", "module TimerBaseline (", 1)
    modules = [old, old_timer] + [module(candidate, n) for n in ("MuraxCompactTimer", "Timer", "InterruptCtrl")]
    extra = []
    if "ALU54D" in candidate or "LUT4" in candidate:
        ide = Path(os.environ.get("GOWIN_IDE", Path(os.environ["LOCALAPPDATA"]) /
                   "Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE"))
        extra = ["-DSYNTHESIS", str(ide / "simlib/gw1n/prim_sim.v")]
        if "ALU54D" in candidate:
            extra.append("-DAREA_DSP_REG")
    (output / "timer_compare.v").write_text("\n".join(modules) + "\n", encoding="utf8")
    default = Path(os.environ["LOCALAPPDATA"]) / "Programs/oss-cad-suite/oss-cad-suite"
    suite = Path(os.environ.get("OSS_CAD_SUITE", default))
    env = os.environ.copy()
    env["PATH"] = os.pathsep.join([str(suite / "bin"), str(suite / "lib"), env["PATH"]])
    subprocess.run([suite / "bin/iverilog.exe", "-g2012", "-s", "timer_readonly_tb",
                    "-o", "timer.vvp", *extra, "timer_compare.v",
                    str(Path(__file__).with_name("timer_readonly_tb.v").resolve())],
                   cwd=output, env=env, check=True)
    subprocess.run([suite / "bin/vvp.exe", "timer.vvp"], cwd=output, env=env, check=True)


if __name__ == "__main__":
    main()
