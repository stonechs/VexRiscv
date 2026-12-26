package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba3.apb._

// Commands are triggered by an APB write access. PWDATA is ignored.
// A start command clears the counter and starts it on the next cycle.
class MuraxCompactTimer(useDsp: Boolean) extends Component {
  val io = new Bundle {
    val apb = slave(Apb3(addressWidth = 5, dataWidth = 32))
    val cycleCount = out Bits(32 bits)
  }
  val access = io.apb.PSEL(0) && io.apb.PENABLE
  val command = access && io.apb.PWRITE
  val start = command && io.apb.PADDR === U(0x00, 5 bits)
  val running = RegInit(False)
  when(start) { running := True }
  val counter = if (useDsp) {
    // The low 32 bits wrap independently of the unused high bits.
    val tick = new TimerAccumulator
    tick.A := 1
    tick.B := 0
    tick.CASI := 0
    tick.ACCLOAD := True
    tick.ASIGN := False
    tick.BSIGN := False
    tick.CE := running
    tick.RESET := start || ClockDomain.current.isResetActive
    tick.DOUT(31 downto 0).asUInt
  } else {
    // systemReset is generated and stretched in this same clock domain.
    // Share the synchronous FF reset with APB start, leaving each group's
    // enable and four-bit increment independent of the clear condition.
    val countDomain = ClockDomain.current.copy(
      config = ClockDomain.current.config.copy(resetKind = SYNC))
    val counter = countDomain(Reg(UInt(32 bits)) init(0))
    // Clear wins over a carry. Before the first start all bits are zero,
    // so only the lowest group needs an explicit running enable.
    // Every group sees the old count on the same edge, including at wrap.
    val step = 4
    for (lo <- 0 until 32 by step) {
      val hi = lo + step - 1
      val enable = if (lo == 0) running else counter(lo-1 downto 0).andR
      val part = counter(hi downto lo)
      val next = UInt(step bits)
      for (i <- 0 until step)
        next(i) := (if (i == 0) !part(i) else part(i) ^ part(i-1 downto 0).andR)
      when(start) { counter(hi downto lo) := 0 } elsewhen(enable) {
        counter(hi downto lo) := next
      }
    }
    counter
  }
  io.cycleCount := counter.asBits
  io.apb.PRDATA := Mux(io.apb.PADDR === U(0x18, 5 bits), counter.asBits, B(0, 32 bits))
  io.apb.PREADY := True
  io.apb.PSLVERROR := False
}
