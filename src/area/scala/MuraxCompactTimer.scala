package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba3.apb._

// Commands are triggered by an APB write access. PWDATA is ignored.
// A start command clears the counter and starts it on the next cycle.
class MuraxCompactTimer extends Component {
  val io = new Bundle {
    val apb = slave(Apb3(addressWidth = 5, dataWidth = 32))
    val cycleCount = out Bits(32 bits)
  }
  val access = io.apb.PSEL(0) && io.apb.PENABLE
  val command = access && io.apb.PWRITE
  val start = command && io.apb.PADDR === U(0x00, 5 bits)
  val running = RegInit(False)
  // Map synchronous restart to the flip-flops and use a native incrementer.
  val countDomain = ClockDomain.current.copy(
    config = ClockDomain.current.config.copy(resetKind = SYNC))
  val counter = countDomain(Reg(UInt(32 bits)) init(0))
  when(start) { running := True }
  when(start) { counter := 0 } elsewhen(running) { counter := counter + 1 }
  io.cycleCount := counter.asBits
  io.apb.PRDATA := Mux(io.apb.PADDR === U(0x18, 5 bits), counter.asBits, B(0, 32 bits))
  io.apb.PREADY := True
  io.apb.PSLVERROR := False
}
