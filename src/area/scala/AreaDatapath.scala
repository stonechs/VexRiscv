package vexriscv.demo

import spinal.core._
import vexriscv._
import vexriscv.plugin._

import vexriscv.plugin.IntAluPlugin._

// These cells are physical Gowin primitives. The shared registered
// multiplier is defined in ExMulShift.scala.
private class GowinLut(table: Int) extends BlackBox {
  setDefinitionName("LUT4")
  addGeneric("INIT", B(table, 16 bits))
  val I0, I1, I2, I3 = in Bool()
  val F = out Bool()
}
private class AddSubBit extends BlackBox {
  setDefinitionName("ALU")
  addGeneric("ALU_MODE", 2)
  val I0, I1, I3, CIN = in Bool()
  val SUM, COUT = out Bool()
}
private class WideMux extends BlackBox {
  setDefinitionName("MUX2_LUT5")
  val I0, I1, S0 = in Bool()
  val O = out Bool()
}
private object Cells {
  def wide(a: Bool, b: Bool, sel: Bool): Bool = {
    val cell = new WideMux
    cell.I0 := a
    cell.I1 := b
    cell.S0 := sel
    cell.O
  }
  def lut(table: Int, a: Bool, b: Bool, c: Bool, d: Bool): Bool = {
    val cell = new GowinLut(table)
    cell.I0 := a
    cell.I1 := b
    cell.I2 := c
    cell.I3 := d
    cell.F
  }
  // pick selects one of a,b. In fill mode it is the replicated value.
  def select(a: Bool, b: Bool, pick: Bool, fill: Bool): Bool =
    lut(0xf0ca, a, b, pick, fill)

  def sameTag(a: Bits, b: Bits): Bool = {
    def pair(i: Int) = lut(0x8421, a(i), a(i+1), b(i), b(i+1))
    pair(1) && pair(3) && (a(0) === b(0))
  }
}

// Retain the stock transaction and stall protocol, and specialize both
// data paths for the little-endian board. No second writeback mux after MEM.
class AreaDBus extends DBusSimplePlugin() {
  object FILL extends Stageable(Bool)
  object SIGN extends Stageable(Bool)
  override def build(cpu: VexRiscv): Unit = {
    super.build(cpu)
    import cpu._
    import cpu.config._
    val rs2 = execute.input(RS2)
    val size = dBus.cmd.size
    val half = Mux(size === 0, rs2(7 downto 0), rs2(15 downto 8)) ## rs2(7 downto 0)
    dBus.cmd.data.removeAssignments() := Mux(size(1), rs2(31 downto 16), half) ## half

    memory plug new Area {
      import memory._
      val mem = input(INSTRUCTION)
      val ordinary = input(REGFILE_WRITE_DATA)
      val load = input(MEMORY_ENABLE)
      val raw = input(MEMORY_READ_DATA)
      val lane = input(MEMORY_ADDRESS_LOW)
      // Select the byte within each halfword in parallel.
      val loadLo = Mux(lane(0), raw(15 downto 8), raw(7 downto 0))
      val loadHi = Mux(lane(0), raw(31 downto 24), raw(23 downto 16))
      // Use the local mux on the two halfword LUTs for the last byte
      // selection. The unmodified word and halfword paths still bypass it.
      val byte = Bits(8 bits)
      for (i <- 0 until 8)
        byte(i) := Cells.wide(loadLo(i), loadHi(i), lane(1))
      val upper = Mux(lane === 2, raw(31 downto 24), raw(15 downto 8))
      val lb = mem(13 downto 12) === B"00"
      // Determine the sign lane before RAM data arrives. A halfword
      // always takes the high byte of its pair, even on lane zero.
      val odd = lane(0) || !lb
      val loSign = Cells.lut(0xca00, raw(7), raw(15), odd, !mem(14) && !lane(1))
      val hiSign = Cells.lut(0xca00, raw(23), raw(31), odd, !mem(14) && lane(1))
      val sign = loSign || hiSign
      val writeData = Bits(32 bits)
      // Keep address bits independent of the sign path. The word
      // selector fills bits 31:8 for LB and bits 31:16 for LH.
      insert(FILL) := load && !mem(13)
      insert(SIGN) := sign
      val takeUpper = load && !lb
      val takeWord = load && mem(13)
      for (i <- 0 until 8)
        writeData(i) := Cells.wide(ordinary(i), byte(i), load)
      for (i <- 8 until 16)
        writeData(i) := Cells.wide(ordinary(i), upper(i - 8), takeUpper)
      for (i <- 16 until 32)
        writeData(i) := Cells.wide(ordinary(i), raw(i), takeWord)
      output(REGFILE_WRITE_DATA).removeAssignments() := writeData
    }
  }
}

