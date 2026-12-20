package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba3.apb._
import spinal.lib.misc.{InterruptCtrl, Prescaler, Timer}

// Original prescaler and Timer A register map. Timer B is absent.
class MuraxCompactTimer extends Component {
  val io = new Bundle {
    val apb = slave(Apb3(addressWidth = 5, dataWidth = 32))
    val interrupt = out Bool()
  }
  val prescaler = Prescaler(16)
  val timer = Timer(16)
  val busCtrl = Apb3SlaveFactory(io.apb)
  val prescalerBridge = prescaler.driveFrom(busCtrl, 0x00)
  val timerBridge = timer.driveFrom(busCtrl, 0x0C)(
    ticks = List(True, prescaler.io.overflow),
    clears = List(timer.io.full)
  )
  val irq = InterruptCtrl(1)
  val irqBridge = irq.driveFrom(busCtrl, 0x04)
  irq.io.inputs(0) := timer.io.full
  io.interrupt := irq.io.pendings.orR
}
