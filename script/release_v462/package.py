"""Package V4.6.2 using a V4.6.1 delivery as the template."""
import hashlib
from pathlib import Path
import shutil
import stat
import sys

base, build, firmware, out = map(Path, sys.argv[1:5])
if out.exists():
    if '--resume' not in sys.argv:
        raise FileExistsError(out)
else:
    shutil.copytree(base, out, ignore=shutil.ignore_patterns('SHA256SUMS.txt'))
    for old in ('MuraxV4.6.1.fs', 'MuraxV4.6.1.gprj'):
        (out / old).rename(out / old.replace('4.6.1', '4.6.2'))
for p in out.rglob('*'):
    if p.is_file():
        p.chmod(stat.S_IREAD | stat.S_IWRITE)
for p in out.rglob('*'):
    if p.is_file() and p.suffix.lower() in ('.ps1', '.gprj', '.md'):
        p.write_text(p.read_text(encoding='utf-8-sig').replace('V4.6.1', 'V4.6.2'), encoding='utf-8')
pnr = build / 'impl/pnr'
files = {
    pnr / 'murax_jtag.fs': 'MuraxV4.6.2.fs',
    pnr / 'murax_jtag.vo': 'netlist/murax_jtag_post_pnr.v',
    build / 'generated/MuraxJtag.v': 'MuraxJtag.v',
    build / 'murax_v445.cst': 'rtl/murax_tangnano4k_jtag.cst',
    build / 'v445.sdc': 'rtl/murax_tangnano4k_jtag.sdc',
    build / 'impl/gwsynthesis/murax_jtag_syn_rsc.xml': 'reports/murax_jtag_syn_rsc.xml',
}
for name in ('murax_jtag_tr_content.html', 'murax_jtag.rpt.txt', 'murax_jtag.timing_paths'):
    files[pnr / name] = 'reports/' + name
for case in ('coremark', 'dhrystone_100', 'dhrystone_50000'):
    stem = 'coremark' if case == 'coremark' else 'dhrystone'
    for f in (firmware / case).glob(stem + '.*'):
        files[f] = f'firmware/{case}.{f.suffix[1:]}' if case != 'coremark' else f'firmware/coremark{f.suffix}'
for f in (build / 'generated').glob('MuraxJtag.v_*.bin'):
    files[f] = f.name
for src, dest in files.items():
    shutil.copyfile(src, out / dest)
(out / 'README.md').write_text(
    '# Murax V4.6.2\n\n跳转目标采用 14 位计算，超出 16 KiB 的目标会回绕。'
    '数据访问保持 32 位。Fmax 24.922 MHz，27 MHz 约束未满足。尚未上板。\n\n'
    '使用 program_fpga_sram.ps1 加载位流，download_coremark.ps1 或 '
    'download_dhrystone.ps1 下载程序。结束后运行 read_results.ps1 读取结果。\n', encoding='utf-8')
shutil.copyfile(Path(__file__).with_name('resources.md'), out / 'reports/resources.md')
lines = [hashlib.sha256(p.read_bytes()).hexdigest() + '  ' + p.relative_to(out).as_posix()
         for p in sorted(out.rglob('*')) if p.is_file()]
(out / 'SHA256SUMS.txt').write_text('\n'.join(lines) + '\n', encoding='utf-8')
