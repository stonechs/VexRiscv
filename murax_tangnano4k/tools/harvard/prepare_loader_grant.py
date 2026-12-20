from pathlib import Path
import sys
root, out = map(Path, sys.argv[1:3])
src = (root / "src/jtag/murax_tangnano4k_jtag.v").read_text(encoding="utf-8-sig")
def replace(old, new):
    global src
    assert src.count(old) == 1, old
    src = src.replace(old, new, 1)
replace("    wire address_valid =", """    // Hold reset first. Grant RAM ownership only after reset has propagated.
    reg [3:0] loader_reset_wait = 4'd0;
    always @(posedge clk27M) begin
        if (sys_rst || !hold_soc) loader_reset_wait <= 4'd0;
        else if (loader_reset_wait != 4'd8) loader_reset_wait <= loader_reset_wait + 1'b1;
    end
    wire loader_grant = hold_soc && loader_reset_wait == 4'd8;

    wire address_valid =""")
replace("else loader_ack_q <= hold_soc && loader_cyc && address_valid;",
        "else loader_ack_q <= loader_grant && loader_cyc && address_valid;")
replace(".io_loaderHold(hold_soc)", ".io_loaderHold(loader_grant)")
replace("    wire loader_we, loader_cyc;", "    wire loader_we, loader_cyc;\n    wire loader_ack, loader_error;")
replace("    wire loader_ack =", "    assign loader_ack =")
replace("    wire loader_error =", "    assign loader_error =")
(out / "murax_tangnano4k_jtag.v").write_text(src, encoding="utf-8")
