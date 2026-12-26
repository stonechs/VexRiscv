package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.simple._

// Gowin 1024 x 16 single-port BSRAM. AD[1:0] enables the two write bytes.
class GowinSp16 extends BlackBox {
  addGeneric("BIT_WIDTH", 16)
  addGeneric("READ_MODE", 0)
  addGeneric("WRITE_MODE", 0)
  setDefinitionName("SP")
  noIoPrefix()
  val io = new Bundle {
    val DO = out Bits(32 bits)
    val DI = in Bits(32 bits)
    val BLKSEL = in Bits(3 bits)
    val AD = in Bits(14 bits)
    val WRE = in Bool()
    val CLK = in Bool()
    val CE = in Bool()
    val OCE = in Bool()
    val RESET = in Bool()
  }
  mapClockDomain(clock = io.CLK)
}

// 4 KiB, one synchronous read/write port, native byte write enables.
class MuraxDataSp4k(withOutputClear: Boolean = false) extends Component {
  val io = new Bundle {
    val clearOutput = if (withOutputClear) in Bool() else null
    val bus = slave(PipelinedMemoryBus(PipelinedMemoryBusConfig(32, 32)))
  }
  val address = (io.bus.cmd.address >> 2).resize(10)
  val halves = (0 until 2).map { half =>
    val ram = new GowinSp16
    ram.io.CE := io.bus.cmd.valid
    ram.io.WRE := io.bus.cmd.write
    ram.io.OCE := True
    ram.io.RESET := (if (withOutputClear) io.clearOutput else False)
    ram.io.BLKSEL := B(0, 3 bits)
    ram.io.AD := address.asBits ## B(0, 2 bits) ## io.bus.cmd.mask(half * 2 + 1 downto half * 2)
    ram.io.DI := B(0, 16 bits) ## io.bus.cmd.data(half * 16 + 15 downto half * 16)
    ram.io.DO(15 downto 0)
  }
  io.bus.cmd.ready := True
  io.bus.rsp.valid := RegNext(io.bus.cmd.fire && !io.bus.cmd.write) init(False)
  io.bus.rsp.data := halves.reverse.reduce(_ ## _)
}
