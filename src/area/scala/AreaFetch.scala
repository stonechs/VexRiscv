package vexriscv.demo

import spinal.core._
import vexriscv._
import vexriscv.plugin._

import spinal.lib._


class AreaBranch(debugAlignment: Boolean, width: Int) extends BranchPlugin(
    earlyBranch = true, catchAddressMisaligned = false) {
  override def buildDecodePrediction(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    execute plug new Area {
      import execute._
      val inst = input(INSTRUCTION)
      val ctrl = input(BRANCH_CTRL)
      val f = inst(14 downto 12)
      // BEQ/BNE use the same two RF operands as XOR. The ALU
      // selects XOR for these instructions and SLT is inactive. Compare
      // before DSP writeback, independently of the add/sub carry chain.
      // The zero test is only consumed for funct3 000/001. Signed and
      // unsigned comparisons still select SRC_LESS below. If a future
      // decoder changes the branch operands or the logic function encoding,
      // also check branch_alu_tb, which leaves those controls unforced.
      // No branch writes the computed logic word to the register file.
      val equal = !input(pipeline.service(classOf[AreaMul]).branchLogic).orR
      val compare = Mux(!f(2) && !f(1), equal, input(SRC_LESS)) ^
        (f(0) && (f(2) || !f(1)))
      val taken = ctrl === BranchCtrlEnum.JAL || ctrl === BranchCtrlEnum.JALR ||
        (ctrl === BranchCtrlEnum.B && compare)
      val misaligned = if (debugAlignment) taken && ctrl.mux(
        BranchCtrlEnum.JALR -> (inst(21) ^ input(RS2)(1)),
        BranchCtrlEnum.JAL -> inst(21), default -> inst(8)) else False
      insert(BRANCH_COND_RESULT) := taken
      insert(BRANCH_DO) := taken || misaligned
      jumpInterface.valid := arbitration.isValid && input(BRANCH_DO) && !hasHazardOnBranch
      jumpInterface.payload := input(BRANCH_CALC)
      arbitration.flushNext setWhen(jumpInterface.valid)
      decodePrediction.rsp.wasWrong := jumpInterface.valid
    }
  }
}

// Dedicated synchronous IRAM: the RAM itself holds the response whenever
// Decode cannot accept it. This interface is not a variable-latency bus.
class AreaFetch(width: Int, branch: AreaBranch)
    extends IBusSimplePlugin(resetVector = 0, cmdForkOnSecondStage = false,
      cmdForkPersistence = false, prediction = STATIC, injectorStage = false,
      pendingMax = 2, relaxPredictorAddress = false) {
  require(width >= 6 && width <= 32)
  // Legacy debugger TCK is tied low on this board. Leave injection
  // permanently unavailable, without elaborating its five-state controller.
  // The physical USER1 loader and USER2 status port are independent.
  override def getInjectionPort(): Stream[Bits] = {
    val port = Stream(Bits(32 bits))
    port.ready := False
    port
  }

  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    pipeline plug new FetchArea(pipeline) {
      val issue = iBusRsp.stages.head
      val response = iBusRsp.stages.last.output
      issue.halt setWhen(issue.input.valid && (!issue.output.ready || !iBus.cmd.ready))
      iBus.cmd.valid := issue.input.valid && issue.output.ready
      iBus.cmd.pc := issue.input.payload
      response.ready := iBusRsp.output.ready
      iBusRsp.output.valid := response.valid
      iBusRsp.output.pc := response.payload
      iBusRsp.output.rsp.inst := iBus.rsp.inst
      iBusRsp.output.rsp.error := False
      iBusRsp.output.isRvc := False

      // The word-aligned PC has one carry chain for hold, sequential
      // fetch and redirects. JALR alone can carry from the low two bits.
      decodePrediction.cmd.hadBranch.removeAssignments() := False
      predictionJumpInterface.valid.removeAssignments() := False
      val ex = execute.input(INSTRUCTION)
      val ei = Riscv.IMM(ex)
      val ctrl = execute.input(BRANCH_CTRL)
      val indirect = ctrl === BranchCtrlEnum.JALR
      // AreaRegFile routes the JALR base (architectural rs1) to port 2.
      // Other redirects use the EX PC.
      val targetBase = {
        val t = UInt(32 bits)
        for (i <- 0 until 32) {
          if (i >= 3 && i < width)
            t(i) := Cells.lut(0xcaca, execute.input(PC)(i), execute.input(RS2)(i), indirect, False)
          else t(i) := Mux(indirect, execute.input(RS2)(i), execute.input(PC)(i))
        }
        t
      }
      // B, J and I share immediate bits 10:5, and J/I also share bits 4:1.
      // Do not clear bit 0 of the JALR immediate before addition.
      val offset = {
        val j = ctrl === BranchCtrlEnum.JAL
        val low = execute.input(pipeline.service(classOf[AreaSrc]).LOW_IMM)
        val x = Mux(indirect, ei.i_sext, Mux(j, ei.j_sext, ei.b_sext))
        x(31 downto 11) ## ex(30 downto 25) ##
          low(4 downto 1) ##
          (indirect && ex(20))
      }
      val redirect = branch.jumpInterface.valid
      val predictedBase = decode.input(PC)(width-1 downto 0)
      val rs = execute.input(RS2)
      val jalrCarry = (rs(1) && ex(21)) || ((rs(1) || ex(21)) && rs(0) && ex(20))
      val sum = UInt(width bits)
      sum(1 downto 0) := 0
      (2 until width).foldLeft(redirect && indirect && jalrCarry) { (carry, i) =>
        val cell = new AddSubBit(0)
        cell.I0 := (if (i == 2) Mux(redirect, targetBase(i), predictedBase(i))
                    else Cells.wide(predictedBase(i), targetBase(i), redirect))
        cell.I1 := Mux(redirect, offset(i), if (i == 2) fetchPc.inc else False)
        cell.I3 := False
        cell.CIN := carry
        sum(i) := cell.SUM
        cell.COUT
      }
      execute.insert(branch.BRANCH_CALC) := sum.resize(32)
      predictionJumpInterface.payload.removeAssignments() := sum.resize(32)
      fetchPc.pc.removeAssignments() := sum.resize(32)
    }
  }
}
