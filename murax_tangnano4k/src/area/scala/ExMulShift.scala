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
    val useLogic, useSum, slt, less = in Bool()
    val op = in Bits(2 bits)
    val zeroShift = in Bool()
    val mul, shift, left, arithmetic, ordinaryReady, advance = in Bool()
    val writeData = out Bits(32 bits)
    val readyInMem = out Bool()
  }
  noIoPrefix()
  val selected = Bits(32 bits)
  for (i <- 0 until 32)
    selected(i) := Cells.lut(0xf888, io.logicData(i), io.useLogic, io.sum(i), io.useSum)
  // CSR data is zero for non-CSR instructions; SLT only uses bit zero.
  val a = selected | io.csrData | (io.slt && io.less).asBits.resize(32)
  val b = io.factor
  val signedA = (io.shift && io.arithmetic) || (io.mul && io.op.xorR)
  val signedB = io.mul && !io.op(1)
  private val unit = new RegisteredMultiplier
  unit.A := B(4 bits, default -> (signedA && a.msb)) ## a
  unit.B := B(4 bits, default -> (signedB && b.msb)) ## b
  unit.ASIGN := True
  unit.BSIGN := True
  unit.CLK := ClockDomain.current.readClockWire
  unit.CE := io.advance
  unit.RESET := False
  val low = !((io.mul && io.op.orR) || (io.shift && !io.left && !io.zeroShift))
  val lowReg = RegNextWhen(low, io.advance)
  for (i <- 0 until 32)
    io.writeData(i) := Cells.lut(0xcaca, unit.DOUT(i+32), unit.DOUT(i), lowReg, False)
  io.readyInMem := io.ordinaryReady || io.mul || io.shift
}
