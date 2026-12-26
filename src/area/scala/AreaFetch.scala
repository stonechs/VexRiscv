package vexriscv.demo

import spinal.core._
import vexriscv._
import vexriscv.plugin._

import spinal.lib._

// Static B/J prediction is reconstructed in EX. The RAS separately
// records whether a return was predicted.
object AreaPrediction {
  def taken(ctrl: BranchCtrlEnum.C, inst: Bits): Bool =
    (ctrl === BranchCtrlEnum.JAL && !inst(21)) ||
    (ctrl === BranchCtrlEnum.B && inst(31) && !inst(8))
}

class AreaBranch(debugAlignment: Boolean, width: Int) extends BranchPlugin(
    earlyBranch = true, catchAddressMisaligned = false) {
  // One entry, updated only by instructions that finish EX. A wrong
  // prediction is checked against the actual JALR operand in EX.
  lazy val rasTop = Reg(UInt(width bits)) init(0)
  lazy val rasValid = RegInit(False)
  lazy val returnPrediction = Bool()
  def isReturn(i: Bits): Bool = i(6 downto 0) === 0x67 &&
    i(11 downto 7) === 0 && (i(19 downto 15) === 1 || i(19 downto 15) === 5) &&
    i(31 downto 20) === 0
  def isCall(i: Bits): Bool = (i(6 downto 0) === 0x6f || i(6 downto 0) === 0x67) &&
    (i(11 downto 7) === 1 || i(11 downto 7) === 5)
  override def buildDecodePrediction(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    execute plug new Area {
      import execute._
      val inst = input(INSTRUCTION)
      val ctrl = input(BRANCH_CTRL)
      val exFire = execute.arbitration.isFiring
      val push = exFire && isCall(inst)
      // The saved return flag follows the same enable as the EX instruction.
      val decRet = isReturn(decode.input(INSTRUCTION))
      val exRet = RegNextWhen(decRet, !arbitration.isStuck)
      val pop = exFire && exRet
      // Decode can only consume this prediction when EX can advance.
      // Bypass the data bus ready path for combinational RAS eligibility.
      // State changes above and below remain qualified by EX firing.
      returnPrediction := rasValid && decRet &&
        !(arbitration.isValid && (isCall(inst) || exRet))
      when(push) {
        // JAL and JALR already compute PC+4 in the integer ALU.
        rasTop := input(SRC_ADD_SUB)(width-1 downto 2).asUInt @@ U"00"
        rasValid := True
      } elsewhen(pop) { rasValid := False }

      // Keep the prediction with the EX instruction during an APB or
      // data stall. A return waiting in Decode must not redirect the
      // instruction currently held in EX.
      val rasPred = RegNextWhen(returnPrediction, !arbitration.isStuck) init(False)
      val f = inst(14 downto 12)
      // BEQ/BNE use the same two forwarded registers as XOR. The ALU
      // selects XOR for these instructions and SLT is inactive. Compare
      // before CSR/DSP writeback, independently of the add/sub carry chain.
      // The zero test is only consumed for funct3 000/001. Signed and
      // unsigned comparisons still select SRC_LESS below. If a future
      // decoder changes the branch operands or the logic function encoding,
      // also check branch_alu_tb, which leaves those controls unforced.
      // No branch writes the computed logic word to the register file.
      val equal = !input(pipeline.service(classOf[AreaMul]).LOGIC_DATA).orR
      val compare = Mux(!f(2) && !f(1), equal, input(SRC_LESS)) ^
        (f(0) && (f(2) || !f(1)))
      val taken = ctrl === BranchCtrlEnum.JAL || ctrl === BranchCtrlEnum.JALR ||
        (ctrl === BranchCtrlEnum.B && compare)
      val misaligned = if (debugAlignment) taken && ctrl.mux(
        BranchCtrlEnum.JALR -> (inst(21) ^ input(RS1)(1)),
        BranchCtrlEnum.JAL -> inst(21), default -> inst(8)) else False
      insert(BRANCH_COND_RESULT) := taken
      val rasCorrect = (1 until width by 2).map { i =>
        if (i+1 < width) Cells.lut(0x8421, input(RS1)(i), input(RS1)(i+1), rasTop(i), rasTop(i+1))
        else input(RS1)(i) === rasTop(i)
      }.reduce(_ && _)
      // rasPred already includes decRet and advances on the same enable.
      insert(BRANCH_DO) := Mux(rasPred, !rasCorrect,
        AreaPrediction.taken(ctrl, inst) =/= taken) || misaligned
      jumpInterface.valid := arbitration.isValid && input(BRANCH_DO) && !hasHazardOnBranch
      jumpInterface.payload := input(BRANCH_CALC)
      arbitration.flushNext setWhen(jumpInterface.valid)
      decodePrediction.rsp.wasWrong := jumpInterface.valid
    }
  }
}

