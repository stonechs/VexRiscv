from pathlib import Path
import sys

stage = Path(sys.argv[1]).resolve()
depth = int(sys.argv[2])
if depth not in (0, 1, 2):
    raise SystemExit("Expected RAS depth 0, 1 or 2")
if stage.name != "fast_address_sbt" or stage.parent.name != "build":
    raise SystemExit("Expected private build/fast_address_sbt")
if depth == 0:
    raise SystemExit(0)
p = stage / "src/main/scala/vexriscv/plugin/Fetcher.scala"
s = p.read_text(encoding="utf-8")
anchor = "        val conditionalBranchPrediction = prediction match {"
code = """        val rasDepth = sys.env.getOrElse("VEX_RAS_DEPTH", "0").toInt
        require(rasDepth == 1 || rasDepth == 2)
        // Update on EX firing. No wrong-path instructions modify the stack.
        val ras = new Area {
          val entries = Vec((0 until rasDepth).map(_ => Reg(UInt(32 bits)) init(0)))
          val count = Reg(UInt(log2Up(rasDepth + 1) bits)) init(0)
          val ex = execute.input(INSTRUCTION)
          val exOp = ex(6 downto 0)
          val rd = ex(11 downto 7).asUInt
          val rs = ex(19 downto 15).asUInt
          def link(r: UInt): Bool = r === 1 || r === 5
          val push = ((exOp === B(0x6f, 7 bits)) || (exOp === B(0x67, 7 bits))) && link(rd)
          val pop = exOp === B(0x67, 7 bits) && link(rs) && (!link(rd) || rd =/= rs)
          when(execute.arbitration.isFiring) {
            when(pop && !push) {
              when(count =/= 0) {
                count := count - 1
                for (i <- 0 until rasDepth - 1) entries(i) := entries(i + 1)
              }
            } elsewhen(push) {
              when(!pop || count === 0) {
                for (i <- (1 until rasDepth).reverse) entries(i) := entries(i - 1)
                when(count < rasDepth) { count := count + 1 }
              }
              entries(0) := execute.input(PC) + 4
            }
          }
        }
        val decIns = decode.input(INSTRUCTION)
        val decRs = decIns(19 downto 15).asUInt
        val rasHit = decIns(6 downto 0) === B(0x67, 7 bits) &&
          decIns(11 downto 7) === 0 && (decRs === 1 || decRs === 5) &&
          decIns(31 downto 20) === 0 && ras.count =/= 0
        val rasTarget = ras.entries(0)
        decode.insert(HarvardRasPrediction.VALID) := rasHit
        decode.insert(HarvardRasPrediction.TARGET) := rasTarget

"""
if s.count(anchor) != 1:
    raise SystemExit("Unexpected Fetcher predictor")
s = s.replace(anchor, code + anchor, 1)
old = "decodePrediction.cmd.hadBranch := decode.input(BRANCH_CTRL) === BranchCtrlEnum.JAL || (decode.input(BRANCH_CTRL) === BranchCtrlEnum.B && conditionalBranchPrediction)"
assert s.count(old) == 1
s = s.replace(old, old + " || rasHit", 1)
old = "predictionJumpInterface.payload := decode.input(PC) + ((decode.input(BRANCH_CTRL) === BranchCtrlEnum.JAL) ? imm.j_sext | imm.b_sext).asUInt"
assert s.count(old) == 1
s = s.replace(old, "predictionJumpInterface.payload := Mux(rasHit, rasTarget, decode.input(PC) + ((decode.input(BRANCH_CTRL) === BranchCtrlEnum.JAL) ? imm.j_sext | imm.b_sext).asUInt)", 1)
p.write_text(s, encoding="utf-8")
