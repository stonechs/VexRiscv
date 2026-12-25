"""Specialize the untimed CoreMark main for this fixed bare-metal port."""
from pathlib import Path
import sys

source = Path(sys.argv[1]).read_text(encoding="utf-8")
marker = "#ifndef MAIN_FUNC_NAME"
if source.count(marker) != 1:
    raise SystemExit("Unexpected CoreMark main")
prefix = source.split(marker, 1)[0]
tail = Path(__file__).with_name("coremark_main_compact.c").read_text(encoding="utf-8")
Path(sys.argv[2]).write_text(prefix + tail, encoding="utf-8")
