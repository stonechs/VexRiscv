"""Analyze MEM retirement gaps in coremark_stall_trace_tb's CSV."""
import argparse
import csv
from collections import Counter


def instruction_type(ins):
    op, funct = ins & 127, (ins >> 12) & 7
    if op == 0x33 and ins >> 25 == 1:
        return "MUL" if funct < 4 else "DIV"
    if op in (0x13, 0x33):
        return "SHIFT" if funct in (1, 5) else "ALU"
    return {3: "LOAD", 0x23: "STORE", 0x63: "BRANCH", 0x6f: "JAL",
            0x67: "JALR", 0x37: "LUI", 0x17: "AUIPC", 0x73: "CSR"}.get(op, "OTHER")


def destination(ins):
    return (ins >> 7) & 31 if ins & 127 in (0x33, 0x13, 3, 0x67, 0x37, 0x17, 0x6f) else 0


def sources_using(ins, rd):
    if not rd:
        return ""
    op = ins & 127
    rs1 = op in (0x33, 0x13, 3, 0x67, 0x23, 0x63) and (ins >> 15) & 31 == rd
    rs2 = op in (0x33, 0x23, 0x63) and (ins >> 20) & 31 == rd
    return ("rs1" if rs1 else "") + ("rs2" if rs2 else "")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("trace")
    args = parser.parse_args()
    counts, gaps, cases, branches, flags = (Counter() for _ in range(5))
    first = last = previous = None
    cycles = retired = 0
    with open(args.trace, newline="", encoding="ascii") as f:
        for row in csv.DictReader(f):
            cycle = int(row["cycle"])
            cycles += 1
            if first is None:
                first = cycle
            last = cycle
            for flag in ("redirect", "predict", "ex_self", "ex_other", "mem_stuck"):
                if row[flag] == "1":
                    flags[flag] += 1
            if row["ret"] != "1":
                continue
            ins = int(row["mem_ins"], 16)
            pc = int(row["mem_pc"], 16)
            typ = instruction_type(ins)
            counts[typ] += 1
            retired += 1
            if previous is not None:
                old_cycle, old_ins, old_pc = previous
                old_type = instruction_type(old_ins)
                gap = cycle - old_cycle - 1
                dep = sources_using(ins, destination(old_ins))
                if gap < 0:
                    raise ValueError("Non-monotonic retirement trace")
                if gap:
                    gaps[old_type] += gap
                    key = (old_type, typ, dep or "-", gap)
                    cases[key] += 1
                if old_type == "BRANCH":
                    direction = "backward" if old_ins >> 31 else "forward"
                    outcome = "taken" if pc != (old_pc + 4) & 0xffffffff else "not_taken"
                    branches[direction, outcome] += 1
            previous = cycle, ins, pc
    boundary = cycles - retired - sum(gaps.values())
    print(f"cycles={cycles} retired={retired} bubbles={cycles-retired} CPI={cycles/retired:.4f}")
    print(f"boundary_bubbles={boundary} window={first}..{last}")
    print("retired by type:", dict(counts))
    print("gaps after type:", dict(gaps.most_common()))
    print("gap cases (producer, consumer, dependency, gap):")
    for key, n in cases.most_common():
        print(n, key)
    print("branch direction/outcome:", dict(branches))
    print("raw event flags (may overlap):", dict(flags))


if __name__ == "__main__":
    main()
