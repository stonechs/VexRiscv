"""Extract actual generated routers and build an equivalence testbench."""
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parents[2]
out = root / "build/v43_apb_equivalence"
out.mkdir(parents=True, exist_ok=True)
blocks = []
for mode in ("baseline", "mask"):
    version = "v423_soc" if mode == "baseline" else "v43_soc"
    text = (root / f"build/{version}/generated/MuraxJtag.v").read_text(encoding="utf-8")
    matches = re.findall(r"(?ms)^module Apb3Router \(.*?^endmodule", text)
    if len(matches) != 1:
        raise SystemExit(f"{mode}: expected one router, got {len(matches)}")
    blocks.append(matches[0].replace("module Apb3Router (", f"module Router_{mode} (", 1))
ports = re.findall(r"^  (input|output)\s+(?:wire|reg)\s+(\[[^\]]+\]\s+)?(\w+)\s*[,\)]?\s*$",
                   blocks[0].split(");", 1)[0], re.M)
if not ports or not any(n == "io_mainClk" for _, _, n in ports):
    raise SystemExit("Cannot parse router ports")
tb = ["`timescale 1ns/1ps", "module apb_prdata_tb;", "integer cycle;"]
for direction, width, name in ports:
    if direction == "input":
        tb.append(f"reg {width}{name};")
    else:
        for mode in ("baseline", "mask"):
            tb.append(f"wire {width}{name}_{mode};")
for mode in ("baseline", "mask"):
    connections = [f".{n}({n if d == 'input' else n + '_' + mode})" for d, _, n in ports]
    tb.append(f"Router_{mode} u_{mode}(" + ",".join(connections) + ");")
tb += ["initial begin", "io_mainClk=0;", "forever #5 io_mainClk=~io_mainClk;", "end",
       "initial begin", "for(cycle=0;cycle<20000;cycle=cycle+1) begin",
       "@(negedge io_mainClk);"]
for direction, width, name in ports:
    if direction == "input" and name != "io_mainClk":
        tb.append(f"{name}=$random;" if name != "io_input_PSEL" else f"{name}=cycle[2:0];")
tb.append("@(posedge io_mainClk); #1;")
for direction, _, name in ports:
    if direction == "output":
        tb.append(f"if ({name}_baseline !== {name}_mask) "
                  f"$fatal(1, \"cycle=%0d {name} baseline=%h mask=%h\", "
                  f"cycle,{name}_baseline,{name}_mask);")
tb += ["end", '$display("PASS APB router equivalence 20000 cycles");', "$finish;", "end", "endmodule"]
(out / "routers.v").write_text("\n".join(blocks) + "\n", encoding="utf-8")
(out / "tb.v").write_text("\n".join(tb) + "\n", encoding="utf-8")
