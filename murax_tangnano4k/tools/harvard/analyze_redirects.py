from pathlib import Path
def read(path):
    rows = [line.split(",") for line in Path(path).read_text().splitlines()]
    return [r for r in rows if r[4] == "1"]
import argparse
p = argparse.ArgumentParser(description="Compare retirement gaps by preceding redirect")
p.add_argument("baseline")
p.add_argument("experiment")
args = p.parse_args()
a, b = read(args.baseline), read(args.experiment)
if len(a) != len(b) or any(x[1:3] != y[1:3] for x, y in zip(a, b)):
    raise SystemExit("Retired PC/instruction sequences differ")
from collections import Counter
counts, extra = Counter(), Counter()
for i in range(1, len(a)):
    prev, cur = a[i-1], a[i]
    redirected = int(cur[1], 16) != (int(prev[1], 16) + 4) & 0xffffffff
    key = (hex(int(prev[2], 16) & 127), redirected)
    counts[key] += 1
    extra[key] += (int(b[i][0]) - int(b[i-1][0])) - (int(cur[0]) - int(prev[0]))
print(f"Matched {len(a)} instructions")
for key in sorted(counts):
    print(f"previous opcode={key[0]} redirect={key[1]} count={counts[key]} extra_cycles={extra[key]}")
print(f"Total extra inter-retirement cycles: {sum(extra.values())}")
