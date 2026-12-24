package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba3.apb._
import spinal.lib.misc.{InterruptCtrl, Timer}

// The benchmark sees the upper timer and the inverted downcounter as a
// single cycle counter. Reload directly from PWDATA on the write edge.
class MuraxCompactTimer extends Component {
  val io = new Bundle {
    val apb = slave(Apb3(addressWidth = 5, dataWidth = 32))
    val interrupt = out Bool()
    val cycleCount = out Bits(32 bits)
  }
  // Only Timer A count is readable, as its 16-bit value or the 32-bit
  // cycle-count view. Timer and IRQ writes retain their original semantics.
  val writeBus = Apb3(addressWidth = 5, dataWidth = 32)
  writeBus.PADDR := io.apb.PADDR
  writeBus.PSEL := io.apb.PSEL
  writeBus.PENABLE := io.apb.PENABLE
  writeBus.PWRITE := io.apb.PWRITE
  writeBus.PWDATA := io.apb.PWDATA
  io.apb.PREADY := writeBus.PREADY
  io.apb.PSLVERROR := writeBus.PSLVERROR
  val busCtrl = Apb3SlaveFactory(writeBus)
  val limit = busCtrl.createReadAndWrite(UInt(16 bits), 0x00)
  // Accumulation wraps in the low 16 bits. A write overrides reload
  // even when the old counter reaches zero on that same edge.
  val counter = UInt(16 bits)
  val overflow = counter === 0
  val writeLimit = busCtrl.isWriting(0x00)
  val step = Mux(writeLimit, io.apb.PWDATA(15 downto 0),
    Mux(overflow, limit.asBits, B(0xffff, 16 bits)))
  counter := AreaAccumulator(step, !(writeLimit || overflow), True, False).asUInt

  val timer = Timer(16)
  timer.rework {
    // Preserve Timer.driveFrom, including inhibitFull and clear priority.
    // Pair equality leaves the carry chain free for integer arithmetic.
    val equal = (0 until 16 by 2).map { i =>
      Cells.lut(0x8421, timer.io.value(i), timer.io.value(i+1),
        timer.io.limit(i), timer.io.limit(i+1))
    }.reduce(_ && _)
    timer.io.value.removeAssignments() := AreaAccumulator(B(1, 16 bits), True,
      timer.io.tick && !equal, timer.io.clear).asUInt
    timer.limitHit.removeAssignments() := equal
  }
  io.cycleCount := timer.io.value.asBits ## (~counter).asBits
  val readCycles = io.apb.PADDR === U(0x18, 5 bits)
  val readTimerA = io.apb.PADDR === U(0x14, 5 bits)
  val readHigh = Mux(readCycles, timer.io.value.asBits, B(0, 16 bits))
  val readLow = Mux(readCycles, (~counter).asBits, B(0, 16 bits)) |
                Mux(readTimerA, timer.io.value.asBits, B(0, 16 bits))
  io.apb.PRDATA := readHigh ## readLow
  val timerBridge = timer.driveFrom(busCtrl, 0x0C)(
    ticks = List(True, overflow),
    clears = List(timer.io.full)
  )
  val irq = InterruptCtrl(1)
  val irqBridge = irq.driveFrom(busCtrl, 0x04)
  irq.io.inputs(0) := timer.io.full
  io.interrupt := irq.io.pendings.orR
}