class AreaHazard(bus: DBusSimplePlugin, upperStart: Int) extends HazardSimplePlugin(bypassMemory = true) {
  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    pipeline plug new Area {
      val mem = memory.input(INSTRUCTION)
      val rd = mem(11 downto 7)
      val wr = memory.input(REGFILE_WRITE_VALID) // already excludes x0
      val valid = memory.arbitration.isValid && wr
      val load = memory.input(bus.MEMORY_ENABLE)
      val ready = memory.input(BYPASSABLE_MEMORY_STAGE) &&
        (!load || memory.arbitration.isFiring)
      val forward = memory.output(REGFILE_WRITE_DATA)

      // The falling-edge write has already updated the RF for n-2.
      // Re-read a stalled EX instruction so a retiring producer is visible
      // even after the MEM stage advances to another instruction.
      val ex = execute.input(INSTRUCTION)
      def port(n: Int, lo: Int, key: Stageable[Bits], used: Bool): Bool = {
        val hit = valid && Cells.sameTag(rd, ex(lo, 5 bits))
        // MEM has priority over the synchronous RF. An outstanding load
        // stalls its consumer until the response can be forwarded.
        val rf = execute.insert(key)
        val value = Bits(32 bits)
        val forwardHit = (hit && ready).setName("memHit" + n)
        // Above the PC, JALR and RAS matching never consume the RS1 bits.
        // Only register operands need them. Gate these bits in the same
        // LUT as the bypass mux, leaving all 32 bits intact for MUL/shift.
        val pass = execute.input(SRC1_CTRL) === Src1CtrlEnum.RS
        for (i <- 0 until 32) {
          if (n == 0 && i >= upperStart)
            value(i) := Cells.lut(0xca00, rf(i), forward(i), forwardHit, pass)
          else
            value(i) := Cells.lut(0xcaca, rf(i), forward(i), forwardHit, False)
        }
        execute.input(key).removeAssignments() := value
        hit && !ready && used
      }
      val block1 = port(0, 15, RS1, execute.input(RS1_USE))
      val block2 = port(1, 20, RS2, execute.input(RS2_USE))
      val rawStall = (execute.arbitration.isValid && (block1 || block2)).setName("rawStall")
      execute.arbitration.haltByOther setWhen(rawStall)
    }
  }
}

