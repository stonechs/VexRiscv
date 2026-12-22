"""Assemble the V2.9.1 release from verified local build outputs."""
import argparse
import hashlib
from pathlib import Path
import shutil


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("root", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    root = args.root.resolve()
    output = args.output.resolve()
    build = root / "build/v291_soc"
    firmware = root / "build/dhrystone/split4k/selectbuiltin/relax/o3/noinline/word"
    templates = root / "script/release_v291"
    rtl = root / "src/jtag"
    host = root / "script/jtag_port/host"
    files = {
        build / "generated/MuraxJtag.v": "MuraxJtag.v",
        build / "gw_jtag.v": "gw_jtag.v",
        build / "impl/pnr/murax_jtag.fs": "MuraxV2.9.1.fs",
        build / "netlist/murax_jtag_post_pnr.v": "netlist/murax_jtag_post_pnr.v",
    }
    for path in (build / "generated").glob("MuraxJtag.v_*.bin"):
        files[path] = path.name
    for name in ("jtag_user1_word_loader_ram.v", "jtag_user1_word_loader_sync_ip.v",
                 "murax_tangnano4k_jtag_v23.v", "murax_tangnano4k_jtag.cst",
                 "murax_tangnano4k_jtag.sdc", "GoWinJtagLoader-LICENSE.txt",
                 "VexRiscv-LICENSE.txt"):
        files[rtl / name] = "rtl/" + name
    for name in ("ftdi_transport.py", "murax_jtag_load.py", "murax_jtag_debug.py",
                 "tangnano4k_d2xx_user1_scan.py"):
        files[host / name] = "tools/jtag_port/host/" + name
    for name in ("program_fpga_sram.ps1", "download_dhrystone.ps1", "read_debug.ps1"):
        files[templates / name] = name
    for ext in ("bin", "elf"):
        files[root / f"build/v291_coremark/coremark.{ext}"] = f"firmware/coremark.{ext}"
    files[templates / "README.md"] = "README.md"
    for iterations in (100, 50000):
        for ext in ("bin", "elf", "map"):
            files[firmware / f"zmmul/run-{iterations}/dhrystone.{ext}"] = f"firmware/dhrystone_{iterations}.{ext}"
    if len(list((build / "generated").glob("MuraxJtag.v_*.bin"))) != 4:
        raise RuntimeError("Expected four instruction RAM initialization files")
    for source in files:
        if not source.is_file():
            raise FileNotFoundError(source)
    if output.exists():
        raise FileExistsError(f"Refusing to overwrite {output}")
    output.mkdir(parents=True)
    for source, destination in files.items():
        dest = output / destination
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, dest)
    project = """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE gowin-fpga-project>
<Project><Template>FPGA</Template><Version>5</Version>
<Device name="GW1NSR-4C" pn="GW1NSR-LV4CQN48PC6/I5">gw1nsr4c-000</Device>
<FileList>
<File path="MuraxJtag.v" type="file.verilog" enable="1"/>
<File path="gw_jtag.v" type="file.verilog" enable="1"/>
<File path="rtl/jtag_user1_word_loader_ram.v" type="file.verilog" enable="1"/>
<File path="rtl/jtag_user1_word_loader_sync_ip.v" type="file.verilog" enable="1"/>
<File path="rtl/murax_tangnano4k_jtag_v23.v" type="file.verilog" enable="1"/>
<File path="rtl/murax_tangnano4k_jtag.cst" type="file.cst" enable="1"/>
<File path="rtl/murax_tangnano4k_jtag.sdc" type="file.sdc" enable="1"/>
</FileList></Project>
"""
    (output / "MuraxV2.9.1.gprj").write_text(project, encoding="utf-8")
    entries = []
    for path in sorted(p for p in output.rglob("*") if p.is_file()):
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        entries.append(f"{digest}  {path.relative_to(output).as_posix()}")
    (output / "SHA256SUMS.txt").write_text("\n".join(entries) + "\n", encoding="utf-8")
    print(f"Packaged {len(entries)} files to {output}")


if __name__ == "__main__":
    main()
