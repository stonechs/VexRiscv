"""Disable decode prediction in the private V2.6 SBT source tree."""
from pathlib import Path
import sys

stage = Path(sys.argv[1]).resolve()
if stage.name != "fast_address_sbt" or stage.parent.name != "build":
    raise SystemExit("Expected private build/fast_address_sbt")
path = stage / "src/main/scala/vexriscv/plugin/Fetcher.scala"
source = path.read_text(encoding="utf-8")
old = "decodePrediction.cmd.hadBranch := decode.input(BRANCH_CTRL) === BranchCtrlEnum.JAL || (decode.input(BRANCH_CTRL) === BranchCtrlEnum.B && conditionalBranchPrediction)"
new = "decodePrediction.cmd.hadBranch := False"
if source.count(new) == 1 and source.count(old) == 0:
    raise SystemExit(0)
if source.count(old) != 1:
    raise SystemExit("Unexpected upstream decode prediction logic")
path.write_text(source.replace(old, new, 1), encoding="utf-8")
