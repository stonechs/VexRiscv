package vexriscv.demo

import spinal.core._

// AreaMul supplies the row/column shift-factor decoder on the EX B input.
// No register in this component. AreaPipeline clocks writeData only when
// MEM can advance, sharing that register with integer arithmetic and CSR.
class ExMulShift extends Component {
  val io = new Bundle {
    val rs1, factorOrRs2, ordinary = in Bits(32 bits)
    val sum = in Bits(32 bits)
    val useSum = in Bool()
    val op = in Bits(2 bits)
    val zeroShift = in Bool()
    val mul, shift, left, arithmetic, ordinaryReady = in Bool()
    val writeData = out Bits(32 bits)
    val readyInMem = out Bool()
  }
  noIoPrefix()
  // The factor is always positive, even when its bit 31 is set.
  val signedA = Mux(io.shift, io.arithmetic, io.op === B"01" || io.op === B"10")
  val signedB = !io.shift && io.op === B"01"
  val a = ((signedA && io.rs1.msb) ## io.rs1).asSInt
  val b = ((signedB && io.factorOrRs2.msb) ## io.factorOrRs2).asSInt
  val product = (a * b).asBits
  // Right shift by zero uses factor 1 and must return the low word.
  val low = Mux(io.shift, io.left || io.zeroShift, io.op === B"00")
  val dsp = io.mul || io.shift
  // The ALU drives zero for MUL and shift. CSR decode excludes both.
  // A single LUT per bit selects low/high and forces zero for non-DSP ops.
  val result = Bits(32 bits)
  for (i <- 0 until 32)
    result(i) := Cells.lut(0xac00, product(i), product(i+32), low, dsp)
  // (sum & useSum) | DSP | logic/SLT/CSR, one LUT4 per output bit.
  for (i <- 0 until 32)
    io.writeData(i) := Cells.lut(0xfff8, io.sum(i), io.useSum, result(i), io.ordinary(i))
  io.readyInMem := io.ordinaryReady || dsp
}
