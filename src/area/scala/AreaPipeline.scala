package vexriscv.demo

import spinal.core._
import vexriscv._
import vexriscv.plugin._

import vexriscv.plugin.IntAluPlugin._

// Replace the default Pipeline register driver, leaving Stage.input and
// Stage.output intact for consumers and conditional overrides. This avoids
// carrying a second copy of control alongside the registered instruction.
class AreaPipeline(bus: DBusSimplePlugin, src: AreaSrc,
                   shift: AreaShift, mul: AreaMul) extends Plugin[VexRiscv] {
  private def drive[T <: Data](stage: Stage, key: Stageable[T], value: Bits): Unit = {
    stage.input(key)
    val default = stage.inputsDefault.remove(key.asInstanceOf[Stageable[Data]]).get
    default.assignFromBits(value)
  }
  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    require(!config.withRvc && memory != null && writeBack == null)
    pipeline plug new Area {
      // Encode the supported major opcodes in four bits before the EX register.
      val di = decode.output(INSTRUCTION)
      val op = di(6) ## di(4) ## di(2) ## (di(5) ^ di(3))
      val saved = RegNextWhen(di(31 downto 7) ## op, !execute.arbitration.isStuck)
      val op4 = saved(3 downto 0)
      val op3 = (op4(3) && !op4(0)) || (!op4(3) && !op4(2) && op4(1))
      val op5 = op4(3) || (op4(2) && op4(0)) || (!op4(1) && op4(0))
      val opcode = op4(3) ## op5 ## op4(2) ## op3 ## op4(1) ## B"11"
      drive(execute, INSTRUCTION, saved(28 downto 4) ## opcode)
      val i = execute.input(INSTRUCTION)
      def matches(mask: Long, value: Long) = (i & B(mask,32 bits)) === B(value,32 bits)
      def ex[T <: Data](key: Stageable[T], value: Data): Unit = drive(execute,key,value.asBits)

      // These reduced masks depend on the RV32I + multiply decoder and the
      // absence of C, DIV, atomics and user/supervisor modes on this board.
      ex(SRC1_CTRL, (!i(4) && i(2)) ## (!i(6) && i(2)))
      ex(SRC2_CTRL, (i(2) || i(6 downto 4) === B"010") ## (i(2) || !i(5)))
      ex(SRC_LESS_UNSIGNED, matches(0x2010,0x2000) || matches(0x5000,0x1000))
      val sub = matches(0x44,0x40) || matches(0x2014,0x2010) || matches(0x40004034,0x40000030)
      ex(SRC_USE_SUB_LESS, sub)
      // Only LUI needs a zero PC slice. Shifts consume SRC2 as shamt.
      ex(src.SRC2_FORCE_ZERO, i(2) && i(5) && !i(6))
      ex(ALU_CTRL, (matches(0x6004,0x6000) || matches(0x5004,0x4000)) ## matches(0x6004,0x2000))
      ex(ALU_BITWISE_CTRL, i(12) ## (i(13 downto 12) === B"10"))
      ex(BRANCH_CTRL, ((i(6) && i(3)) || matches(0x1c,4)) ## matches(0x58,0x40))
      ex(shift.SHIFT_CTRL, matches(0x7054,0x5010) ##
        (matches(0x40003054,0x40001010) || matches(0x02007054,0x1010)))
      ex(mul.IS_MUL, matches(0x02000074,0x02000030))
      ex(bus.MEMORY_ENABLE, matches(0x58,0))
      ex(bus.MEMORY_STORE, i(5))
      // Only load, store, OP, OP-IMM, branch and JALR read rs1.
      // JALR uses the second physical port but compares the rs1 tag.
      val regSources = !i(2) && !(i(6) && i(4))
      ex(RS1_USE, regSources || (i(2) && i(6) && !i(3)))
      ex(RS2_USE, regSources && i(5))
      // The reconstructed opcodes split at bit 6. In the high group
      // only jumps write a link. In the low group bit 4 covers integer
      // and U-type results. Reuse the bus decode for the remaining loads.
      def isLoad = execute.input(bus.MEMORY_ENABLE) && !execute.input(bus.MEMORY_STORE)
      ex(REGFILE_WRITE_VALID, i(11 downto 7).orR &&
        Mux(i(6), i(2) || i(3), i(4) || isLoad))

      val majorOpcode = i(6 downto 0)
      // For OP the old mask already required bit 25 clear, which
      // excludes funct7=1. Multiply/shift readiness comes from AreaMul.
      val integer = {
        val op = majorOpcode === 0x13 || (majorOpcode === 0x33 && !i(25))
        (op && i(13 downto 12) =/= B"01") || majorOpcode === 0x37 || majorOpcode === 0x17
      }
      ex(BYPASSABLE_MEMORY_STAGE, integer || majorOpcode === 3)

      // Both paths capture exactly once when MEM advances. A load uses
      // the low two bits of the captured word to select the addressed lane.
      val advance = !memory.arbitration.isStuck
      val data = execute.input(mul.EX_RESULT)
      val access = execute.input(bus.MEMORY_ENABLE)
      if (mul.dspOutputReg) {
        // DSP already captured the result (address sum for a load).
        drive(memory, REGFILE_WRITE_DATA, data)
        drive(memory, bus.MEMORY_ADDRESS_LOW, data(1 downto 0))
      } else {
        val lane = Mux(access, execute.output(bus.MEMORY_ADDRESS_LOW).asBits, data(1 downto 0))
        lane.setName("AreaPipeline_lane")
        drive(memory, REGFILE_WRITE_DATA, RegNextWhen(data(31 downto 2) ## lane, advance))
        drive(memory, bus.MEMORY_ADDRESS_LOW, memory.input(REGFILE_WRITE_DATA)(1 downto 0))
      }

      // Stores complete their command in EX. Only loads need a MEM
      // response and lane formatting, so one bit replaces two flags.
      val pendingLoad = isLoad
      drive(memory, bus.MEMORY_ENABLE, RegNextWhen(pendingLoad, advance).asBits)
      drive(memory, bus.MEMORY_STORE, B"0")
    }
  }
}
