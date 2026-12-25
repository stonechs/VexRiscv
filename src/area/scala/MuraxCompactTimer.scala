package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba3.apb._

// Commands are triggered by an APB write access. PWDATA is ignored.
// Reset clears and stops the counter. Start resumes counting from its value.
class MuraxCompactTimer extends Component {
  val io = new Bundle {
    val apb = slave(Apb3(addressWidth = 5, dataWidth = 32))
    val cycleCount = out Bits(32 bits)
  }
  val access = io.apb.PSEL(0) && io.apb.PENABLE
  val command = access && io.apb.PWRITE
  val start = command && io.apb.PADDR === U(0x00, 5 bits)
  val clear = command && io.apb.PADDR === U(0x04, 5 bits)
  val running = RegInit(False)
  val counter = Reg(UInt(32 bits)) init(0)
  when(clear) {
    counter := 0
    running := False
  } otherwise {
    when(start) { running := True }
    when(running) { counter := counter + 1 }
  }
  io.cycleCount := counter.asBits
  io.apb.PRDATA := Mux(io.apb.PADDR === U(0x18, 5 bits), counter.asBits, B(0, 32 bits))
  io.apb.PREADY := True
  io.apb.PSLVERROR := False
}
