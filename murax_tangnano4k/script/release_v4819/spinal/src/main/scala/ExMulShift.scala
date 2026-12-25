import spinal.core._

// V4.8.18 retains its row/column shift-factor decoder on the EX B input.
// No register in this component. The host CPU clocks writeData only when
// MEM can advance, sharing that register with integer arithmetic and CSR.
class ExMulShift extends Component {
  val io = new Bundle {
    val rs1, factorOrRs2, ordinary = in Bits(32 bits)
    val op = in Bits(2 bits)
    val amount = in UInt(5 bits)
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
  val low = Mux(io.shift, io.left || io.amount === 0, io.op === B"00")
  val dsp = io.mul || io.shift
  val result = Mux(low, product(31 downto 0), product(63 downto 32))
  io.writeData := Mux(dsp, result, io.ordinary)
  io.readyInMem := io.ordinaryReady || dsp
}

object GenerateExMulShift extends App {
  SpinalConfig(targetDirectory = "generated").generateVerilog(new ExMulShift)
}
