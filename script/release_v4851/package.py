"""Package a verified V4.8.51 Gowin project without overwriting existing deliveries."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[2]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def package(build, output):
    tests = json.loads((build / "tests.json").read_text(encoding="utf-8"))
    proof = json.loads((build / "coremark_control.json").read_text(encoding="utf-8"))
    rtl_hash = digest(build / "MuraxJtag.v")
    if tests["rtl"] != rtl_hash or proof["rtl"] != rtl_hash:
        raise ValueError("Regression evidence does not match the generated RTL")
    if digest(build / "firmware/coremark.bin") != proof["image_sha256"]:
        raise ValueError("CoreMark image differs from the regression input")
    for name in ("jtag_user1_word_loader_ram.v", "jtag_user1_word_loader_sync_ip.v"):
        if digest(build / "rtl" / name) != digest(ROOT / "src/v4850/rtl" / name):
            raise ValueError(f"Stale board RTL: {name}")
    # The build script sets the top-level parameter defaults for these options.
    original = (ROOT / "src/v4850/rtl/top.v").read_bytes()
    actual = (build / "rtl/top.v").read_bytes()
    variants = [original.replace(b"parameter CHECK_BOUNDS = 0", b"parameter CHECK_BOUNDS = " + str(bounds).encode())
                .replace(b"parameter CHECK_ALIGNMENT = 1", b"parameter CHECK_ALIGNMENT = " + str(align).encode())
                for bounds in (0, 1) for align in (0, 1)]
    if actual not in variants:
        raise ValueError("Stale board RTL: top.v")
    sdc = "murax_tangnano4k_jtag.sdc"
    if digest(build / "rtl" / sdc) != digest(Path(__file__).resolve().parent / sdc):
        raise ValueError("Stale timing constraints")
    if output.exists():
        raise FileExistsError(output)
    bitstream = build / "impl/pnr/MuraxV4.fs"
    if not bitstream.is_file():
        raise FileNotFoundError(bitstream)
    output.mkdir(parents=True)
    for name in ("MuraxJtag.v", "gw_jtag.v", "MuraxV4.8.51.gprj"):
        shutil.copy2(build / name, output / name)
    for path in build.glob("MuraxJtag.v_*.bin"):
        shutil.copy2(path, output / path.name)
    shutil.copytree(build / "rtl", output / "rtl")
    (output / "firmware").mkdir()
    for name in ("coremark.bin", "dhrystone_100.bin"):
        shutil.copy2(build / "firmware" / name, output / "firmware" / name)
    shutil.copy2(bitstream, output / "MuraxV4.8.51.fs")
    tools = output / "tools/jtag_port/host"
    tools.mkdir(parents=True)
    for path in (ROOT / "script/jtag_port/host").glob("*.py"):
        shutil.copy2(path, tools / path.name)
    programmer = (ROOT / "dist/V2.9.3/program_fpga_sram.ps1").read_text(encoding="utf-8-sig")
    programmer = programmer.replace("MuraxV2.9.3.fs", "MuraxV4.8.51.fs")
    programmer = programmer.replace(
        "'C:/Gowin/Gowin_V1.9.11.03_Education_x64/Programmer/bin/programmer_cli.exe'",
        '"$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/Programmer/bin/programmer_cli.exe"')
    (output / "program_fpga_sram.ps1").write_text(programmer, encoding="utf-8")
    (output / "download_dhrystone.ps1").write_text("""param(
    [string]$Image = (Join-Path $PSScriptRoot 'firmware/dhrystone_100.bin'),
    [string]$Python = 'python',
    [int]$Channel = 0,
    [string]$Ftd2xx = "$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/Programmer/bin/ftd2xx.dll"
)
$ErrorActionPreference = 'Stop'
if (!(Test-Path -LiteralPath $Image -PathType Leaf)) { throw "Missing image: $Image" }
& $Python '-B' (Join-Path $PSScriptRoot 'tools/jtag_port/host/murax_jtag_load.py') $Image --memory-bytes 12288 --channel $Channel --ftd2xx $Ftd2xx --log (Join-Path $PSScriptRoot 'logs/dhrystone_load.log')
if ($LASTEXITCODE -ne 0) { throw "RAM download failed" }
""", encoding="utf-8")
    (output / "read_debug.ps1").write_text("""param(
    [int]$Count = 3,
    [string]$Python = 'python',
    [int]$Channel = 0,
    [string]$Ftd2xx = "$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/Programmer/bin/ftd2xx.dll"
)
& $Python '-B' (Join-Path $PSScriptRoot 'tools/jtag_port/host/murax_compact_debug.py') --count $Count --channel $Channel --ftd2xx $Ftd2xx
if ($LASTEXITCODE -ne 0) { throw "Debug read failed" }
""", encoding="utf-8")
    (output / "README.md").write_text("""# Murax Tang Nano 4K V4.8.51

V4.8.51 优化 CPU 取指、RS1 和 Load 选择逻辑，共用 RAM 读回路径，定时器改用 32 位进位链。
整机使用 734 LUT、238 FF、77 ALU、558 CLS、8 BSRAM 和 2 DSP。CPU 综合为 530 LUT、108 FF、42 ALU。
全局 Fmax 为 27.042 MHz，27 MHz 下 Setup 和 Hold 均无违规。最差 Setup 余量仅 0.058 ns，尚未上板验证。
CoreMark 单次 RTL 仿真 260113 拍，3.8445 CoreMark/MHz，按 27 MHz 折算 103.80 分。单次仿真未满足正式 10 秒计分要求。
Dhrystone 100 次 38215 拍，1.4893 DMIPS/MHz，按 27 MHz 折算 40.21 DMIPS。
定时器计数值在复位后的首个时钟上升沿清零。JTAG 接管 RAM 依赖现有 APB 桥的单拍响应，采样裕量仍需上板验证。

## 使用

```powershell
./program_fpga_sram.ps1 -CheckOnly
./program_fpga_sram.ps1
./download_dhrystone.ps1
./read_debug.ps1 -Count 3
```

编程脚本写入配置 SRAM。脚本默认使用当前用户目录下的 Gowin Education 1.9.11.03。
其他安装位置可用 -Programmer 或 -Ftd2xx 指定。
Gowin 工程为 MuraxV4.8.51.gprj，位流为 MuraxV4.8.51.fs。
工程需要同目录的 MuraxJtag.v_*.bin 初始化文件。
firmware/ 包含 CoreMark 和 Dhrystone 镜像。
SHA256SUMS.txt 包含交付件校验值。
""", encoding="utf-8")
    files = sorted(p for p in output.rglob("*") if p.is_file())
    (output / "SHA256SUMS.txt").write_text(
        "".join(f"{digest(p)}  {p.relative_to(output).as_posix()}\n" for p in files),
        encoding="utf-8")
    print(f"Packaged {len(files)} files in {output}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build", type=Path, default=ROOT / "build/v4851_soc")
    parser.add_argument("--output", type=Path, default=ROOT / "dist/V4.8.51")
    args = parser.parse_args()
    package(args.build.resolve(), args.output.resolve())
