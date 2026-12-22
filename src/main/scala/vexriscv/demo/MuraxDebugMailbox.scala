package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba3.apb._

// Offset 0 writes data, offset 4 reads the sequence.
class MuraxDebugMailbox(legacyCycles: Boolean = true) extends Component {
  val io = new Bundle {
    val apb = slave(Apb3(Apb3Config(addressWidth = 12, dataWidth = 32)))
    val snapshot = out Bits(40 bits)
  }
  val data = Reg(Bits(32 bits)) init(0)
  val sequence = Reg(UInt(8 bits)) init(0)
  when(io.apb.PSEL(0) && io.apb.PENABLE && io.apb.PWRITE && io.apb.PADDR === 0) {
    data := io.apb.PWDATA
    sequence := sequence + 1
  }
  io.apb.PRDATA := data
  when(io.apb.PADDR === 4) { io.apb.PRDATA := sequence.asBits.resize(32) }
  if (legacyCycles) {
    val cycles = Reg(UInt(32 bits)) init(0)
    cycles := cycles + 1
    when(io.apb.PADDR === 8) { io.apb.PRDATA := cycles.asBits }
  }
  io.apb.PREADY := True
  io.apb.PSLVERROR := False
  io.snapshot := sequence.asBits ## data
}
