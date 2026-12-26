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
    val rs1, factorOrRs2, ordinary = in Bits(32 bits)
    val sum = in Bits(32 bits)
    val useSum = in Bool()
    val op = in Bits(2 bits)
    val zeroShift = in Bool()
    val isProduct = in Bool()
    val mul, shift, left, arithmetic, ordinaryReady, advance = in Bool()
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
  val dsp = io.mul || io.shift
  val ordinary = Mux(io.useSum, io.sum, B(0, 32 bits)) | io.ordinary
  val a = Mux(dsp, io.rs1, ordinary)
  val b = Mux(dsp, io.factorOrRs2, B(1, 32 bits))
  private val unit = new RegisteredMultiplier
  unit.A := (signedA && dsp && a.msb) ## (signedA && dsp && a.msb) ##
    (signedA && dsp && a.msb) ## (signedA && dsp && a.msb) ## a
  unit.B := (signedB && dsp && b.msb) ## (signedB && dsp && b.msb) ##
    (signedB && dsp && b.msb) ## (signedB && dsp && b.msb) ## b
  unit.ASIGN := True
  unit.BSIGN := True
  unit.CLK := ClockDomain.current.readClockWire
  unit.CE := io.advance
  unit.RESET := False
  val product = unit.DOUT
  // Right shift by zero uses factor 1 and must return the low word.
  val low = !dsp || !(io.op(1) || (io.op(0) && io.isProduct) || (!io.left && !io.zeroShift))
  val lowReg = RegNextWhen(low, io.advance)
  for (i <- 0 until 32)
    io.writeData(i) := Cells.lut(0xcaca, product(i+32), product(i), lowReg, False)
  io.readyInMem := io.ordinaryReady || dsp
}
