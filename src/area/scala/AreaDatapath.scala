package vexriscv.demo

import spinal.core._
import vexriscv._
import vexriscv.plugin._

import vexriscv.plugin.IntAluPlugin._

// Explicit Gowin cells for combinational datapath logic.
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
      val byte = lane.mux(0 -> raw(7 downto 0), 1 -> raw(15 downto 8),
        2 -> raw(23 downto 16), default -> raw(31 downto 24))
      val upper = Mux(lane === 2, raw(31 downto 24), raw(15 downto 8))
      val lb = mem(13 downto 12) === B"00"
      val sign = !mem(14) && Mux(lb, byte.msb, upper.msb)
      val forward = Bits(32 bits)
      forward(7 downto 0) := Mux(load, byte, ordinary(7 downto 0))
      // Byte loads fill the next eight bits with the sign or zero.
      // Other loads select the upper byte of the addressed halfword.
      val ext = load && lb
      // Compute the extension for bits 15:8 directly from the byte
      // lanes. This path does not wait for the halfword sign selection.
      val selectUpper = {
        val signedByte = load && lb && !mem(14)
        val lo = signedByte && !lane(1)
        val hi = signedByte && lane(1)
        val x = Cells.lut(0xca00, raw(7), raw(15), lane(0), lo)
        val y = Cells.lut(0xca00, raw(23), raw(31), lane(0), hi)
        x || y || (load && !lb)
      }
      for (i <- 8 until 16)
        forward(i) := Cells.select(ordinary(i), upper(i - 8), selectUpper, ext)
      val fill = load && !mem(13)
      val pick = load && (mem(13) || sign)
      for (i <- 16 until 32)
        forward(i) := Cells.select(ordinary(i), raw(i), pick, fill)
      output(REGFILE_WRITE_DATA).removeAssignments() := forward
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
      val s2 = input(SRC2_CTRL)
      val a = insert(SRC1)
      // Scope the temporary to the low slice so SpinalHDL can inline it.
      locally {
        val lower = Mux(s1 === Src1CtrlEnum.RS, input(RS1), B(0,32 bits)) |
             Mux(s1 === Src1CtrlEnum.PC_INCREMENT, B(4,32 bits), B(0,32 bits)) |
             Mux(s1 === Src1CtrlEnum.IMU, imm.u, B(0,32 bits)) |
             Mux(s1 === Src1CtrlEnum.URS1, inst(19 downto 15).resize(32), B(0,32 bits))
        // Split only the inputs, never the carry chain. In particular the
        // low PC and U-immediate can still carry into the relocated bits.
        a(upperStart-1 downto 0) := lower(upperStart-1 downto 0)
      }
      if (upperStart < 32) a(31 downto upperStart) := input(RS1)(31 downto upperStart)

      // Upper immediate bits/sign extension and LUI zeroing share LUTs.
      val b = insert(SRC2)
      val zero = input(SRC2_FORCE_ZERO)
      val rs = s2 === Src2CtrlEnum.RS && !zero
      val pc = s2 === Src2CtrlEnum.PC && !zero
      val im = (s2 === Src2CtrlEnum.IMI || s2 === Src2CtrlEnum.IMS) && !zero
      // Prepare PC / S-type / I-type data before forwarded RS2 arrives.
      // One final LUT chooses RS2 and handles zeroing. The independent
      // shift amount selector remains unchanged.
      val storeOrPc = Mux(inst(2), input(PC)(4 downto 0).asBits, inst(11 downto 7))
      locally {
        val pickRs = !s2.asBits.msb && inst(5)
        val alt = Mux(s2.asBits.msb, storeOrPc, inst(24 downto 20))
        for (i <- 0 until 5)
          b(i) := Cells.lut(0x00ca, alt(i), input(RS2)(i), pickRs, zero)
      }
      // I and S share bits 10:5. Combine them with the mutually exclusive
      // PC source first, then OR in the forwarded register when selected.
      for (i <- 5 to 10) {
        val alt = Cells.lut(0xf888, pc, input(PC)(i), im, inst(i+20))
        b(i) := alt || (rs && input(RS2)(i))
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

class AreaAlu(shift: AreaShift, mul: AreaMul) extends IntAluPlugin {
  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    execute plug new Area {
      import execute._
      val a = input(SRC1)
      val b = input(SRC2)
      // On multiply and shift, SRC1 is rs1. Pass it through the fourth
      // logic function to avoid another word-wide mux at the DSP input.
      val dsp = input(mul.IS_MUL) || input(shift.SHIFT_CTRL) =/= shift.ShiftCtrlEnum.DISABLE
      // Only integer OP/OP-IMM need bitwise or SLT writeback. Loads and
      // stores must send the address sum to the DSP regardless of funct3.
      val ordinary = if (mul.dspOutputReg) !dsp && input(INSTRUCTION)(4) else !dsp
      val bitOp = input(ALU_CTRL) === AluCtrlEnum.BITWISE && ordinary
      val slt = input(ALU_CTRL) === AluCtrlEnum.SLT_SLTU && ordinary
      val func = input(ALU_BITWISE_CTRL)
      val useAnd = bitOp && func === AluBitwiseCtrlEnum.AND
      val useOr = bitOp && func === AluBitwiseCtrlEnum.OR
      // For BEQ/BNE, codeHi is zero and setting codeLo selects XOR.
      // Other branches use SRC_LESS and never write a register.
      val codeLo = (bitOp && !useOr) || input(BRANCH_CTRL) === BranchCtrlEnum.B
      val codeHi = useAnd || useOr
      val logic = Bits(32 bits)
      // Code 00 passes rs1 into the DSP or clears the ordinary OR input.
      val logicTable = if (mul.dspOutputReg) 0x8e6a else 0x8e60
      for (i <- 0 until 32)
        logic(i) := Cells.lut(logicTable, a(i), b(i), codeLo, codeHi)
      if (mul.dspOutputReg) {
        insert(mul.LOGIC_DATA) := logic
        insert(mul.USE_LOGIC) := dsp || bitOp
        insert(mul.IS_SLT) := slt
      } else {
        insert(mul.USE_SUM) := ordinary && !bitOp && !slt
        insert(mul.LOGIC_OR_SLT) := logic | (slt && input(SRC_LESS)).asBits.resize(32)
      }
      insert(REGFILE_WRITE_DATA) := B(0,32 bits)
    }
  }
}