class AreaSrc(pcWidth: Int) extends SrcPlugin(executeInsertion = true) {
  // U-immediates start at bit 12. At and above this boundary the PC is
  // always zero, so U-type instructions can use the PC slot on input B.
  val upperStart = scala.math.max(12, pcWidth)

  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    execute plug new Area {
      import execute._
      val inst = input(INSTRUCTION)
      val imm = Riscv.IMM(inst)
      val s1 = input(SRC1_CTRL)
      val a = insert(SRC1)
      // Scope the temporary to the low slice so SpinalHDL can inline it.
      locally {
        val lower = Mux(s1 === Src1CtrlEnum.RS, input(RS1), B(0,32 bits)) |
             Mux(s1 === Src1CtrlEnum.PC_INCREMENT, B(4,32 bits), B(0,32 bits)) |
             Mux(s1 === Src1CtrlEnum.IMU, imm.u, B(0,32 bits)) |
             Mux(s1 === Src1CtrlEnum.URS1, inst(19 downto 15).resize(32), B(0,32 bits))
        // Split only the inputs, never the carry chain. In particular the
        // low PC and U-immediate can still carry into the relocated bits.
        // Only RS1 can contribute to bits 5 through 11. Gate those
        // bits after forwarding, retaining RS1 itself for JALR.
        for (i <- 0 until upperStart) {
          if (i >= 5 && i < 12)
            a(i) := Cells.wide(False, input(RS1)(i), s1 === Src1CtrlEnum.RS)
          else a(i) := lower(i)
        }
      }
      if (upperStart < 32) a(31 downto upperStart) := input(RS1)(31 downto upperStart)

      // Upper immediate bits/sign extension and LUI zeroing share LUTs.
      val b = insert(SRC2)
      val zero = input(SRC2_FORCE_ZERO)
      // OP and BRANCH consume rs2. I and S immediates share bits 10:5.
      // Jumps and AUIPC use PC, while LUI clears the low PC slice.
      val rs = !inst(2) && inst(5) && (inst(6) ^ inst(4))
      val pc = inst(2) && !zero
      val im = !inst(2) && !rs && !zero
      // Low immediate bits come from bits 11:7 for stores and 24:20
      // for I-type instructions. A dedicated mux handles the PC.
      val lowImm = Mux(inst(5), inst(11 downto 7), inst(24 downto 20))
      // PC is word aligned. Use the dedicated PC mux only for bits 4:2.
      val altLow = lowImm(4 downto 2) ## Mux(inst(2), B(0, 2 bits), lowImm(1 downto 0))
      for (i <- 0 until 5) {
        val alt = Cells.lut(0x00ca, altLow(i), input(RS2)(i), rs, zero)
        b(i) := (if (i < 2) alt else Cells.wide(alt, input(PC)(i), pc))
      }
      // I and S share bits 10:5. Gate the register and immediate in
      // one LUT, then take the registered PC on the dedicated mux.
      for (i <- 5 to 10) {
        val alt = Cells.lut(0xf888, rs, input(RS2)(i), im, inst(i+20))
        b(i) := Cells.wide(alt, input(PC)(i), pc)
      }
      val fill = !(rs || pc)
      val pick = rs || (im && inst(31))
      // For LUI/AUIPC the high pair is (0, imm.u) instead of (imm.u, 0).
      // PC+4 and zimm still get zero in the upper bits of both operands
      // where required. Register and sign-extended sources are unchanged.
      val upperFill = !(rs || s1 === Src1CtrlEnum.IMU)
      for (i <- 11 until 32) {
        if (i < upperStart) b(i) := Cells.select(input(PC)(i), input(RS2)(i), pick, fill)
        else b(i) := Cells.select(inst(i), input(RS2)(i), pick, upperFill)
      }

      val sub = input(SRC_USE_SUB_LESS)
      val sum = Bits(32 bits)
      val carry = (0 until 32).foldLeft(sub) { (cin, i) =>
        val cell = new AddSubBit
        cell.I0 := a(i)
        cell.I1 := b(i)
        cell.I3 := !sub
        cell.CIN := cin
        sum(i) := cell.SUM
        cell.COUT
      }
      insert(SRC_ADD) := sum
      insert(SRC_ADD_SUB) := sum
      insert(SRC_LESS) := !carry ^ (!input(SRC_LESS_UNSIGNED) && (a.msb ^ b.msb))
    }
    decode.insert(SRC2_FORCE_ZERO) := decode.input(SRC_ADD_ZERO) && !decode.input(SRC_USE_SUB_LESS)
  }
}

class AreaAlu(shift: AreaShift, mul: AreaMul, csr: AreaCsr) extends IntAluPlugin {
  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    execute plug new Area {
      import execute._
      val a = input(SRC1)
      val b = input(SRC2)
      // MUL and shifts use the pass-through function to feed RS1 into the DSP.
      val dsp = input(mul.IS_MUL) || input(shift.SHIFT_CTRL) =/= shift.ShiftCtrlEnum.DISABLE
      // Reserve CSR accesses for the plugin read path. Bit 4 excludes
      // loads and stores, whose funct3 can otherwise look like SLT or OR.
      val csrRead = input(csr.IS_CSR)
      val ordinary = !dsp && !csrRead && input(INSTRUCTION)(4)
      val bitOp = input(ALU_CTRL) === AluCtrlEnum.BITWISE && ordinary
      val slt = input(ALU_CTRL) === AluCtrlEnum.SLT_SLTU && ordinary
      val func = input(ALU_BITWISE_CTRL)
      val useAnd = bitOp && func === AluBitwiseCtrlEnum.AND
      val useOr = bitOp && func === AluBitwiseCtrlEnum.OR
      // For BEQ/BNE, codeHi is zero and setting codeLo selects XOR.
      // Other branches use SRC_LESS and never write a register.
      val codeLo = csrRead || (bitOp && !useOr) || input(BRANCH_CTRL) === BranchCtrlEnum.B
      val codeHi = csrRead || useAnd || useOr
      val logic = Bits(32 bits)
      // INIT nibbles from 00 to 11: pass rs1, XOR, OR, AND.
      for (i <- 0 until 32)
        logic(i) := Cells.lut(0x8e6a, a(i), b(i), codeLo, codeHi)
      // On CSR reads SRC2 is zero. AND clears the word while
      // preserving SRC1 for the register or zimm CSR write operand.
      insert(mul.USE_LOGIC) := dsp || bitOp || csrRead
      insert(mul.IS_SLT) := slt
      // Leave the plugin write port at zero unless CsrPlugin overrides
      // it. This lets the mapper remove the mux on all zero CSR bits.
      insert(REGFILE_WRITE_DATA) := B(0,32 bits)
      insert(mul.LOGIC_DATA) := logic
    }
  }
}

