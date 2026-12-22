"""Expose the DBus formatted result in the experiment's private SBT source copy."""
from pathlib import Path
import sys

path = Path(sys.argv[1]) / 'src/main/scala/vexriscv/plugin/DBusSimplePlugin.scala'
text = path.read_text(encoding='utf-8')
anchor = '      when(arbitration.isValid && input(MEMORY_ENABLE)) {'
addition = ('      // Experiment-only tap before the writeback result selection.\n'
            '      if (sys.env.get("VEX_EXPERIMENT_LOAD_PATH").contains("formatted")) {\n'
            '        insert(vexriscv.plugin.HarvardRawRegFile.LOAD_FORMATTED) := rspFormated\n'
            '      }\n\n')
if addition not in text:
    if text.count(anchor) != 1:
        raise SystemExit('Unexpected DBusSimplePlugin layout')
    path.write_text(text.replace(anchor, addition + anchor), encoding='utf-8')
