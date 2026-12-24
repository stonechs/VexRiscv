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
  val busCtrl = Apb3SlaveFactory(io.apb)
  val limit = busCtrl.createReadAndWrite(UInt(16 bits), 0x00)
  val counter = Reg(UInt(16 bits))
  val overflow = counter === 0
  when(busCtrl.isWriting(0x00)) {
    counter := io.apb.PWDATA(15 downto 0).asUInt
  } elsewhen(overflow) {
    counter := limit
  } otherwise {
    counter := counter - 1
  }
  val timer = Timer(16)
  io.cycleCount := timer.io.value.asBits ## (~counter).asBits
  busCtrl.read(io.cycleCount, 0x18)
  val timerBridge = timer.driveFrom(busCtrl, 0x0C)(
    ticks = List(True, overflow),
    clears = List(timer.io.full)
  )
  val irq = InterruptCtrl(1)
  val irqBridge = irq.driveFrom(busCtrl, 0x04)
  irq.io.inputs(0) := timer.io.full
  io.interrupt := irq.io.pendings.orR
}
