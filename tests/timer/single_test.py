"""Check the generated 32-bit timer independently of the CPU."""
from pathlib import Path
import os
import re
import subprocess
import sys
import tempfile

rtl = Path(sys.argv[1]).read_text(encoding="utf8")
match = re.search(r"^module MuraxCompactTimer \(.*?^endmodule", rtl, re.M | re.S)
if not match:
    raise ValueError("Timer module missing")
suite = Path(os.environ.get("OSS_CAD_SUITE", Path(os.environ["LOCALAPPDATA"]) /
                            "Programs/oss-cad-suite/oss-cad-suite"))
env = os.environ.copy()
env["PATH"] = os.pathsep.join([str(suite / "bin"), str(suite / "lib"), env["PATH"]])
with tempfile.TemporaryDirectory() as temp:
    d = Path(temp)
    (d / "timer.v").write_text(match[0], encoding="utf8")
    (d / "test.v").write_text("""
`timescale 1ns/1ps
module test;
 reg clk=0, rst=1, sel=0, en=0, wr=0;
 reg [4:0] addr=0;
 reg [31:0] data=0;
 wire [31:0] count, rd;
 wire ready, err;
 always #5 clk=~clk;
 MuraxCompactTimer dut(.io_mainClk(clk),.resetCtrl_systemReset(rst),
 .io_apb_PSEL(sel),.io_apb_PENABLE(en),.io_apb_PWRITE(wr),
 .io_apb_PADDR(addr),.io_apb_PWDATA(data),.io_apb_PRDATA(rd),
 .io_apb_PREADY(ready),.io_apb_PSLVERROR(err),.io_cycleCount(count));
 task cmd(input [4:0] a, input [31:0] v);
 begin
 @(negedge clk); sel=1; en=0; wr=1; addr=a; data=v;
 @(negedge clk); en=1;
 @(negedge clk); sel=0; en=0; wr=0;
 end endtask
 reg [31:0] before_count;
 initial begin
 repeat(3) @(negedge clk); rst=0;
 repeat(5) @(negedge clk);
 if(count !== 0) $fatal(1,"reset");
 cmd(0,32'hffffffff);
 before_count=count;
 repeat(20) @(negedge clk);
 if(count !== before_count+20) $fatal(1,"increment");
 sel=1; en=1; wr=0; addr=24; #1;
 if(rd !== count || !ready || err) $fatal(1,"read");
 sel=0; en=0;
 cmd(24,32'hdeadbeef);
 if(count === 32'hdeadbeef) $fatal(1,"count writable");
 // Exercise wrap without waiting four billion cycles.
 @(negedge clk); force dut.counter=32'hfffffffe;
 #1; release dut.counter;
 repeat(3) @(negedge clk);
 if(count !== 1) $fatal(1,"wrap %h",count);
 cmd(0,32'hffffffff);
 if(count !== 0) $fatal(1,"restart clear");
 @(negedge clk);
 if(count !== 1) $fatal(1,"automatic start");
 cmd(4,32'hffffffff);
 if(count <= 1) $fatal(1,"removed command changed count");
 $display("PASS timer start clear read-only wrap"); $finish;
 end
endmodule
""", encoding="utf8")
    libraries = []
    if "LUT4" in match[0]:
        ide = Path(os.environ.get("GOWIN_IDE", Path(os.environ["LOCALAPPDATA"]) /
                   "Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE"))
        libraries.append(ide / "simlib/gw1n/prim_sim.v")
    subprocess.run([suite / "bin/iverilog.exe", "-g2012", "-s", "test", "-o",
                    "test.vvp", "timer.v", "test.v", *libraries], cwd=d, env=env, check=True)
    subprocess.run([suite / "bin/vvp.exe", "test.vvp"], cwd=d, env=env, check=True)
