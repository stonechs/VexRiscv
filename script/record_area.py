"""Update the area ledger from finished Gowin builds and RTL simulation logs."""
import argparse
import csv
import hashlib
import json
import re
from pathlib import Path
from xml.etree import ElementTree as ET

root = Path(__file__).resolve().parents[1]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read_run(version, folder):
    tests = json.loads((folder / 'tests.json').read_text())
    rtl = digest(folder / 'MuraxJtag.v')
    if rtl != tests['rtl']:
        raise ValueError(f'{version} RTL does not match regression')
    if 'register_file_sha256' in tests:
        image = folder / 'MuraxJtag.v_toplevel_system_cpu_RegFilePlugin_regFile.bin'
        if digest(image) != tests['register_file_sha256']:
            raise ValueError(f'{version} register file image does not match regression')
    source = root / 'src' / version.lower().replace('.', '')
    # Newer releases may store only board RTL here and generate the CPU from Scala.
    if source.is_dir() and not (source / 'MuraxJtag.v').is_file() and not (source / 'rtl').is_dir() and not (source / 'firmware').is_dir():
        raise ValueError(f'{version} release source is incomplete')
    if (source / 'MuraxJtag.v').is_file() and digest(source / 'MuraxJtag.v') != rtl:
        raise ValueError(f'{version} RTL differs from release source')
    impl = folder / 'impl'
    cpu = ET.parse(impl / 'gwsynthesis/MuraxV4_syn_rsc.xml').find(".//SubModule[@name='system_cpu']")
    rpt = (impl / 'pnr/MuraxV4.rpt.txt').read_text(errors='replace')
    timing = (impl / 'pnr/MuraxV4_tr_content.html').read_text(errors='replace')
    table = timing.split('name="Max_Frequency_Report"')[1].split('</table>')[0]
    clock = re.search(r'<td>sys_clk</td>\s*<td>[^<]+</td>\s*<td[^>]*>([0-9.]+)\(MHz\)', table)
    mhz = float(clock[1])
    row = dict(version=version)
    for resource, key in [('Lut', 'lut'), ('Register', 'ff'), ('Alu', 'alu')]:
        row['cpu_' + key] = int(cpu.get('T_' + resource).split('(')[0])
    row['soc_lut'], row['soc_alu'] = map(int, re.search(r'(\d+) LUT, (\d+) ALU', rpt).groups())
    for name in ('Register', 'CLS', 'BSRAM', 'DSP'):
        key = 'ff' if name == 'Register' else name.lower()
        row['soc_' + key] = int(re.search(r'^\s*' + name + r'\s*\|\s*(\d+)/', rpt, re.M)[1])
    row['fmax_mhz'] = f'{mhz:.3f}'
    # V4.8.38 and later score the short run. Never pick up a stale long log.
    release = re.fullmatch(r'V(\d+)\.(\d+)\.(\d+)', version)
    short = release is not None and tuple(map(int, release.groups())) >= (4, 8, 38)
    for case in ('coremark', 'dhrystone_100', 'dhrystone_50000'):
        if short and case == 'dhrystone_50000':
            row['dhrystone_50000_cycles'] = ''
            continue
        log = (folder / 'sim' / case / 'sim.log').read_text()
        cycles = int(re.search(r'PASS benchmark cycles=(\d+)', log)[1])
        # The original V4.6.2 long run was logged separately.
        if cycles <= 0 or (tests.get(case) != cycles and not
                (version == 'V4.6.2' and case == 'dhrystone_50000' and case not in tests)):
            raise ValueError(f'{version} inconsistent {case} cycles')
        row[case + '_cycles'] = cycles
    row['coremark_comparison'] = 'historical_unverified'
    control = folder / 'coremark_control.json'
    if control.is_file():
        proof = json.loads(control.read_text(encoding='utf8'))
        allowed = {
            'V4.8.29': ('original', 'd22119e8f839bdd5a2f3053b1dca564ba1d7e67819a30f9820bb380513044939'),
            'V4.8.30': ('simple', 'c4749f189a628969d7beebb5259a3d2bf810def8d538965d92309eab06b2d3d8'),
            'V4.8.31': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.32': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.33': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.34': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.35': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.36': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.37': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.38': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.39': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.40': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.41': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.42': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.44': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.45': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.46': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.47': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.48': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.50': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.51': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.49': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
            'V4.8.43': ('single', '0f1be84459c3a51739b5cb4f05d274b4c6a14e39c23453402beb3e2c479d1132'),
        }
        if version not in allowed or (proof['mode'], proof['image_sha256']) != allowed[version] or proof['rtl'] != rtl or (proof['cycles'], proof['retired']) != (260113, 250881):
            raise ValueError(f'{version} invalid controlled CoreMark evidence')
        row['coremark_cycles'] = proof['cycles']
        row['coremark_comparison'] = proof['comparison_group']
    elif version in ('V4.8.30', 'V4.8.31'):
        row['coremark_comparison'] = 'llvm21_rebuild_unmatched'
    cm = 1_000_000 / row['coremark_cycles']
    iterations = 100 if short else 50_000
    dm = iterations * 1_000_000 / (1757 * row[f'dhrystone_{iterations}_cycles'])
    row.update(coremark_per_mhz=f'{cm:.4f}', dmips_per_mhz=f'{dm:.4f}',
               estimated_coremark_at_fmax=f'{cm * mhz:.2f}', estimated_dmips_at_fmax=f'{dm * mhz:.2f}',
               rtl_sha256=rtl)
    return row


