package vexriscv.demo

import spinal.core._
import spinal.lib._
import vexriscv._
import vexriscv.plugin._

// Use the two clock inputs of each SDPB. The board supplies registered
// load responses. MEM write enable, address and data must meet half a cycle.
class AreaRegFile(tagWidth: Int) extends RegFilePlugin(vexriscv.plugin.SYNC, zeroBoot = true, x0Init = false, readInExecute = true) {
  override def build(cpu: VexRiscv): Unit = {
    import cpu._
    import cpu.config._
    cpu plug new Area {
      val rf = Mem(Bits(32 bits), 1 << tagWidth).setName("RegFilePlugin_regFile")
      // Gowin maps 16x32 to discrete FFs unless block RAM is requested.
      if (tagWidth == 4) rf.addAttribute("syn_ramstyle", "block_ram")
      rf.addAttribute(Verilator.public)
      rf.init(List.fill(1 << tagWidth)(B(0,32 bits)))
      val src = Mux(execute.arbitration.isStuck, execute.input(INSTRUCTION), decode.input(INSTRUCTION))
      execute.insert(RS1) := rf.readSync(src(15, tagWidth bits).asUInt)
      execute.insert(RS2) := rf.readSync(src(20, tagWidth bits).asUInt)

      // Commit once, including a load only when its response has arrived.
      // x0 is initialized in the bitstream and is never written.
      val cd = ClockDomain.current
      val write = new ClockingArea(cd.copy(config = cd.config.copy(clockEdge = FALLING))) {
        val port = rf.writePort.setName("lastStageRegFileWrite")
        port.address := memory.output(INSTRUCTION)(7, tagWidth bits).asUInt
        port.valid := memory.arbitration.isFiring && memory.output(REGFILE_WRITE_VALID) && port.address =/= 0
        port.data := memory.output(REGFILE_WRITE_DATA)
      }
    }
  }
}
