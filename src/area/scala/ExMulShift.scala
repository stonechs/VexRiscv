package vexriscv.demo

import spinal.core._

// Register the result in the DSP. CE follows MEM advancement, including
// outstanding bus transactions. The product and word selector must hold together.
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

class ExMulShift extends Component {
  val io = new Bundle {
    val logicData, csrData, sum, factor = in Bits(32 bits)
    val useLogic, slt, less = in Bool()
    val fill, sign = in Bool()
    val op = in Bits(2 bits)
    val zeroShift = in Bool()
    val mul, shift, left, arithmetic, ordinaryReady, advance = in Bool()
    val writeData = out Bits(32 bits)
    val readyInMem = out Bool()
  }
  noIoPrefix()
  val selected = Bits(32 bits)
  for (i <- 0 until 32)
    selected(i) := Cells.wide(io.sum(i), io.logicData(i), io.useLogic)
  // Only implemented CSR read bits need an OR. The selected word
  // is zero during CSR accesses, and csrData is zero otherwise.
  val a = selected | io.csrData
  val b = io.factor
  val signedA = (io.shift && io.arithmetic) || (io.mul && io.op.xorR)
  val signedB = io.mul && !io.op(1)
  private val unit = new RegisteredMultiplier
  // With factor one, A[32] becomes bit zero of the high word.
  // This gives SLT/SLTU a zero-extended result without clearing A[31:0].
  val extend = signedA && a.msb
  unit.A := B(3 bits, default -> extend) ## (extend || (io.slt && io.less)) ## a
  unit.B := B(4 bits, default -> (signedB && b.msb)) ## b
  unit.ASIGN := True
  unit.BSIGN := True
  unit.CLK := ClockDomain.current.readClockWire
  unit.CE := io.advance
  unit.RESET := False
  val low = !io.slt && !((io.mul && io.op.orR) || (io.shift && !io.left && !io.zeroShift))
  val lowReg = RegNextWhen(low, io.advance)
  // During narrow loads the upper word mux supplies sign or zero.
  // Keep bits 1:0 (the load address) outside the fill feedback path.
  val pick = Mux(io.fill, io.sign, lowReg)
  for (i <- 0 until 8)
    io.writeData(i) := Cells.lut(0xcaca, unit.DOUT(i+32), unit.DOUT(i), lowReg, False)
  for (i <- 8 until 32)
    io.writeData(i) := Cells.select(unit.DOUT(i+32), unit.DOUT(i), pick, io.fill)
  io.readyInMem := io.ordinaryReady || io.mul || io.shift
}
