"""Expose synchronous register read values in the private SBT source copy."""
from pathlib import Path
import sys

stage = Path(sys.argv[1]).resolve()
mode = sys.argv[2]
if stage.name != "fast_address_sbt" or stage.parent.name != "build":
    raise SystemExit("Expected build/fast_address_sbt")
if mode not in ("legacy", "finalmux", "onehot", "fullfinal"):
    raise SystemExit("Invalid select mode")
path = stage / "src/main/scala/vexriscv/plugin/RegFilePlugin.scala"
backup = path.with_suffix(".scala.raw-original")
if mode == "onehot":
    if not backup.exists():
        backup.write_bytes(path.read_bytes())
    source = backup.read_text(encoding="utf-8")
    old = "      insert(RS1) := rs1Data"
    if source.count(old) != 1:
        raise SystemExit("Unexpected RegFilePlugin.scala")
    source = source.replace(old, """      insert(HarvardRawRegFile.RS1_RAW) := rs1Data
      insert(HarvardRawRegFile.RS2_RAW) := rs2Data
""" + old, 1)
    path.write_text(source, encoding="utf-8")
elif backup.exists():
    path.write_bytes(backup.read_bytes())
