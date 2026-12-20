package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba3.apb._
import spinal.lib.bus.simple._

// APB setup/access driven by the stalled upstream command. The response is registered.
class DirectApbBridge extends Component {
  val io = new Bundle {
    val pipelinedMemoryBus = slave(PipelinedMemoryBus(PipelinedMemoryBusConfig(32, 32)))
    val apb = master(Apb3(Apb3Config(addressWidth = 8, dataWidth = 32)))
  }
  val cmd = io.pipelinedMemoryBus.cmd
  val access = RegInit(False)
  when(!access) {
    when(cmd.valid) { access := True }
  } otherwise {
    when(io.apb.PREADY || !cmd.valid) { access := False }
  }
  io.apb.PSEL(0) := cmd.valid
  io.apb.PENABLE := access
  io.apb.PADDR := cmd.address(7 downto 0)
  io.apb.PWRITE := cmd.write
  io.apb.PWDATA := cmd.data
  cmd.ready := access && io.apb.PREADY
  val readFire = cmd.fire && !cmd.write
  io.pipelinedMemoryBus.rsp.valid := RegNext(readFire) init(False)
  val response = Reg(Bits(32 bits))
  when(readFire) { response := io.apb.PRDATA }
  io.pipelinedMemoryBus.rsp.data := response
}