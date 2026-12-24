package vexriscv.demo

import spinal.core._
import vexriscv._
import vexriscv.plugin._

import vexriscv.plugin.IntAluPlugin._

// These two cells are physical Gowin primitives. The rest of the CPU, including
// the shared signed multiplier, is elaborated as ordinary SpinalHDL logic.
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
private object Cells {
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
      val lowHalf = Mux(lb, Mux(sign, B(255,8 bits), B(0,8 bits)), upper) ## byte
      val forward = Bits(32 bits)
      forward(15 downto 0) := Mux(load, lowHalf, ordinary(15 downto 0))
      val fill = load && !mem(13)
      val pick = load && (mem(13) || sign)
      for (i <- 16 until 32)
        forward(i) := Cells.select(ordinary(i), raw(i), pick, fill)
      output(REGFILE_WRITE_DATA).removeAssignments() := forward
    }
  }
}

class AreaHazard(bus: DBusSimplePlugin) extends HazardSimplePlugin(bypassMemory = true) {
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

      // Synchronous RF reads and the write at this edge may refer to the
      // same address. Sample the two matches against the exact RF addresses,
      // including replay on EX stalls. Both ports share a single data word.
      val ex = execute.input(INSTRUCTION)
      val next = Mux(execute.arbitration.isStuck, ex, decode.input(INSTRUCTION))
      val wbData = AreaAccumulator(forward, False, True, False)
      val wbHit = Reg(Bits(2 bits)).setName("wb_hit") init(0)
      def port(n: Int, lo: Int, key: Stageable[Bits], used: Bool): Bool = {
        wbHit(n) := memory.arbitration.isFiring && wr && Cells.sameTag(rd, next(lo, 5 bits))
        val hit = valid && Cells.sameTag(rd, ex(lo, 5 bits))
        // Newer MEM always wins. A pending load cannot fall back to stale WB.
        // The RF plugin inserts the raw synchronous read at EX. Keep the
        // two selects separate so the mapper cannot duplicate the MEM load
        // formatter across both source ports. INIT 0xcaca selects I1 on I2.
        val rf = execute.insert(key)
        val value = Bits(32 bits)
        val forwardHit = (hit && ready).setName("memHit" + n)
        for (i <- 0 until 32) {
          val older = Cells.lut(0xcaca, rf(i), wbData(i), wbHit(n), False)
          value(i) := Cells.lut(0xcaca, older, forward(i), forwardHit, False)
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

class AreaSrc extends SrcPlugin(executeInsertion = true) {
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
      a := Mux(s1 === Src1CtrlEnum.RS, input(RS1), B(0,32 bits)) |
           Mux(s1 === Src1CtrlEnum.PC_INCREMENT, B(4,32 bits), B(0,32 bits)) |
           Mux(s1 === Src1CtrlEnum.IMU, imm.u, B(0,32 bits)) |
           Mux(s1 === Src1CtrlEnum.URS1, inst(19 downto 15).resize(32), B(0,32 bits))
      // Upper immediate bits/sign extension and LUI zeroing share LUTs.
      val b = insert(SRC2)
      val zero = input(SRC2_FORCE_ZERO)
      val rs = s2 === Src2CtrlEnum.RS && !zero
      val pc = s2 === Src2CtrlEnum.PC && !zero
      val im = (s2 === Src2CtrlEnum.IMI || s2 === Src2CtrlEnum.IMS) && !zero
      // OP / OP-IMM share the five low bits with the shift decoder.
      // Select the other two formats (S and PC) only when s2.msb is set.
      val regOrImm = Mux(inst(5), input(RS2)(4 downto 0), inst(24 downto 20))
      val storeOrPc = Mux(inst(2), input(PC)(4 downto 0).asBits, inst(11 downto 7))
      val low = Mux(s2.asBits.msb, storeOrPc, regOrImm)
      b(4 downto 0) := Mux(zero, B"00000", low)
      b(10 downto 5) := Mux(rs, input(RS2)(10 downto 5), B(0,6 bits)) |
        Mux(pc, input(PC)(10 downto 5).asBits, B(0,6 bits)) |
        Mux(im, inst(30 downto 25), B(0,6 bits))
      val fill = !(rs || pc)
      val pick = rs || (im && inst(31))
      for (i <- 11 until 32) b(i) := Cells.select(input(PC)(i), input(RS2)(i), pick, fill)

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
      // Encode zero as the fourth logic function. This also suppresses
      // ordinary results on DSP cycles before the shared final OR.
      val dsp = input(mul.IS_MUL) || input(shift.SHIFT_CTRL) =/= shift.ShiftCtrlEnum.DISABLE
      // Match the CSR plugin's override condition. Suppress all ALU data
      // there so only the actual CSR read bits require additional logic.
      val ordinary = !dsp && !(arbitration.isValid && input(csr.IS_CSR))
      val bitOp = input(ALU_CTRL) === AluCtrlEnum.BITWISE && ordinary
      val slt = input(ALU_CTRL) === AluCtrlEnum.SLT_SLTU && ordinary
      val func = input(ALU_BITWISE_CTRL)
      val useAnd = bitOp && func === AluBitwiseCtrlEnum.AND
      val useOr = bitOp && func === AluBitwiseCtrlEnum.OR
      val codeLo = bitOp && !useOr
      val codeHi = useAnd || useOr
      val logic = Bits(32 bits)
      // INIT nibbles from 00 to 11: zero, XOR, OR, AND.
      for (i <- 0 until 32)
        logic(i) := Cells.lut(0x8e60, a(i), b(i), codeLo, codeHi)
      // EX_RESULT is the only data registered by AreaPipeline. Carry
      // the sum separately until the final LUT, after the CSR override.
      insert(mul.USE_SUM) := ordinary && !bitOp && !slt
      // Leave the plugin write port at zero unless CsrPlugin overrides
      // it. This lets the mapper remove the mux on all zero CSR bits.
      insert(REGFILE_WRITE_DATA) := B(0,32 bits)
      insert(mul.LOGIC_OR_SLT) := logic |
        (slt && input(SRC_LESS)).asBits.resize(32)
    }
  }
}

class AreaShift extends LightShifterPlugin {
  override def build(pipeline: VexRiscv): Unit = () // shared DSP below
}

class AreaMul(shift: AreaShift) extends Plugin[VexRiscv] {
  object USE_SUM extends Stageable(Bool)
  object LOGIC_OR_SLT extends Stageable(Bits(32 bits))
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
      val left = ctrl === shift.ShiftCtrlEnum.SLL
      // Only OP and OP-IMM can shift. Bit 5 selects forwarded rs2 or
      // shamt without waiting for the store/PC operand selection.
      val inst = input(INSTRUCTION)
      val amount = Mux(inst(5), input(RS2)(4 downto 0), inst(24 downto 20)).asUInt
      val index = Mux(left, amount, U(0,5 bits) - amount)
      val row = B(1,8 bits) |<< index(4 downto 2)
      val col = B(1,4 bits) |<< index(1 downto 0)
      val factor = Bits(32 bits)
      for(i <- 0 until 32)
        factor(i) := Cells.lut(0x88f0, row(i/4), col(i%4), input(RS2)(i), active)
      // Keep the DSP and its high/low mux together across synthesis.
      val unit = new ExMulShift
      unit.io.rs1 := input(RS1)
      unit.io.factorOrRs2 := factor
      unit.io.op := op
      // Both +amount and -amount modulo 32 have index zero iff amount=0.
      unit.io.zeroShift := row(0) && col(0)
      unit.io.mul := input(IS_MUL)
      unit.io.shift := active
      unit.io.left := left
      unit.io.arithmetic := ctrl === shift.ShiftCtrlEnum.SRA
      unit.io.ordinary := output(REGFILE_WRITE_DATA) | input(LOGIC_OR_SLT)
      unit.io.sum := input(SRC_ADD_SUB)
      unit.io.useSum := input(USE_SUM)
      unit.io.ordinaryReady := input(BYPASSABLE_MEMORY_STAGE)
      insert(EX_RESULT) := unit.io.writeData
      insert(READY) := unit.io.readyInMem
    }
  }
}
