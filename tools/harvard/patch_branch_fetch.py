"""Apply fetch experiments to the private SBT copy only."""
from pathlib import Path
import sys

stage = Path(sys.argv[1]).resolve()
mode = sys.argv[2]
if mode not in ('opt3', 'flat', 'none'):
    raise SystemExit('Expected opt3, flat or none')
if stage.name != 'fast_address_sbt' or stage.parent.name != 'build':
    raise SystemExit('Expected build/fast_address_sbt')
path = stage / 'src/main/scala/vexriscv/plugin/Fetcher.scala'
original = path.with_suffix('.scala.study-original')
if not original.exists():
    original.write_bytes(path.read_bytes())
source = original.read_text(encoding='utf-8')

def replace(old, new):
    global source
    if source.count(old) != 1:
        raise SystemExit('Unexpected upstream Fetcher.scala: ' + old[:60])
    source = source.replace(old, new, 1)

if mode in ('opt3', 'flat'):
    replace('''      when(jump.pcLoad.valid) {
        correction := True
        pc := jump.pcLoad.payload
        flushed := True
      }''', '''      when(jump.pcLoad.valid) {
        correction := True
        flushed := True
      }
      // One-hot select for the sequential and redirect addresses.
      pc.allowOverride
      pc := Mux(!jump.pcLoad.valid, pcReg + (inc ## B"00").asUInt, U(0, 32 bits)) |
            Mux(jump.pcLoad.valid, jump.pcLoad.payload, U(0, 32 bits))''')
if mode == 'flat':
    replace('''      pc := Mux(!jump.pcLoad.valid, pcReg + (inc ## B"00").asUInt, U(0, 32 bits)) |
            Mux(jump.pcLoad.valid, jump.pcLoad.payload, U(0, 32 bits))''',
            '''      // Flatten jump arbitration and sequential PC selection into one priority mask.
      pc := MuxOH(OHMasking.first((jump.valids :+ True).asBits),
        jump.pcs :+ (pcReg + (inc ## B"00").asUInt))''')
path.write_text(source, encoding='utf-8')
