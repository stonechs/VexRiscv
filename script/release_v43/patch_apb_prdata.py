"""Use the existing APB selection for the PRDATA mask-OR mux."""
from pathlib import Path
import re
import sys

path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
matches = list(re.finditer(r"(?ms)^module Apb3Router \(.*?^endmodule", text))
if len(matches) != 1:
    raise SystemExit(f"Expected one Apb3Router, got {len(matches)}")
match = matches[0]
block = match.group()
block, count = re.subn(r"^\s*_zz_io_input_PRDATA = io_outputs_[012]_PRDATA;\s*$", "", block, flags=re.M)
if count != 3:
    raise SystemExit(f"Expected 3 PRDATA assignments, got {count}")
block, count = re.subn(r"^  reg\s+\[31:0\]\s+_zz_io_input_PRDATA;\s*$", "", block, flags=re.M)
assert count == 1
block, count = re.subn(r"^  assign io_input_PRDATA = _zz_io_input_PRDATA;\s*$", "", block, flags=re.M)
assert count == 1
select = """  wire [2:0] prdataSel;
  assign prdataSel = {selIndex[1], (!selIndex[1] && selIndex[0]), (selIndex == 2'b00)};
"""
select += """  assign io_input_PRDATA = ({32{prdataSel[0]}} & io_outputs_0_PRDATA) |
    ({32{prdataSel[1]}} & io_outputs_1_PRDATA) |
    ({32{prdataSel[2]}} & io_outputs_2_PRDATA);

"""
pos = block.index("  assign io_outputs_0_PADDR")
block = block[:pos] + select + block[pos:]
path.write_text(text[:match.start()] + block + text[match.end():], encoding="utf-8")
