"""Package only the tested V4.8.19 inputs and current Gowin outputs."""
from pathlib import Path
import hashlib
import json
import shutil
import sys

script = Path(__file__).resolve().parent
root = script.parents[1]
src = root / "src/v4819"
build = root / "build/v4819_soc"
out = Path(sys.argv[1]).resolve() if len(sys.argv)>1 else root.parent / "dist/V4.8.19"
pnr = build / "impl/pnr"

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

tests = json.loads((build / "tests.json").read_text())
for key, expected in dict(coremark=261142, dhrystone_100=39416, dhrystone_50000=19750016,
                          store_cmp="PASS", mulshift="PASS", exhaustive="PASS",
                          jtag="PASS", bypass_pipeline="PASS", rtl=digest(src / "MuraxJtag.v")).items():
    if tests.get(key) != expected:
        raise RuntimeError(f"Missing or stale test result for {key}")
inputs = {f.relative_to(src): f for f in src.rglob("*") if f.is_file() and f.name != ".gitattributes"}
for path, f in inputs.items():
    if digest(f)!=digest(build / path):
        raise RuntimeError(f"Build input changed: {path}")
files = {
    "MuraxV4.8.19.fs": pnr / "MuraxV4.fs",
    "netlist/murax_jtag_post_pnr.v": pnr / "MuraxV4.vo",
    "reports/murax_jtag_syn_rsc.xml": build / "impl/gwsynthesis/MuraxV4_syn_rsc.xml",
    "reports/area_performance.csv": root / "docs/area_performance.csv",
    "reports/tests.json": build / "tests.json",
    "reports/bypass_pipeline.log": build / "sim/bypass_pipeline/candidate/run.log",
    "reports/jtag.log": build / "sim/jtag.log",
    "README.md": root / "docs/official_v4819.md",
}
for suffix in ["_tr_content.html",".rpt.txt",".timing_paths"]:
    files["reports/murax_jtag"+suffix]=pnr / ("MuraxV4"+suffix)
for name in ["coremark","dhrystone_100","dhrystone_50000","store_cmp","exhaustive","mulshift"]:
    files[f"reports/{name}.log"]=build / "sim" / name / "sim.log"
for name in ["ftdi_transport","murax_jtag_load","murax_read_results","tangnano4k_d2xx_user1_scan"]:
    files[f"tools/jtag_port/host/{name}.py"]=root / "script/jtag_port/host" / (name+".py")
files.update({f.name:f for f in (script/"host").glob("*.ps1")})
files["reports/bypass_comparison.log"]=build/"sim/bypass_pipeline_runner.log"
files.update(inputs)
for f in files.values():
    if not f.is_file() or not f.stat().st_size: raise FileNotFoundError(f)
out.mkdir(parents=True, exist_ok=False)
for path, f in files.items():
    target=out/path
    target.parent.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(f,target)
lines=[digest(f)+"  "+f.relative_to(out).as_posix() for f in sorted(out.rglob("*")) if f.is_file()]
(out/"SHA256SUMS.txt").write_text("\n".join(lines)+"\n",encoding="utf-8")
print("Packaged",len(lines),"files in",out)
