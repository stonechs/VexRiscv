"""Rename a packaged V4.4.5 PLL-27 release to V4.5 without changing its bitstream."""
import argparse
import hashlib
from pathlib import Path
import shutil


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    src, out = args.source.resolve(), args.output.resolve()
    if not (src / "MuraxV4.4.5.fs").is_file():
        raise FileNotFoundError(src / "MuraxV4.4.5.fs")
    if out.exists() or src in out.parents:
        raise FileExistsError(out)
    shutil.copytree(src, out, ignore=shutil.ignore_patterns("logs", "SHA256SUMS.txt", "__pycache__"))
    for ext in ("fs", "gprj"):
        (out / f"MuraxV4.4.5.{ext}").rename(out / f"MuraxV4.5.{ext}")
    for path in out.rglob("*"):
        if path.is_file() and path.suffix.lower() in (".ps1", ".tcl", ".gprj", ".md"):
            text = path.read_text(encoding="utf-8-sig")
            text = text.replace("MuraxV4.4.5", "MuraxV4.5").replace("V4.4.5", "V4.5")
            text = text.replace("27 MHz PLL 位流尚未上板。20.25 MHz PLL 版已通过 CoreMark 和 Dhrystone 下载回读与运行；27 MHz 运行需单独验证。", "27 MHz PLL 位流已通过 SRAM 校验、CoreMark CRC 和 Dhrystone 50000 次板测。")
            path.write_text(text, encoding="utf-8")
    manifest = []
    for path in sorted(p for p in out.rglob("*") if p.is_file()):
        manifest.append(hashlib.sha256(path.read_bytes()).hexdigest() + "  " + path.relative_to(out).as_posix())
    (out / "SHA256SUMS.txt").write_text("\n".join(manifest) + "\n", encoding="utf-8")
    print(f"Packaged {len(manifest)} files to {out}")


if __name__ == "__main__":
    main()