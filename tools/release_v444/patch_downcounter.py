"""Replace the prescaler up-counter with a reloadable down-counter."""
from pathlib import Path
import sys
p = Path(sys.argv[1])
s = p.read_text(encoding="utf-8")
old = "  Prescaler prescaler_1 (\n"
if s.count(old) != 1:
    raise SystemExit("Unexpected prescaler instance")
s = s.replace(old, old + "    .io_reload             (io_apb_PWDATA[15:0]              ),\n")
a = s.index("module Prescaler (")
b = s.index("endmodule", a)
t = s[a:b]
old = "  input  wire [15:0]   io_limit,"
if t.count(old) != 1:
    raise SystemExit("Unexpected prescaler port")
t = t.replace(old, old + "\n  input  wire [15:0]   io_reload,")
start = t.index("  assign when_Prescaler_l17")
t = t[:start] + """  assign io_overflow = (counter == 16'd0);
  always @(posedge io_mainClk) begin
    if (io_clear)
      counter <= io_reload;
    else if (io_overflow)
      counter <= io_limit;
    else
      counter <= counter - 16'd1;
  end

"""
p.write_text(s[:a] + t + s[b:], encoding="utf-8")
