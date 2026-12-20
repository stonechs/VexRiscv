from pathlib import Path
import sys
stage=Path(sys.argv[1]).resolve()
mode=sys.argv[2]
if stage.name != "fast_address_sbt" or stage.parent.name != "build":
    raise SystemExit("Expected private SBT stage")
if mode not in ("none","load","jalr","pc","ras"):
    raise SystemExit("Invalid timing experiment")
p=stage/"src/main/scala/vexriscv/plugin/Fetcher.scala"
s=p.read_text(encoding="utf-8")
if mode=="pc":
    old='      val pc = pcReg + (inc ## B"00").asUInt'
    assert s.count(old)==1
    s=s.replace(old,'''      // Parallel 8-bit groups for the sequential PC increment.
      val sequentialPc = UInt(32 bits)
      sequentialPc(1 downto 0) := pcReg(1 downto 0)
      for (lo <- 2 until 32 by 8) {
        val hi = (lo + 7) min 31
        val carry = if (lo == 2) inc else inc && pcReg(lo - 1 downto 2).andR
        sequentialPc(hi downto lo) := pcReg(hi downto lo) + carry.asUInt.resize(hi - lo + 1)
      }
      val pc = UInt(32 bits)
      pc := sequentialPc''',1)
    old = 'pc := Mux(!jump.pcLoad.valid, pcReg + (inc ## B"00").asUInt, U(0, 32 bits))'
    assert s.count(old)==1
    s=s.replace(old, 'pc := Mux(!jump.pcLoad.valid, sequentialPc, U(0, 32 bits))', 1)
if mode=="ras":
    old="        decode.insert(HarvardRasPrediction.VALID) := rasHit\n        decode.insert(HarvardRasPrediction.TARGET) := rasTarget"
    new="""        decode.insert(HarvardRasPrediction.VALID) := rasHit
        // A simultaneous older EX update makes the sampled top uncertain.
        decode.insert(HarvardRasPrediction.STABLE) :=
          !(execute.arbitration.isFiring && (ras.push || ras.pop))
        execute.insert(HarvardRasPrediction.LIVE) := rasTarget"""
    assert s.count(old)==1
    s=s.replace(old,new,1)
p.write_text(s,encoding="utf-8")