def write_ledger(path, runs, experiments=False):
    rows = {}
    if path.exists():
        with path.open(encoding='utf-8-sig', newline='') as f:
            rows = {r['version']: r for r in csv.DictReader(f)}
    for name, folder in runs:
        rows[name] = read_run(name, folder)
    for row in rows.values():
        row.setdefault('coremark_comparison', 'historical_unverified')
        row['dhrystone_score_iterations'] = 50000 if row['dhrystone_50000_cycles'] else 100
        # Only show a board-clock estimate if the global Fmax supports it.
        row['estimated_coremark_at_27mhz'] = (
            f"{27_000_000 / int(row['coremark_cycles']):.2f}"
            if float(row['fmax_mhz']) >= 27 else '')
    if not experiments:
        rows = dict(sorted(rows.items(), key=lambda p: tuple(map(int, p[0][1:].split('.')))))
    with path.open('w', encoding='utf-8-sig', newline='') as f:
        out = csv.DictWriter(f, fieldnames=list(next(iter(rows.values()))), lineterminator='\n')
        out.writeheader()
        out.writerows(rows.values())
    title = 'V4.8.12 流水线实验' if experiments else '资源优化历版'
    lines = [f'# {title}性能与资源记录', '', f'[下载 CSV]({path.name}) · GW1NSR-4C · Gowin Education 1.9.11.03', '',
             'CPU 取综合报告 system_cpu 子树，整机取布线报告。CLS 是整机占用，Fmax 取 sys_clk 全局报告。BSRAM 和 DSP 数量见 CSV。总分列按各版 Fmax 折算，Dhrystone 单位为 DMIPS，计分次数见下表。', '',
             '|版本|CPU LUT / FF / ALU|整机 LUT / FF / ALU|CLS|Fmax MHz|总分 CoreMark / DMIPS @ Fmax|',
             '|---|---:|---:|---:|---:|---:|']
    def version_label(v):
        url = f'official_{v.lower().replace(".", "")}.md'
        return f'[{v}]({url})' if not experiments and (path.parent / url).exists() else v

    for v, r in reversed(rows.items()):
        label = version_label(v)
        lines.append(('|' + label + '|{cpu_lut} / {cpu_ff} / {cpu_alu}|{soc_lut} / {soc_ff} / {soc_alu}|{soc_cls}|{fmax_mhz}|{estimated_coremark_at_fmax} / {estimated_dmips_at_fmax}|').format(**r))
    lines += ['', '## RTL 仿真周期与分数', '',
              'CoreMark 为 2 KiB 单次迭代，分数按 1,000,000 ÷ 周期换算，供版本比较，未满足官方 10 秒运行要求。Dhrystone 2.1 从 V4.8.38 起只跑 100 次，早期保留 50,000 次分数。DMIPS/MHz = 计分次数 × 1,000,000 ÷ 对应周期 ÷ 1,757。短测与长测分数不可直接比较。27 MHz 总分按 27,000,000 ÷ 周期估算，全局 Fmax 低于 27 MHz 的版本留空。末两列用未舍入的每 MHz 分数乘 Fmax，属于理论估算，未在该频率上板实测。', '',
              '|版本|CoreMark 周期|CoreMark/MHz|估算 CoreMark @ 27 MHz|Dhrystone 100 次周期|Dhrystone 50000 次周期|计分次数|DMIPS/MHz|估算 CoreMark @ Fmax|估算 DMIPS @ Fmax|',
              '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|']
    for r in reversed(rows.values()):
        lines.append('|{label}|{coremark_cycles}|{coremark_per_mhz}|{estimated_coremark_at_27mhz}|{dhrystone_100_cycles}|{dhrystone_50000_cycles}|{dhrystone_score_iterations}|{dmips_per_mhz}|{estimated_coremark_at_fmax}|{estimated_dmips_at_fmax}|'.format(label=version_label(r['version']), **r))
    if not experiments:
        lines += ['', 'CoreMark 跨版本比较须核对 CSV 的 coremark_comparison。V4.8.29–31 的受控复测见 [CoreMark 一致性报告](coremark_control.md)。未核对镜像的历史结果不可直接混用。Dhrystone 复测见 [一致性报告](dhrystone_control.md)。']
        lines += ['', 'V4.6.2 来自交付版基线复测，长测取单独的仿真日志。其余各行均核对该版 RTL、tests.json 和对应的仿真日志。CSV 保留 RTL SHA-256。', '',
                  '新版本完成构建和回归后，在仓库根目录运行 `python -B script/record_area.py V4.8.16=build/v4816_soc`，将参数改成相应版本及目录。相同版本会更新原行。']
    path.with_suffix('.md').write_text('\n'.join(lines) + '\n', encoding='utf-8', newline='\n')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('runs', nargs='+', metavar='VERSION=BUILD_DIR')
    parser.add_argument('--experiments', type=Path, metavar='CSV')
    args = parser.parse_args()
    entries = [item.split('=', 1) for item in args.runs]
    write_ledger(args.experiments or root / 'docs/area_performance.csv',
                 [(key, Path(folder)) for key, folder in entries], bool(args.experiments))