// Dedicated synchronous IRAM: the RAM itself holds the response whenever
// Decode cannot accept it. This interface is not a variable-latency bus.
class AreaFetch(width: Int, branch: AreaBranch, csr: CsrPlugin)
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

      // Compute sequential fetch and B/J prediction in parallel with EX
      // corrections and JALR. A stalled Decode must never redirect twice.
      // Keep a separate low sum for each path, including JALR bits 1:0.
      // On the 8 KiB board this leaves bits 12:3 for one shared adder.
      val cut = scala.math.max(3, width - 10)
      val di = Riscv.IMM(decode.input(INSTRUCTION))
      // Test bit 31 directly, without depending on a sign-extension
      // temporary that can remain unknown at time zero in event simulation.
      decodePrediction.cmd.hadBranch.removeAssignments() :=
        AreaPrediction.taken(decode.input(BRANCH_CTRL), decode.input(INSTRUCTION)) ||
          branch.returnPrediction
      // A blocked Decode also blocks the synchronous instruction RAM.
      // Compute its candidate PC without waiting for EX bus acceptance.
      // Only a firing instruction redirects, with EX and traps taking priority.
      val firePrediction = decode.arbitration.isFiring && decodePrediction.cmd.hadBranch
      predictionJumpInterface.valid.removeAssignments() := firePrediction
      val predict = decode.arbitration.isValid && decodePrediction.cmd.hadBranch
      val jal = decode.input(BRANCH_CTRL) === BranchCtrlEnum.JAL
      // A predicted non-JAL is either a backward conditional branch or a
      // return. The latter already has its target in rasTop, so add zero.
      // Share the RAS address input with the CSR redirect. On a trap,
      // mask both predicted offsets and the sequential increment. Ignore
      // EX correction so the common adder returns the aligned trap PC.
      val bypassTrap = csr.jumpInterface.valid
      val rasOrTrap = Mux(bypassTrap, csr.jumpInterface.payload(width-1 downto 2) @@ U"00", branch.rasTop)
      val delta = {
        val on = predict && !branch.returnPrediction && !bypassTrap
        val x = Mux(jal, di.j_sext, di.b_sext)
        Mux(on, x, B(0,32 bits)) | ((!predict && fetchPc.inc && !bypassTrap) ## B"00").resize(32)
      }
      val ex = execute.input(INSTRUCTION)
      val ei = Riscv.IMM(ex)
      val ctrl = execute.input(BRANCH_CTRL)
      val indirect = ctrl === BranchCtrlEnum.JALR
      // Drive each dedicated high mux with two LUT4s. One chooses the EX
      // base here, the other chooses the Decode PC or RAS top below.
      val targetBase = {
        val t = UInt(32 bits)
        for (i <- 0 until 32) {
          if (i >= cut && i < width)
            t(i) := Cells.lut(0xcaca, execute.input(PC)(i), execute.input(RS1)(i), indirect, False)
          else t(i) := Mux(indirect, execute.input(RS1)(i), execute.input(PC)(i))
        }
        t
      }
      // Wrong taken predictions resume at PC+4. Otherwise B, J and I
      // share immediate bits 10:5, and J/I also share bits 4:1.
      // Do not clear bit 0 of the JALR immediate before addition.
      val offset = {
        val keep = !AreaPrediction.taken(ctrl, ex)
        val j = ctrl === BranchCtrlEnum.JAL
        val jOrI = indirect || j
        val x = Mux(indirect, ei.i_sext, Mux(j, ei.j_sext, ei.b_sext))
        Mux(keep, x(31 downto 11), B(0,21 bits)) ##
          Mux(keep, ex(30 downto 25), B(0,6 bits)) ##
          Mux(keep, Mux(jOrI, ex(24 downto 21), ex(11 downto 8)), B"0010") ##
          (indirect && ex(20))
      }
      val redirect = branch.jumpInterface.valid && !bypassTrap
      val useSavedPc = (predict && branch.returnPrediction) || bypassTrap
      val predictedBase = {
        val p = UInt(width bits)
        for (i <- 0 until width) {
          if (i >= cut)
            p(i) := Cells.lut(0xcaca, decode.input(PC)(i), rasOrTrap(i), useSavedPc, False)
          else p(i) := Mux(useSavedPc, rasOrTrap(i), decode.input(PC)(i))
        }
        p
      }
      // Compute both low sums before the branch decision. With a 13-bit PC
      // these are bits 2:0. Keep the carry from both JALR alignment bits.
      val sum = {
        val loN = predictedBase(cut-1 downto 0) +^ delta(cut-1 downto 0).asUInt
        // For the three-bit slice only bit 2 and its carry survive word
        // alignment. LUT input order is {offset[1:0], base[1:0]}. A carry
        // into bit 2 occurs for 1+3, 2+2/3 and 3+1/2/3 (INIT 0xec80).
        // The last two LUTs implement sum (parity) and carry (majority).
        // Wider PCs retain the inferred adder instead of a long LUT chain.
        val loC = if (cut == 3) {
          val a = targetBase
          val b = offset
          val c2 = Cells.lut(0xec80, a(0), a(1), b(0), b(1))
          val v = UInt(4 bits)
          v(1 downto 0) := U"00"
          v(2) := Cells.lut(0x9696, a(2), b(2), c2, False)
          v(3) := Cells.lut(0xe8e8, a(2), b(2), c2, False)
          v
        } else targetBase(cut-1 downto 0) +^ offset(cut-1 downto 0).asUInt
        val lo = UInt((cut+1) bits)
        lo(1 downto 0) := U"00"
        for (i <- 2 to cut)
          lo(i) := Cells.lut(0xcaca, loN(i), loC(i), redirect, False)

        // Select the operands and carry from the same path. Appending the
        // carry and a constant one injects carry into the shared high adder:
        // ((2*base + carry) + (2*diff + 1)) >> 1 = base + diff + carry.
        val base = {
          val v = UInt((width-cut) bits)
          for (i <- cut until width)
            v(i-cut) := Cells.wide(predictedBase(i), targetBase(i), redirect)
          v
        }
        // Immediate bits 5:10 already share one source per stage. Use
        // local muxes only where the two paths have their own decode LUTs.
        val diff = UInt((width-cut) bits)
        for (i <- cut until width) {
          if ((i >= 5 && i <= 10) || i > 12)
            diff(i-cut) := Mux(redirect, offset(i), delta(i))
          else diff(i-cut) := Cells.wide(delta(i), offset(i), redirect)
        }
        val hi = (base @@ lo(cut)) + (diff @@ True)
        hi(width-cut downto 1) @@ lo(cut-1 downto 0)
      }
      execute.insert(branch.BRANCH_CALC) := sum.resize(32)
      predictionJumpInterface.payload.removeAssignments() := sum.resize(32)
      fetchPc.pc.removeAssignments() := sum.resize(32)
    }
  }
}
