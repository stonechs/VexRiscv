"""Compare V4.8.51 with the previous timer including restart and wrap."""
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile


def timer(path, name):
    rtl = Path(path).read_text(encoding="utf8")
    block = re.search(r"^module MuraxCompactTimer \(.*?^endmodule", rtl, re.M | re.S)
    if not block:
        raise ValueError(f"Timer missing in {path}")
    # Observe running for the induction invariant. Leave all drivers intact.
    return (block[0].replace("MuraxCompactTimer (", f"{name} (output wire active,")
            .replace("endmodule", "assign active = running;\nendmodule"))


miter = """
module compare(input clk, rst, sel, en, wr, input [4:0] addr,
               input [31:0] data, output bad);
  wire a, b, ready0, ready1, err0, err1;
  wire [31:0] count0, count1, rd0, rd1;
  reference old_timer(a, addr, sel, en, ready0, wr, data, rd0, err0, count0, clk, rst);
  candidate new_timer(b, addr, sel, en, ready1, wr, data, rd1, err1, count1, clk, rst);
  // The previous counter reset asynchronously. A synchronous reset may
  // retain the old count until the first rising edge. Compare the full
  // output on all other cycles, including subsequent held-reset cycles.
  reg reset_sampled = 0;
  always @(posedge clk) reset_sampled <= rst;
  wire observable = !rst || reset_sampled;
  assign bad = ({a,ready0,err0} != {b,ready1,err1}) ||
               (observable && {rd0,count0} != {rd1,count1}) ||
               (reset_sampled && (b || count1 != 0)) ||
               (!a && count0 != 0);
endmodule
"""
if __name__ == "__main__":
    baseline, revised = sys.argv[1:]
    suite = Path(os.environ.get("OSS_CAD_SUITE", Path(os.environ["LOCALAPPDATA"]) /
                                "Programs/oss-cad-suite/oss-cad-suite"))
    env = os.environ.copy()
    env["PATH"] = os.pathsep.join([str(suite / "bin"), str(suite / "lib"), env["PATH"]])
    with tempfile.TemporaryDirectory() as tmp:
        # Functional LUT model for the SAT solver. The simulation uses Gowin's library.
        model = """module LUT4 #(parameter [15:0] INIT = 0)(input I0,I1,I2,I3,output F);
          assign F = INIT[{I3,I2,I1,I0}];
        endmodule
        """
        src = model + timer(baseline, "reference") + "\n" + timer(revised, "candidate") + miter
        (Path(tmp) / "compare.v").write_text(src, encoding="utf8")
        commands = ("read_verilog compare.v; prep -top compare -flatten; async2sync; "
                    "opt_clean; sat -verify -tempinduct -seq 2 -maxsteps 6 "
                    "-set-at 1 rst 1 -prove bad 0")
        subprocess.run([suite / "bin/yosys.exe", "-p", commands], cwd=tmp,
                       env=env, check=True)
