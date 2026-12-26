package vexriscv.demo

import spinal.core._

// AreaMul supplies the row/column shift-factor decoder on the EX B input.
private class RegisteredMultiplier extends BlackBox {
  setDefinitionName("MULT36X36")
  addGeneric("AREG", spinal.core.B(0, 1 bits))
  addGeneric("BREG", spinal.core.B(0, 1 bits))
  addGeneric("PIPE_REG", spinal.core.B(0, 1 bits))
  addGeneric("OUT0_REG", spinal.core.B(1, 1 bits))
  addGeneric("OUT1_REG", spinal.core.B(0, 1 bits))
  addGeneric("MULT_RESET_MODE", "SYNC")
  val A, B = in Bits(36 bits)
  val ASIGN, BSIGN, CLK, CE, RESET = in Bool()
  val DOUT = out Bits(72 bits)
}

// The multiplier output registers hold the result when MEM stalls.
class ExMulShift extends Component {
  val io = new Bundle {
    val logicData, sum, factor = in Bits(32 bits)
    val useLogic, slt, less = in Bool()
    val fill, sign = in Bool()
    val op = in Bits(2 bits)
    val zeroShift = in Bool()
    val mul, shift, left, arithmetic, ordinaryReady, advance = in Bool()
    val writeData = out Bits(32 bits)
    val readyInMem = out Bool()
  }
  noIoPrefix()
  // Pair each carry sum with its logic LUT using the local wide mux.
  val a = Bits(32 bits)
  for (i <- 0 until 32)
    a(i) := Cells.wide(io.sum(i), io.logicData(i), io.useLogic)
  val b = io.factor
  val signedA = (io.shift && io.arithmetic) || (io.mul && io.op.xorR)
  val signedB = io.mul && !io.op(1)
  private val unit = new RegisteredMultiplier
  // SLT/SLTU use factor 1. Place the comparison at A[32] and select
  // the high word, so A[31:0] need no clearing or special bit-zero mux.
  val extend = signedA && a.msb
  unit.A := B(3 bits, default -> extend) ## (extend || (io.slt && io.less)) ## a
  unit.B := B(4 bits, default -> (signedB && b.msb)) ## b
  unit.ASIGN := True
  unit.BSIGN := True
  unit.CLK := ClockDomain.current.readClockWire
  unit.CE := io.advance
  unit.RESET := False
  val product = unit.DOUT
  // Right shift by zero uses factor 1 and must return the low word.
  val low = !io.slt && !((io.mul && io.op.orR) || (io.shift && !io.left && !io.zeroShift))
  val lowReg = RegNextWhen(low, io.advance)
  // The extension depends only on the load response and the low byte.
  // Keep the address bits independent of these MEM-stage controls.
  val pick = Mux(io.fill, io.sign, lowReg)
  for (i <- 0 until 8)
    io.writeData(i) := Cells.lut(0xcaca, product(i+32), product(i), lowReg, False)
  for (i <- 8 until 32)
    io.writeData(i) := Cells.select(product(i+32), product(i), pick, io.fill)
  io.readyInMem := io.ordinaryReady || io.mul || io.shift
}

// With external writeback, ordinary results bypass the multiplier.
// AreaPipeline registers the merged word once at the EX/MEM boundary.
class ExMulShiftExternal extends Component {
  setDefinitionName("ExMulShift")
  val io = new Bundle {
    val rs1, factorOrRs2, ordinary = in Bits(32 bits)
    val sum = in Bits(32 bits)
    val useSum = in Bool()
    val op = in Bits(2 bits)
    val zeroShift = in Bool()
    val isProduct = in Bool()
    val mul, shift, left, arithmetic, ordinaryReady = in Bool()
    val writeData = out Bits(32 bits)
    val readyInMem = out Bool()
  }
  noIoPrefix()
  // The factor is always positive, even when its bit 31 is set.
  // Valid multiply instructions set bit 25. MUL only uses the low word,
  // so its sign extension does not affect the result. For shifts bit 30
  // selects arithmetic right shift.
  val signedA = io.arithmetic || (io.isProduct && io.op.xorR)
  val signedB = io.isProduct && !io.op(1)
  val a = ((signedA && io.rs1.msb) ## io.rs1).asSInt
  val b = ((signedB && io.factorOrRs2.msb) ## io.factorOrRs2).asSInt
  val product = (a * b).asBits
  // Right shift by zero uses factor 1 and must return the low word.
  val low = !(io.op(1) || (io.op(0) && io.isProduct) || (!io.left && !io.zeroShift))
  val dsp = io.mul || io.shift
  // The ALU drives zero for MUL and shift.
  // A single LUT per bit selects low/high and forces zero for non-DSP ops.
  val result = Bits(32 bits)
  for (i <- 0 until 32)
    result(i) := Cells.lut(0xac00, product(i), product(i+32), low, dsp)
  // (sum & useSum) | DSP | logic/SLT, one LUT4 per output bit.
  for (i <- 0 until 32)
    io.writeData(i) := Cells.lut(0xfff8, io.sum(i), io.useSum, result(i), io.ordinary(i))
  io.readyInMem := io.ordinaryReady || dsp
}
