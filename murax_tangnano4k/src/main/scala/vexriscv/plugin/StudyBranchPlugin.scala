package vexriscv.plugin

import vexriscv._
import spinal.core._
import spinal.lib._

// Experimental variants for uncompressed instructions without prediction.
class StudyBranchPlugin(mode: String) extends BranchPlugin(earlyBranch = true, catchAddressMisaligned = false) {
  private var decodeJump: Flow[UInt] = null

  override def setup(pipeline: VexRiscv): Unit = {
    super.setup(pipeline)
    if (mode == "jal") decodeJump = pipeline.service(classOf[JumpService]).createJumpInterface(pipeline.decode, priority = -10)
  }

  override def buildWithoutPrediction(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    object PC_TARGET extends Stageable(UInt(32 bits))
    if (mode == "target") decode plug new Area {
      import decode._
      val imm = Riscv.IMM(input(INSTRUCTION))
      insert(PC_TARGET) := input(PC) + ((input(BRANCH_CTRL) === BranchCtrlEnum.JAL) ? imm.j_sext | imm.b_sext).asUInt
    }
    if (mode == "jal") decode plug new Area {
      import decode._
      val imm = Riscv.IMM(input(INSTRUCTION))
      decodeJump.valid := arbitration.isValid && input(BRANCH_CTRL) === BranchCtrlEnum.JAL
      decodeJump.payload := input(PC) + imm.j_sext.asUInt
      arbitration.flushNext setWhen(decodeJump.valid)
    }
    execute plug new Area {
      import execute._
      val less = input(SRC_LESS)
      val eq = input(SRC1) === input(SRC2)
      insert(BRANCH_DO) := input(BRANCH_CTRL).mux(
        BranchCtrlEnum.INC -> False, BranchCtrlEnum.JAL -> (if (mode == "jal") False else True),
        BranchCtrlEnum.JALR -> True,
        BranchCtrlEnum.B -> input(INSTRUCTION)(14 downto 12).mux(
          B"000" -> eq, B"001" -> !eq, B"101" -> !less, B"111" -> !less, default -> less)
      )
      val imm = Riscv.IMM(input(INSTRUCTION))
      val target = if (mode == "target") {
        Mux(input(BRANCH_CTRL) === BranchCtrlEnum.JALR, input(RS1).asUInt + imm.i_sext.asUInt, input(PC_TARGET))
      } else if (mode == "jalr") {
        val pcTarget = input(PC) + ((input(BRANCH_CTRL) === BranchCtrlEnum.JAL) ? imm.j_sext | imm.b_sext).asUInt
        Mux(input(BRANCH_CTRL) === BranchCtrlEnum.JALR, input(RS1).asUInt + imm.i_sext.asUInt, pcTarget)
      } else {
        val a = (input(BRANCH_CTRL) === BranchCtrlEnum.JALR) ? input(RS1).asUInt | input(PC)
        val b = input(BRANCH_CTRL).mux(BranchCtrlEnum.JAL -> imm.j_sext, BranchCtrlEnum.JALR -> imm.i_sext, default -> imm.b_sext).asUInt
        a + b
      }
      insert(BRANCH_CALC) := target(31 downto 1) @@ U"0"
      jumpInterface.valid := arbitration.isValid && input(BRANCH_DO) && !hasHazardOnBranch
      jumpInterface.payload := input(BRANCH_CALC)
      arbitration.flushNext setWhen(jumpInterface.valid)
    }
  }
}