class AreaShift extends LightShifterPlugin {
  override def build(pipeline: VexRiscv): Unit = () // shared DSP below
}

class AreaMul(shift: AreaShift) extends Plugin[VexRiscv] {
  object LOGIC_DATA extends Stageable(Bits(32 bits))
  object USE_LOGIC extends Stageable(Bool)
  object IS_SLT extends Stageable(Bool)
  object IS_MUL extends Stageable(Bool)
  object EX_RESULT extends Stageable(Bits(32 bits))
  object READY extends Stageable(Bool)
  override def setup(pipeline: VexRiscv): Unit = {
    import pipeline.config._
    val decoder = pipeline.service(classOf[DecoderService])
    decoder.addDefault(IS_MUL, False)
    decoder.add(Riscv.MULX, List(REGFILE_WRITE_VALID -> True, BYPASSABLE_EXECUTE_STAGE -> False,
      BYPASSABLE_MEMORY_STAGE -> True, RS1_USE -> True, RS2_USE -> True, IS_MUL -> True))
  }
  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    execute plug new Area {
      import execute._
      val op = input(INSTRUCTION)(13 downto 12)
      val ctrl = input(shift.SHIFT_CTRL)
      val active = ctrl =/= shift.ShiftCtrlEnum.DISABLE
      val left = !input(INSTRUCTION)(14)
      // Share the register/immediate selector with the shifter.
      val inst = input(INSTRUCTION)
      val amount = input(SRC2)(4 downto 0).asUInt
      val index = Mux(left, amount, U(0,5 bits) - amount)
      val row = B(1,8 bits) |<< index(4 downto 2)
      val col = B(1,4 bits) |<< index(1 downto 0)
      val factor = Bits(32 bits)
      val mul = input(IS_MUL)
      val enabledCol = Mux(active, col, B(0, 4 bits))
      val zeroShift = row(0) && col(0)
      factor(0) := Mux(mul, input(RS2)(0), !active || zeroShift)
      for (i <- 1 until 32)
        factor(i) := Cells.lut(0x88f0, row(i/4), enabledCol(i%4), input(RS2)(i), !mul)
      // The DSP output register is the EX/MEM result register.
      val unit = new ExMulShift
      val bus = pipeline.service(classOf[AreaDBus])
      unit.io.fill := memory.input(bus.FILL)
      unit.io.sign := memory.input(bus.SIGN)
      unit.io.logicData := input(LOGIC_DATA)
      unit.io.csrData := output(REGFILE_WRITE_DATA)
      unit.io.sum := input(SRC_ADD_SUB)
      unit.io.useLogic := input(USE_LOGIC)
      unit.io.slt := input(IS_SLT)
      unit.io.less := input(SRC_LESS)
      unit.io.factor := factor
      unit.io.op := op
      // Both +amount and -amount modulo 32 have index zero iff amount=0.
      unit.io.zeroShift := zeroShift
      unit.io.mul := mul
      unit.io.shift := active
      unit.io.left := left
      unit.io.arithmetic := inst(30)
      unit.io.ordinaryReady := input(BYPASSABLE_MEMORY_STAGE)
      unit.io.advance := !memory.arbitration.isStuck
      insert(EX_RESULT) := unit.io.writeData
      insert(READY) := unit.io.readyInMem
    }
  }
}