class AreaShift extends LightShifterPlugin {
  override def build(pipeline: VexRiscv): Unit = () // shared DSP below
}

class AreaMul(shift: AreaShift, val dspOutputReg: Boolean) extends Plugin[VexRiscv] {
  object USE_SUM extends Stageable(Bool)
  object LOGIC_OR_SLT extends Stageable(Bits(32 bits))
  def branchLogic = if (dspOutputReg) LOGIC_DATA else LOGIC_OR_SLT
  object USE_LOGIC extends Stageable(Bool)
  object IS_SLT extends Stageable(Bool)
  object LOGIC_DATA extends Stageable(Bits(32 bits))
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
      // Only OP and OP-IMM can shift. Bit 5 selects forwarded rs2 or
      // shamt without waiting for the store/PC operand selection.
      val inst = input(INSTRUCTION)
      val amount = Mux(inst(5), input(RS2)(4 downto 0), inst(24 downto 20)).asUInt
      val index = Mux(left, amount, U(0,5 bits) - amount)
      val row = B(1,8 bits) |<< index(4 downto 2)
      val col = B(1,4 bits) |<< index(1 downto 0)
      val factor = Bits(32 bits)
      // Scala elaboration emits one implementation. Keep stable RTL
      // hierarchy names for the timing reports and clocked testbenches.
      if (dspOutputReg) {
        // Ordinary operations use factor 1. Gate four shared columns
        // instead of masking all 32 bits after the factor/rs2 selector.
        val mul = input(IS_MUL)
        val enabledCol = Mux(active, col, B(0, 4 bits)).setName("execute_AreaMul_enabledCol")
        val zeroShift = (row(0) && col(0)).setName("execute_AreaMul_zeroShift")
        factor(0) := Mux(mul, input(RS2)(0), !active || zeroShift)
        for (i <- 1 until 32)
          factor(i) := Cells.lut(0x88f0, row(i/4), enabledCol(i%4), input(RS2)(i), !mul)
        // Keep the DSP and its high/low mux together across synthesis.
        val unit = new ExMulShift
        unit.setName("execute_AreaMul_unit")
        unit.io.factor := factor
        unit.io.op := op
        // Both +amount and -amount modulo 32 have index zero iff amount=0.
        unit.io.zeroShift := zeroShift
        unit.io.mul := mul
        unit.io.shift := active
        unit.io.left := left
        unit.io.arithmetic := inst(30)
        unit.io.logicData := input(LOGIC_DATA)
        unit.io.useLogic := input(USE_LOGIC)
        unit.io.sum := input(SRC_ADD_SUB)
        unit.io.slt := input(IS_SLT)
        unit.io.less := input(SRC_LESS)
        unit.io.ordinaryReady := input(BYPASSABLE_MEMORY_STAGE)
        unit.io.advance := !memory.arbitration.isStuck
        insert(EX_RESULT) := unit.io.writeData
        insert(READY) := unit.io.readyInMem
      } else {
        for (i <- 0 until 32)
          factor(i) := Cells.lut(0x88f0, row(i/4), col(i%4), input(RS2)(i), active)
        // Keep the DSP and its high/low mux together across synthesis.
        val unit = new ExMulShiftExternal
        unit.setName("execute_AreaMul_unit")
        unit.io.rs1 := input(RS1)
        unit.io.factorOrRs2 := factor
        unit.io.op := op
        unit.io.isProduct := inst(25)
        // Both +amount and -amount modulo 32 have index zero iff amount=0.
        unit.io.zeroShift := row(0) && col(0)
        unit.io.mul := input(IS_MUL)
        unit.io.shift := active
        unit.io.left := left
        unit.io.arithmetic := inst(30)
        unit.io.ordinary := output(REGFILE_WRITE_DATA) | input(LOGIC_OR_SLT)
        unit.io.sum := input(SRC_ADD_SUB)
        unit.io.useSum := input(USE_SUM)
        unit.io.ordinaryReady := input(BYPASSABLE_MEMORY_STAGE)
        insert(EX_RESULT) := unit.io.writeData
        insert(READY) := unit.io.readyInMem
      }
    }
  }
}
