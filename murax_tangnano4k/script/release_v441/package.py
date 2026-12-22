"""Package a completed V4.4.1 Gowin build and existing benchmark images."""
import argparse
import hashlib
import shutil
from pathlib import Path
import xml.etree.ElementTree as ET

def main():
    p = argparse.ArgumentParser()
    p.add_argument("root", type=Path)
    p.add_argument("firmware", type=Path)
    p.add_argument("output", type=Path)
    args = p.parse_args()
    root, firmware, output = (x.resolve() for x in (args.root, args.firmware, args.output))
    build = root / "build/v441_soc"
    pnr = build / "impl/pnr"
    syn = build / "impl/gwsynthesis"
    templates = root / "script/release_v293"
    files = {
        build / "generated/MuraxJtag.v": "MuraxJtag.v",
        build / "gw_jtag.v": "gw_jtag.v",
        pnr / "murax_jtag.fs": "MuraxV4.4.1.fs",
        build / "netlist/murax_jtag_post_pnr.v": "netlist/murax_jtag_post_pnr.v",
        build / "murax_v44.cst": "rtl/murax_tangnano4k_jtag.cst",
        root / "src/jtag/murax_tangnano4k_jtag_v441.sdc": "rtl/murax_tangnano4k_jtag.sdc",
    }
    for path in (build / "generated").glob("MuraxJtag.v_*.bin"):
        files[path] = path.name
    for name in ("jtag_user1_word_loader_ram.v", "jtag_user1_word_loader_sync_ip.v",
                 "murax_tangnano4k_jtag_compact.v", "GoWinJtagLoader-LICENSE.txt", "VexRiscv-LICENSE.txt"):
        files[root / "src/jtag" / name] = "rtl/" + name
    for name in ("ftdi_transport.py", "murax_jtag_load.py", "murax_compact_debug.py",
                 "tangnano4k_d2xx_user1_scan.py"):
        files[root / "script/jtag_port/host" / name] = "tools/jtag_port/host/" + name
    for name in ("coremark.bin", "coremark.elf", "dhrystone_100.bin", "dhrystone_100.elf",
                 "dhrystone_100.map", "dhrystone_50000.bin", "dhrystone_50000.elf", "dhrystone_50000.map"):
        files[firmware / name] = "firmware/" + name
    for name in ("murax_jtag_tr_content.html", "murax_jtag.rpt.txt", "murax_jtag.timing_paths"):
        files[pnr / name] = "reports/" + name
    files[syn / "murax_jtag_syn_rsc.xml"] = "reports/murax_jtag_syn_rsc.xml"
    if output.exists():
        raise FileExistsError(output)
    if len(list((build / "generated").glob("MuraxJtag.v_*.bin"))) != 4:
        raise ValueError("Expected four instruction RAM images")
    for source in files:
        if not source.is_file():
            raise FileNotFoundError(source)
    output.mkdir(parents=True)
    for source, relative in files.items():
        dest = output / relative
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, dest)
    for name in ("program_fpga_sram.ps1", "download_dhrystone.ps1", "read_debug.ps1"):
        text = (templates / name).read_text(encoding="utf-8-sig").replace("MuraxV2.9.3.fs", "MuraxV4.4.1.fs")
        (output / name).write_text(text, encoding="utf-8")
    debug_script = output / "read_debug.ps1"
    debug_script.write_text(debug_script.read_text(encoding="utf-8").replace(
        "murax_jtag_debug.py", "murax_compact_debug.py"), encoding="utf-8")
    text = (output / "download_dhrystone.ps1").read_text(encoding="utf-8")
    (output / "download_coremark.ps1").write_text(text.replace("dhrystone_50000.bin", "coremark.bin")
        .replace("dhrystone_load.log", "coremark_load.log"), encoding="utf-8")
    project = """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE gowin-fpga-project>
<Project><Template>FPGA</Template><Version>5</Version>
<Device name="GW1NSR-4C" pn="GW1NSR-LV4CQN48PC6/I5">gw1nsr4c-000</Device>
<FileList>
<File path="MuraxJtag.v" type="file.verilog" enable="1"/>
<File path="gw_jtag.v" type="file.verilog" enable="1"/>
<File path="rtl/jtag_user1_word_loader_ram.v" type="file.verilog" enable="1"/>
<File path="rtl/jtag_user1_word_loader_sync_ip.v" type="file.verilog" enable="1"/>
<File path="rtl/murax_tangnano4k_jtag_compact.v" type="file.verilog" enable="1"/>
<File path="rtl/murax_tangnano4k_jtag.cst" type="file.cst" enable="1"/>
<File path="rtl/murax_tangnano4k_jtag.sdc" type="file.sdc" enable="1"/>
</FileList></Project>
    """
    (output / "MuraxV4.4.1.gprj").write_text(project, encoding="utf-8")
    (output / "build_gowin.tcl").write_text(
        "open_project MuraxV4.4.1.gprj\nset_option -verilog_std sysv2017\n"
        "set_option -top_module murax_tangnano4k_jtag\nset_option -use_jtag_as_gpio 0\n"
        "set_option -bit_security 0\nset_option -gen_verilog_sim_netlist 1\n"
        "set_option -place_option 2\nset_option -route_option 1\nrun all\nexit\n", encoding="utf-8")
    (output / "README.md").write_text((root / "script/release_v441/README.md").read_text(encoding="utf-8"), encoding="utf-8")
    (output / "reports/resources.md").write_text((root / "docs/official_v441.md").read_text(encoding="utf-8"), encoding="utf-8")
    entries = []
    for path in sorted(p for p in output.rglob("*") if p.is_file()):
        entries.append(hashlib.sha256(path.read_bytes()).hexdigest() + "  " + path.relative_to(output).as_posix())
    (output / "SHA256SUMS.txt").write_text("\n".join(entries) + "\n", encoding="utf-8")
    print(f"Packaged {len(entries)} files to {output}")

if __name__ == "__main__":
    main()
