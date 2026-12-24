"""Run the shared area regression against the exact V4.8.22 reference."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from release_v4820.test import root, run, sha, verify


def reference_rtl(build):
    expected = '31b6b5031c4012c2c8fea2085d32a6a7db603d4229def1d99cab2850b17e146c'
    previous = root / 'build/v4822_soc/MuraxJtag.v'
    if previous.is_file() and sha(previous) == expected:
        return previous
    # Keep any existing custom V4.8.22 build intact.
    reference = build / 'reference' / 'MuraxJtag.v'
    if not reference.is_file() or sha(reference) != expected:
        run(['pwsh', '-NoProfile', '-File', root / 'script/release_v4822/generate.ps1',
             '-OutputDirectory', reference.parent], root, build / 'reference.log')
    if sha(reference) != expected:
        raise RuntimeError('Generated V4.8.22 reference differs from the release RTL')
    return reference


if __name__ == '__main__':
    build = root / 'build/v4823_soc'
    verify(build, version='V4.8.23', native_baseline=reference_rtl(build))
