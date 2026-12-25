"""Run the shared area regression against the exact V4.8.20 reference."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from release_v4820.test import root, run, sha, verify


def reference_rtl(build):
    expected = '6558767a6203bad1a088a511478942373be399d1c4a9fe5b3f688a159946981a'
    previous = root / 'build/v4820_soc/MuraxJtag.v'
    if previous.is_file() and sha(previous) == expected:
        return previous
    # Keep any existing custom V4.8.20 build intact.
    reference = build / 'reference' / 'MuraxJtag.v'
    if not reference.is_file() or sha(reference) != expected:
        run(['pwsh', '-NoProfile', '-File', root / 'script/release_v4820/generate.ps1',
             '-OutputDirectory', reference.parent], root, build / 'reference.log')
    if sha(reference) != expected:
        raise RuntimeError('Generated V4.8.20 reference differs from the release RTL')
    return reference


if __name__ == '__main__':
    build = root / 'build/v4821_soc'
    verify(build, version='V4.8.21', native_baseline=reference_rtl(build))
