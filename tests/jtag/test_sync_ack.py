"""Exercise a pending USER1 write when ACK arrives during a rejected frame."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[2]
build = Path(sys.argv[1]).resolve()
programs = Path(os.environ["LOCALAPPDATA"]) / "Programs"
suite = Path(os.environ.get("OSS_CAD_SUITE", programs / "oss-cad-suite/oss-cad-suite"))
ide = Path(os.environ.get("GOWIN_IDE", programs / "GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE"))
env = os.environ.copy()
env["PATH"] = os.pathsep.join([str(suite / "bin"), str(suite / "lib"), env["PATH"]])
top = "jtag_user1_word_loader_sync_tb"
with tempfile.TemporaryDirectory() as tmp:
    for image in build.glob("MuraxJtag.v_*.bin"):
        shutil.copy2(image, tmp)
    dsp = ["-DAREA_DSP_REG"] if "MULT36X36" in (build / "MuraxJtag.v").read_text() else []
    cmd = [suite / "bin/iverilog.exe", "-g2012", "-DSYNTHESIS", *dsp, "-DJTAG_ACK_DURING_DROP",
           "-s", top, "-P", top + ".USER2_SCAN_WIDTH=8",
           "-P", top + ".USER2_SYS_SYNC=1", "-P", top + ".RAM_RESULTS=0",
           "-o", "ack.vvp", build / "MuraxJtag.v", ide / "simlib/gw1n/prim_sim.v",
           build / "rtl/jtag_user1_word_loader_ram.v",
           build / "rtl/jtag_user1_word_loader_sync_ip.v",
           root / "tests/jtag/murax_jtag_status8_tb.v"]
    subprocess.run(list(map(str, cmd)), cwd=tmp, env=env, check=True, timeout=120)
    subprocess.run([suite / "bin/vvp.exe", "ack.vvp"], cwd=tmp, env=env, check=True, timeout=120)
