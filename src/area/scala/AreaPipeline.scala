package vexriscv.demo

import spinal.core._
import vexriscv._
import vexriscv.plugin._

import vexriscv.plugin.IntAluPlugin._

// Keep the normal Stage input/output overrides, but register the decoded
// controls with exactly the same enable as the EX instruction payload.
class AreaPipeline(bus: DBusSimplePlugin, src: AreaSrc,
                   shift: AreaShift, mul: AreaMul, rv32e: Boolean) extends Plugin[VexRiscv] {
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
      // Keep INSTRUCTION intact for tracing. No consumer decodes the opcode
      // in EX, so synthesis can prune bits 6:0. Bits 31:7 overlap immediates,
      // register tags, access sizes, branch predicates and multiplier modes.
      val i = decode.output(INSTRUCTION)
      val accept = !execute.arbitration.isStuck
      def ex[T <: Data](key: Stageable[T], value: Data): Unit =
        drive(execute, key, RegNextWhen(value.asBits, accept))

      val opcode = i(6 downto 0)
      val f = i(14 downto 12)
      val op = opcode === 0x33
      val imm = opcode === 0x13
      val lui = opcode === 0x37
      val upper = lui || opcode === 0x17
      val load = opcode === 0x03
      val store = opcode === 0x23
      val branch = opcode === 0x63
      val jal = opcode === 0x6f
      val jalr = opcode === 0x67
      val jump = jal || jalr
      val rs1 = op || imm || load || store || branch || jalr
      val rs2 = op || store || branch
      val writes = op || imm || upper || load || jump
      // RV32E reserves the upper register numbers. Ignore only instructions
      // naming them as operands, never bit 4 of an immediate or shamt.
      val legal = if (rv32e) !((rs1 && i(19)) || (rs2 && i(24)) || (writes && i(11))) else True
      val multiply = op && i(25) && !f.msb
      val alu = imm || (op && !i(25))
      val shiftOp = alu && f(1 downto 0) === B"01"
      val slt = alu && f(2 downto 1) === B"01"
      val bitwise = alu && f.msb && !shiftOp
      val sub = branch || slt || (op && i(30) && f === 0)
      val zimm = opcode === 0x73 && f.msb

      ex(SRC1_CTRL, (jump || zimm) ## (upper || zimm))
      ex(SRC2_CTRL, (upper || jump || store) ## (upper || jump || load || imm))
      ex(SRC_LESS_UNSIGNED, (branch && f(1)) || (slt && f(0)))
      ex(SRC_USE_SUB_LESS, sub)
      ex(src.SRC2_FORCE_ZERO, lui)
      ex(ALU_CTRL, bitwise ## slt)
      // Direct LUT selectors: 00 pass/clear, 01 XOR, 10 OR, 11 AND.
      decode.insert(mul.LOGIC_CODE) := (bitwise && f(1)) ##
        (branch || (bitwise && (!f(1) || f(0))))
      ex(BRANCH_CTRL, (legal && jump) ## (legal && (branch || jalr)))
      ex(shift.SHIFT_CTRL, (shiftOp && f.msb) ## (shiftOp && (!f.msb || i(30))))
      ex(mul.IS_MUL, multiply)
      ex(bus.MEMORY_ENABLE, legal && (load || store))
      ex(bus.MEMORY_STORE, store)
      ex(RS1_USE, rs1)
      ex(RS2_USE, rs2)
      ex(REGFILE_WRITE_VALID, legal && writes && i(11 downto 7).orR)
      // Every writing operation has its result in MEM. For loads the
      // hazard unit still waits for the actual bus response (isFiring).
      drive(execute, BYPASSABLE_MEMORY_STAGE, B"1")

      // Both paths capture exactly once when MEM advances. A load uses
      // the low two bits of the captured word to select the addressed lane.
      val advance = !memory.arbitration.isStuck
      val data = execute.input(mul.EX_RESULT)
      drive(memory, BYPASSABLE_MEMORY_STAGE, B"1")
      val access = execute.input(bus.MEMORY_ENABLE)
      if (mul.dspOutputReg) {
        // DSP already captured the result (address sum for a bus access).
        drive(memory, REGFILE_WRITE_DATA, data)
        drive(memory, bus.MEMORY_ADDRESS_LOW, data(1 downto 0))
      } else {
        val lane = Mux(access, execute.output(bus.MEMORY_ADDRESS_LOW).asBits, data(1 downto 0))
        lane.setName("AreaPipeline_lane")
        drive(memory, REGFILE_WRITE_DATA, RegNextWhen(data(31 downto 2) ## lane, advance))
        drive(memory, bus.MEMORY_ADDRESS_LOW, memory.input(REGFILE_WRITE_DATA)(1 downto 0))
      }

      // Stores finish at command acceptance in EX. Only loads await a
      // response or use the lane formatter. One FF replaces enable + store.
      val pendingLoad = access && !execute.input(bus.MEMORY_STORE)
      drive(memory, bus.MEMORY_ENABLE, RegNextWhen(pendingLoad, advance).asBits)
      drive(memory, bus.MEMORY_STORE, B"0")
    }
  }
}
