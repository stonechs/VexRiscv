package vexriscv.demo

import spinal.core._
import spinal.lib._
import vexriscv._
import vexriscv.plugin._

// Use the two clock inputs of each SDPB. The board supplies registered
// load responses. MEM write enable, address and data must meet half a cycle.
class AreaRegFile extends RegFilePlugin(vexriscv.plugin.SYNC, zeroBoot = true, x0Init = false, readInExecute = true) {
  override def build(cpu: VexRiscv): Unit = {
    import cpu._
    import cpu.config._
    cpu plug new Area {
      val rf = Mem(Bits(32 bits), 32).setName("RegFilePlugin_regFile")
      rf.addAttribute(Verilator.public)
      rf.init(List.fill(32)(B(0,32 bits)))
      // Select x0 at the narrow address port when SRC1 contributes a
      // constant. JALR still needs its original rs1 for the target, so
      // route it through the otherwise unused second port. Read the held
      // EX instruction on a stall, including a pending JALR dependency.
      val stalled = execute.arbitration.isStuck
      val ex = execute.input(INSTRUCTION)
      val di = decode.input(INSTRUCTION)
      def usesFirst(i: Bits): Bool = !i(2) && !(i(6) && i(4) && i(14))
      val fromDecode = !stalled && usesFirst(di)
      val fromEx = stalled && usesFirst(ex)
      val first = UInt(5 bits)
      for (i <- 0 until 5)
        first(i) := Cells.lut(0xf888, di(15+i), fromDecode, ex(15+i), fromEx)
      // Select the JALR base independently on both sides of the
      // stall mux. A stalled instruction must re-read its own address.
      def secondTag(i: Bits) = Mux(i(2), i(19 downto 15), i(24 downto 20))
      val nextTag = secondTag(di)
      val heldTag = secondTag(ex)
      val second = Bits(5 bits)
      for (i <- 0 until 5)
        second(i) := Cells.wide(nextTag(i), heldTag(i), stalled)
      execute.insert(RS1) := rf.readSync(first)
      execute.insert(RS2) := rf.readSync(second.asUInt)

      // Commit once, including a load only when its response has arrived.
      // x0 is initialized in the bitstream and is never written.
      val cd = ClockDomain.current
      val write = new ClockingArea(cd.copy(config = cd.config.copy(clockEdge = FALLING))) {
        val port = rf.writePort.setName("lastStageRegFileWrite")
        port.address := memory.output(INSTRUCTION)(11 downto 7).asUInt
        port.valid := memory.arbitration.isFiring && memory.output(REGFILE_WRITE_VALID) && port.address =/= 0
        port.data := memory.output(REGFILE_WRITE_DATA)
      }
    }
  }
}
