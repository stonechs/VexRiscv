package vexriscv.demo

import spinal.core._

// One registered DSP operation. With ACCLOAD low, the output captures A.
// Otherwise it captures the old output plus A. Only low bits are consumed,
// so wider accumulator carries cannot affect the modulo result.
private class AreaAccumulator extends BlackBox {
  setDefinitionName("ALU54D")
  addGeneric("OUT_REG", true)
  addGeneric("ALUD_MODE", 0)
  val A, B = in Bits(54 bits)
  val CASI = in Bits(55 bits)
  val ACCLOAD, ASIGN, BSIGN, CLK, CE, RESET = in Bool()
  val DOUT = out Bits(54 bits)
  val CASO = out Bits(55 bits)
  mapClockDomain(clock = CLK)
}
private object AreaAccumulator {
  def apply(data: Bits, accumulate: Bool, enable: Bool, clear: Bool): Bits = {
    val cell = new AreaAccumulator
    cell.A := data.resize(54)
    cell.B := 0
    cell.CASI := 0
    cell.ACCLOAD := accumulate
    cell.ASIGN := False
    cell.BSIGN := False
    cell.CE := enable
    cell.RESET := clear
    cell.DOUT.resize(data.getWidth)
  }
}
