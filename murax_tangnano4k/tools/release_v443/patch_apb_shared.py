"""Share APB command write data and registered read response storage."""
from pathlib import Path
import sys
p = Path(sys.argv[1])
s = p.read_text(encoding="utf-8")
a = s.index("module PipelinedMemoryBusToApbBridge")
b = s.index("endmodule", a)
t = s[a:b]
def replace(old, new):
    global t
    if t.count(old) != 1:
        raise SystemExit(f"Unexpected bridge RTL: {old}")
    t = t.replace(old, new)
replace("      io_pipelinedMemoryBus_cmd_rData_data <= io_pipelinedMemoryBus_cmd_payload_data;\n", "")
replace("    pipelinedMemoryBusStage_rsp_regNext_payload_data <= pipelinedMemoryBusStage_rsp_payload_data;", """    if (pipelinedMemoryBusStage_rsp_valid)
      io_pipelinedMemoryBus_cmd_rData_data <= pipelinedMemoryBusStage_rsp_payload_data;
    else if (io_pipelinedMemoryBus_cmd_ready && io_pipelinedMemoryBus_cmd_valid &&
             io_pipelinedMemoryBus_cmd_payload_write)
      io_pipelinedMemoryBus_cmd_rData_data <= io_pipelinedMemoryBus_cmd_payload_data;""")
replace("reg        [31:0]   pipelinedMemoryBusStage_rsp_regNext_payload_data;", "wire       [31:0]   pipelinedMemoryBusStage_rsp_regNext_payload_data;")
replace("  assign io_pipelinedMemoryBus_rsp_valid =", "  assign pipelinedMemoryBusStage_rsp_regNext_payload_data = io_pipelinedMemoryBus_cmd_rData_data;\n  assign io_pipelinedMemoryBus_rsp_valid =")
p.write_text(s[:a] + t + s[b:], encoding="utf-8")
