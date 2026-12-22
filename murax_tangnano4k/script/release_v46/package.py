"""Package a V4.6.1 build using the V4.5.2 firmware and board scripts."""
import argparse
import hashlib
from pathlib import Path
import shutil
import stat


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("build", type=Path)
    p.add_argument("base", type=Path)
    p.add_argument("output", type=Path)
    a = p.parse_args()
    build, base, out = (x.resolve() for x in (a.build, a.base, a.output))
    if out.exists() or base in out.parents:
        raise FileExistsError(out)
    pnr = build / "impl/pnr"
    files = {
        pnr / "murax_jtag.fs": "MuraxV4.6.1.fs",
        pnr / "murax_jtag.vo": "netlist/murax_jtag_post_pnr.v",
        pnr / "murax_jtag_tr_content.html": "reports/murax_jtag_tr_content.html",
        pnr / "murax_jtag.rpt.txt": "reports/murax_jtag.rpt.txt",
        pnr / "murax_jtag.timing_paths": "reports/murax_jtag.timing_paths",
        build / "impl/gwsynthesis/murax_jtag_syn_rsc.xml": "reports/murax_jtag_syn_rsc.xml",
        build / "generated/MuraxJtag.v": "MuraxJtag.v",
        build / "murax_v445.cst": "rtl/murax_tangnano4k_jtag.cst",
        build / "v445.sdc": "rtl/murax_tangnano4k_jtag.sdc",
        Path(__file__).parent / "top.v": "rtl/top.v",
        Path(__file__).parent / "read_results.ps1": "read_results.ps1",
        Path(__file__).parent / "delivery_readme.md": "README.md",
        Path(__file__).parents[1] / "jtag_port/host/murax_read_results.py":
            "tools/jtag_port/host/murax_read_results.py",
        Path(__file__).parent / "resources.md": "reports/resources.md",
    }
    firmware = build.parent / "v46_firmware"
    for ext in ("bin", "elf"):
        files[firmware / "coremark" / f"coremark.{ext}"] = f"firmware/coremark.{ext}"
    for n in (100, 50000):
        for ext in ("bin", "elf", "map"):
            files[firmware / f"dhrystone_{n}" / f"dhrystone.{ext}"] = f"firmware/dhrystone_{n}.{ext}"
    for f in (build / "generated").glob("MuraxJtag.v_*.bin"):
        files[f] = f.name
    for f in files:
        if not f.is_file():
            raise FileNotFoundError(f)
    shutil.copytree(base, out, ignore=shutil.ignore_patterns(
        "logs", "SHA256SUMS.txt", "murax_compact_debug.py"))
    (out / "MuraxV4.5.2.fs").rename(out / "MuraxV4.6.1.fs")
    (out / "MuraxV4.5.2.gprj").rename(out / "MuraxV4.6.1.gprj")
    for path in out.rglob("*"):
        if path.is_file() and path.suffix.lower() in (".ps1", ".tcl", ".gprj"):
            text = path.read_text(encoding="utf-8-sig").replace("MuraxV4.5.2.", "MuraxV4.6.1.")
            path.write_text(text, encoding="utf-8")
    for src, name in files.items():
        dest = out / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        if dest.exists():
            dest.chmod(stat.S_IREAD | stat.S_IWRITE)
        shutil.copy2(src, dest)
    # Preserve the familiar entry point with the new RAM-based reader.
    debug_entry = out / "read_debug.ps1"
    if debug_entry.exists():
        debug_entry.chmod(stat.S_IREAD | stat.S_IWRITE)
    shutil.copy2(out / "read_results.ps1", debug_entry)
    lines = [hashlib.sha256(f.read_bytes()).hexdigest() + "  " + f.relative_to(out).as_posix()
             for f in sorted(p for p in out.rglob("*") if p.is_file())]
    (out / "SHA256SUMS.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Packaged {len(lines)} files to {out}")


if __name__ == "__main__":
    main()
