"""Apply the decode prediction handshake fix to the private SBT source tree."""
from pathlib import Path
import sys


def patch_prediction(stage: Path) -> None:
    path = stage / "src/main/scala/vexriscv/plugin/Fetcher.scala"
    source = path.read_bytes()
    old = b"predictionJumpInterface.valid := decode.arbitration.isValid && decodePrediction.cmd.hadBranch"
    new = b"predictionJumpInterface.valid := decode.arbitration.isFiring && decodePrediction.cmd.hadBranch"
    if source.count(new) == 1 and source.count(old) == 0:
        return
    if source.count(old) != 1 or source.count(new) != 0:
        raise ValueError(f"Unexpected prediction logic in {path}")
    path.write_bytes(source.replace(old, new, 1))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Usage: patch_prediction.py <private SBT stage>")
    patch_prediction(Path(sys.argv[1]))
