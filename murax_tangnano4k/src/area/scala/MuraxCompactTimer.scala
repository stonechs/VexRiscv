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
  val counter = Reg(UInt(32 bits)) init(0)
  when(start) { running := True }
  // A pair increments on carry-in. The first two LUTs compute
  // !start & (a ^ tick) and !start & (b ^ (a & tick)).
  // Start clears all pairs together, including on a wraparound edge.
  var carry = running
  for (lo <- 0 until 32 by 2) {
    val a = counter(lo)
    val b = counter(lo+1)
    // Restart the carry chain here with a parallel prefix reduction.
    // When stopped, the counter is zero, so no high pair can increment.
    val tick = if (lo == 20) counter(lo-1 downto 0).andR else carry
    counter(lo) := Cells.lut(0x0066, a, tick, False, start)
    counter(lo+1) := Cells.lut(0x006a, b, a, tick, start)
    carry = Cells.lut(0x8080, a, b, tick, False)
  }
  io.cycleCount := counter.asBits
  io.apb.PRDATA := Mux(io.apb.PADDR === U(0x18, 5 bits), counter.asBits, B(0, 32 bits))
  io.apb.PREADY := True
  io.apb.PSLVERROR := False
}
