package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.simple._

// 4 KiB, one synchronous read/write port. Independent byte lanes preserve SB/SH.
class MuraxDataSp4k extends Component {
  val io = new Bundle {
    val bus = slave(PipelinedMemoryBus(PipelinedMemoryBusConfig(32, 32)))
  }
  val address = (io.bus.cmd.address >> 2).resize(10)
  val bytes = (0 until 4).map { lane =>
    val ram = Mem(Bits(8 bits), 1024)
    ram.readWriteSync(
      address = address,
      data = io.bus.cmd.data(lane * 8 + 7 downto lane * 8),
      enable = io.bus.cmd.valid && (!io.bus.cmd.write || io.bus.cmd.mask(lane)),
      write = io.bus.cmd.write
    )
  }
  io.bus.cmd.ready := True
  io.bus.rsp.valid := RegNext(io.bus.cmd.fire && !io.bus.cmd.write) init(False)
  io.bus.rsp.data := bytes.reverse.reduce(_ ## _)
}
