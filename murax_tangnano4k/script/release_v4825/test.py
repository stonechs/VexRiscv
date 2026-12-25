"""Run the V4.8.25 regression against the exact V4.8.24 CPU reference."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from release_v4820.test import root, run, sha, verify


def reference_rtl(build):
    expected = 'da642ed0ed7127e7977d398926589dd22d7ddb7fed0d099422451ae10c4d0b5a'
    previous = root / 'build/v4824_soc/MuraxJtag.v'
    if previous.is_file() and sha(previous) == expected:
        return previous
    reference = build / 'reference' / 'MuraxJtag.v'
    if not reference.is_file() or sha(reference) != expected:
        run(['pwsh', '-NoProfile', '-File', root / 'script/release_v4824/generate.ps1',
             '-OutputDirectory', reference.parent], root, build / 'reference.log')
    if sha(reference) != expected:
        raise RuntimeError('Generated V4.8.24 reference differs from the release RTL')
    return reference


if __name__ == '__main__':
    build = root / 'build/v4825_soc'
    baseline = reference_rtl(build)
    run([sys.executable, '-B', root / 'tests/timer/compare.py', baseline, build / 'MuraxJtag.v',
         '--output', build / 'sim/timer_compare'], root, build / 'timer_compare.log')
    verify(build, version='V4.8.25', native_baseline=baseline)
