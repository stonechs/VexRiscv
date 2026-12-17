"""Prepare identical little-endian byte lanes for instruction and data RAM."""
import argparse
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("image", type=Path)
parser.add_argument("output", type=Path)
args = parser.parse_args()
image = args.image.read_bytes()
if not image or len(image) > 8192:
    raise SystemExit("Image must contain 1..8192 bytes")
image = image.ljust(8192, b"\0")
args.output.mkdir(parents=True, exist_ok=True)
for lane in range(4):
    (args.output / f"lane{lane}.hex").write_text(
        "".join(f"{b:02x}\n" for b in image[lane::4]), encoding="ascii"
    )
