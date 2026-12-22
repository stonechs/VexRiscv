"""Prepare a private CoreMark main with a CRC-only mailbox report."""
from pathlib import Path
import sys

source = Path(sys.argv[1]).read_text(encoding="utf-8")
changes = (
    ('#include "coremark.h"',
     '#include "coremark.h"\n'
     '/* The platform reports CRC and cycles through the mailbox. */\n'
     '#define ee_printf(...) ((void)0)'),
    ("    total_errors += check_data_types();",
     "    total_errors += check_data_types();\n    ee_s16 crc_errors = total_errors;"),
    ("    portable_fini(&(results[0].port));",
     "    extern void coremark_report(int, int, ee_u32);\n"
     "    coremark_report(crc_errors, known_id, total_time);\n"
     "    portable_fini(&(results[0].port));"),
)
for old, new in changes:
    if source.count(old) != 1:
        raise SystemExit("Unexpected CoreMark source: " + old)
    source = source.replace(old, new, 1)
Path(sys.argv[2]).write_text(source, encoding="utf-8")
