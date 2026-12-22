"""Release placement members whose names change with 14-bit target arithmetic."""
from pathlib import Path
import re
import sys

root = Path(sys.argv[1])
constraints = root / 'murax_v445.cst'
source = constraints.read_text(encoding='utf-8')
removed = []

def filter_group(match):
    def filter_member(member):
        name = member.group(1)
        if not any(part in name for part in ('decode_PC_REL_TARGET1', 'execute_TargetStaticBranchPlugin_jalrTarget')):
            return member.group(0)
        removed.append(name)
        return ''
    return re.sub(r'"([^"]+)"', filter_member, match.group(0))

source = re.sub(r'GROUP cpu_logic[^\n]*', filter_group, source)
source = re.sub(r'^GROUP cpu_logic \+?= \{[ \t]*\};[ \t]*\n', '', source, flags=re.M)
source = re.sub(r'GROUP cpu_logic \+=', 'GROUP cpu_logic =', source, count=1)
constraints.write_text(source, encoding='utf-8')
print(f'Removed {len(removed)} target arithmetic placement members')
