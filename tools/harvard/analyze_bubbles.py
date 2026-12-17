import argparse
import csv
from collections import Counter


def instruction(word):
    x = int(word, 16)
    op, f3 = x & 127, (x >> 12) & 7
    if op == 0x67:
        rd, rs1, imm = (x >> 7) & 31, (x >> 15) & 31, x >> 20
        return "RET" if rd == 0 and rs1 in (1, 5) and imm == 0 else "JALR"
    if op == 0x13:
        return "shiftI" if f3 in (1, 5) else "ALUi"
    if op == 0x33:
        return "MUL/DIV" if x >> 25 == 1 else "ALUr"
    return {3: "LD", 35: "ST", 99: "BR", 111: "JAL", 55: "LUI",
            23: "AUIPC", 115: "SYS"}.get(op, f"op{op:02x}")


def load_rows(path):
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def classify_gap(rows, a, b):
    prev, nxt = rows[a], rows[b]
    word = int(prev["mem_insn"], 16)
    discontinuity = int(nxt["mem_pc"], 16) != (int(prev["mem_pc"], 16) + 4) & 0xffffffff
    if word & 127 == 0x67 and discontinuity:
        return "RET redirect" if instruction(prev["mem_insn"]) == "RET" else "JALR redirect"
    # STATIC predicts conditional branches with a negative displacement taken.
    if word & 127 == 0x63 and bool(word >> 31) != discontinuity:
        return "branch backward not taken" if word >> 31 else "branch forward taken"
    if prev["exec_self"] == "1" and instruction(prev["execute_insn"]) == "shiftI":
        return "light shift self stall"
    if prev["src0"] == "1" or prev["src1"] == "1":
        return "dependency " + instruction(prev["mem_insn"]) + " -> " + instruction(nxt["mem_insn"])
    return "other " + instruction(prev["mem_insn"]) + " -> " + instruction(nxt["mem_insn"])


def compare(path_a, path_b):
    a, b = load_rows(path_a), load_rows(path_b)
    ra = [i for i, x in enumerate(a) if x["retired"] == "1"]
    rb = [i for i, x in enumerate(b) if x["retired"] == "1"]
    if len(ra) != len(rb) or any(
        (a[i]["mem_pc"], a[i]["mem_insn"]) != (b[j]["mem_pc"], b[j]["mem_insn"])
        for i, j in zip(ra, rb)
    ):
        raise ValueError("Retired instruction sequences differ")
    delta = Counter()
    for k in range(1, len(ra)):
        ai, aj = ra[k-1:k+1]
        bi, bj = rb[k-1:k+1]
        extra = (aj-ai) - (bj-bi)
        if extra:
            prev, nxt = a[ai], a[aj]
            x, y = int(prev["mem_insn"], 16), int(nxt["mem_insn"], 16)
            key = (instruction(prev["mem_insn"]), (x >> 12) & 7,
                   instruction(nxt["mem_insn"]), (y >> 12) & 7)
            delta[key] += extra
    print(f"Matched {len(ra)} retired instructions; inter-retirement cycle delta A-B:")
    for key, value in delta.most_common():
        print(f"  {key}: {value}")
    print("Boundary cycle delta:", (ra[0] + len(a)-1-ra[-1]) -
          (rb[0] + len(b)-1-rb[-1]))


def analyze(path):
    rows = load_rows(path)
    retired = [i for i, row in enumerate(rows) if row["retired"] == "1"]
    holes = len(rows) - len(retired)
    print(f"cycles={len(rows)} retired={len(retired)} holes={holes} "
          f"hole_pct={100*holes/len(rows):.3f}")
    print(f"boundary_holes={retired[0]}+{len(rows)-1-retired[-1]}")
    pairs, previous, lengths = Counter(), Counter(), Counter()
    for a, b in zip(retired, retired[1:]):
        n = b - a - 1
        if not n:
            continue
        first, last = rows[a], rows[b]
        redirected = int(last["mem_pc"], 16) != (int(first["mem_pc"], 16) + 4) & 0xffffffff
        prev, nxt = instruction(first["mem_insn"]), instruction(last["mem_insn"])
        previous[(prev, redirected)] += n
        pairs[(prev, nxt, redirected)] += n
        lengths[n] += 1
    causes = Counter()
    for a, b in zip(retired, retired[1:]):
        if b > a + 1:
            causes[classify_gap(rows, a, b)] += b - a - 1
    print("gap classification (inferred from retired PCs and stage signals):")
    for key, value in causes.most_common():
        print(f"  {key}: {value}")
    print("holes by previous instruction and PC discontinuity:")
    for key, value in previous.most_common():
        print(f"  {key}: {value}")
    print("gap lengths (cycles: occurrences):", dict(sorted(lengths.items())))
    print("top instruction pairs (previous, next, PC discontinuity):")
    for key, value in pairs.most_common(20):
        print(f"  {key}: {value}")
    flags = ("mem_valid", "exec_valid", "exec_fire", "exec_stuck", "exec_remove",
             "exec_self", "exec_other", "src0", "src1", "correction",
             "dbus_cmd", "dbus_rsp")
    print("signal counts on hole cycles / preceding cycle:")
    for flag in flags:
        now = sum(row[flag] == "1" for row in rows if row["retired"] == "0")
        before = sum(rows[i-1][flag] == "1" for i in range(1, len(rows))
                     if rows[i]["retired"] == "0")
        print(f"  {flag}: {now} / {before}")
    return holes


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Analyze end-stage holes in a Dhrystone RTL trace")
    parser.add_argument("trace")
    parser.add_argument("--compare", help="Compare against a second trace with the same instructions")
    args = parser.parse_args()
    analyze(args.trace)
    if args.compare:
        compare(args.trace, args.compare)
