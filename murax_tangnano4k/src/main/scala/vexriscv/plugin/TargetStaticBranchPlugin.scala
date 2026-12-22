// Adapted from upstream BranchPlugin.buildDecodePrediction (baf7dc82).
package vexriscv.plugin
import vexriscv._
import vexriscv.Riscv._
import spinal.core._
import spinal.lib._

// Prediction is carried with the instruction so EX can verify the target.
object HarvardRasPrediction {
  object VALID extends Stageable(Bool)
  object TARGET extends Stageable(UInt(32 bits))
  object STABLE extends Stageable(Bool)
  object LIVE extends Stageable(UInt(32 bits))
}

class TargetStaticBranchPlugin extends BranchPlugin(earlyBranch = true, catchAddressMisaligned = false) {
  private val targetWidth = sys.env.getOrElse("VEX_TARGET_WIDTH", "32").toInt
  require(targetWidth >= 2 && targetWidth <= 32)
  private def targetAdd(a: UInt, b: UInt): UInt = {
    if (targetWidth == 32) a + b
    else (a(targetWidth - 1 downto 0) + b(targetWidth - 1 downto 0)).resize(32)
  }
  override def buildDecodePrediction(pipeline: VexRiscv): Unit = {
    object PREDICTION_HAD_BRANCHED extends Stageable(Bool)

    import pipeline._
    import pipeline.config._


    decode plug new Area {
      import decode._
      insert(PREDICTION_HAD_BRANCHED) := decodePrediction.cmd.hadBranch
    }

    object PC_REL_TARGET extends Stageable(UInt(32 bits))
    object PC_FALLTHROUGH extends Stageable(UInt(32 bits))
    decode plug new Area {
      import decode._
      val imm = IMM(input(INSTRUCTION))
      val relative = ((input(BRANCH_CTRL) === BranchCtrlEnum.JAL) ? imm.j_sext | imm.b_sext).asUInt
      if (sys.env.getOrElse("VEX_RESOURCE_STUDY", "none").split(",").contains("pcadd")) {
        insert(PC_REL_TARGET) := targetAdd(input(PC), Mux(decodePrediction.cmd.hadBranch, U(4, 32 bits), relative))
        insert(PC_FALLTHROUGH) := targetAdd(input(PC), U(4, 32 bits))
      } else {
        insert(PC_REL_TARGET) := targetAdd(input(PC), relative)
        insert(PC_FALLTHROUGH) := targetAdd(input(PC), U(4, 32 bits))
      }
    }

    //Do real branch calculation
    execute plug new Area {
      import execute._

      val groupedCompare = Set("compare", "combo").contains(sys.env.getOrElse("VEX_TIMING_STUDY", "none"))
      val less = if (groupedCompare) {
        val a = input(SRC1).asUInt
        val b = input(SRC2).asUInt
        def eq8(hi: Int, lo: Int): Bool = a(hi downto lo) === b(hi downto lo)
        def lt8(hi: Int, lo: Int): Bool = a(hi downto lo) < b(hi downto lo)
        val hi = lt8(31, 24) || (eq8(31, 24) && lt8(23, 16))
        val lo = lt8(15, 8) || (eq8(15, 8) && lt8(7, 0))
        val unsignedLess = hi || (eq8(31, 16) && lo)
        Mux(a(31) =/= b(31), Mux(input(SRC_LESS_UNSIGNED), b(31), a(31)), unsignedLess)
      } else input(SRC_LESS)
      val eq = input(SRC1) === input(SRC2)

      val compactDecision = Set("decision", "combo").contains(sys.env.getOrElse("VEX_PC_FEEDBACK_STUDY", "none"))
      val funct = input(INSTRUCTION)(14 downto 12)
      // Preserve the default less-than result for reserved branch funct3 values.
      val branchTest = if (compactDecision) {
        val eqClass = !funct(2) && !funct(1)
        val invert = funct(0) && (funct(2) || !funct(1))
        Mux(eqClass, eq, less) ^ invert
      } else input(INSTRUCTION)(14 downto 12).mux(
        B"000" -> eq, B"001" -> !eq, B"101" -> !less, B"111" -> !less, default -> less)
      if (sys.env.getOrElse("VEX_RESOURCE_STUDY", "none").split(",").contains("branch")) {
        val ctrl = input(BRANCH_CTRL)
        val unconditional = ctrl === BranchCtrlEnum.JAL || ctrl === BranchCtrlEnum.JALR
        val conditional = ctrl === BranchCtrlEnum.B
        insert(BRANCH_COND_RESULT) := unconditional || (conditional && branchTest)
      } else insert(BRANCH_COND_RESULT) := input(BRANCH_CTRL).mux(
        BranchCtrlEnum.INC  -> False,
        BranchCtrlEnum.JAL  -> True,
        BranchCtrlEnum.JALR -> True,
        BranchCtrlEnum.B    -> branchTest
      )

      val imm = IMM(input(INSTRUCTION))
      val missAlignedTarget = if(pipeline.config.withRvc) False else (input(BRANCH_COND_RESULT) && input(BRANCH_CTRL).mux(
        BranchCtrlEnum.JALR -> (imm.i_sext(1) ^ input(RS1)(1)),
        BranchCtrlEnum.JAL  ->  imm.j_sext(1),
        default             ->  imm.b_sext(1)
      ))

      //Calculation of the branch target / correction
      val jalrTarget = if (targetWidth != 32) {
        targetAdd(input(RS1).asUInt, imm.i_sext.asUInt)
      } else if (sys.env.getOrElse("VEX_TIMING_OPT", "none") == "jalr") {
        // Four parallel 8-bit additions with group carry generation.
        val a = input(RS1).asUInt
        val b = imm.i_sext.asUInt
        val result = UInt(32 bits)
        val g = Vec(Bool(), 4)
        val prop = Vec(Bool(), 4)
        for (i <- 0 until 4) {
          val lo = i * 8
          val hi = lo + 7
          val part = a(hi downto lo).resize(9) + b(hi downto lo).resize(9)
          g(i) := part(8)
          prop(i) := (a(hi downto lo) ^ b(hi downto lo)).andR
          val carry = if (i == 0) False else
            (0 until i).map { j =>
              val above = (j + 1 until i).map(k => prop(k)).foldLeft(True: Bool)(_ && _)
              g(j) && above
            }.reduce(_ || _)
          result(hi downto lo) := part(7 downto 0) + carry.asUInt.resize(8)
        }
        result
      } else input(RS1).asUInt + imm.i_sext.asUInt
      val relativeTarget = if (sys.env.getOrElse("VEX_RESOURCE_STUDY", "none").split(",").contains("pcadd")) input(PC_REL_TARGET)
        else Mux(input(PREDICTION_HAD_BRANCHED), input(PC_FALLTHROUGH), input(PC_REL_TARGET))
      val branchAdder = Mux(input(BRANCH_CTRL) === BranchCtrlEnum.JALR, jalrTarget, relativeTarget)
      val target = branchAdder(31 downto 1) @@ U"0"
      insert(BRANCH_CALC) := target
      val rasMismatch = if (sys.env.getOrElse("VEX_RAS_DEPTH", "0").toInt > 0) {
        val wrong = if (sys.env.getOrElse("VEX_TIMING_OPT", "none") == "ras") {
          // Only canonical RETs are predicted; their immediate is zero.
          val actual = input(RS1).asUInt(31 downto 1) @@ U"0"
          !input(HarvardRasPrediction.STABLE) || actual =/= output(HarvardRasPrediction.LIVE)
        } else target =/= input(HarvardRasPrediction.TARGET)
        input(BRANCH_CTRL) === BranchCtrlEnum.JALR && input(HarvardRasPrediction.VALID) && wrong
      } else False
      insert(BRANCH_DO) := (input(PREDICTION_HAD_BRANCHED) =/= input(BRANCH_COND_RESULT)) ||
        missAlignedTarget || rasMismatch
    }


    // branch JALR or JAL/Bxx prediction miss corrections
    val branchStage = execute
    branchStage plug new Area {
      import branchStage._
      jumpInterface.valid := arbitration.isValid && input(BRANCH_DO) && !hasHazardOnBranch
      jumpInterface.payload := input(BRANCH_CALC)
      arbitration.flushNext setWhen(jumpInterface.valid)

      if(catchAddressMisalignedForReal) {
        val unalignedJump = input(BRANCH_DO) && input(BRANCH_CALC)(1)
        branchExceptionPort.valid := arbitration.isValid && unalignedJump
        branchExceptionPort.code := 0
        branchExceptionPort.badAddr := input(BRANCH_CALC) //pipeline.stages(pipeline.indexOf(branchStage)-1).input

        if(branchStage == execute) branchExceptionPort.valid clearWhen(service(classOf[HazardService]).hazardOnExecuteRS)
      }
    }

    decodePrediction.rsp.wasWrong := jumpInterface.valid
  }





}
