package vexriscv.demo

import spinal.core._
import spinal.lib.Reverse
import vexriscv._
import vexriscv.plugin.LightShifterPlugin

// Independent EX and MEM shifters, each described with a variable shift.
class PipelinedInferredShifterPlugin(coarseFirst: Boolean) extends LightShifterPlugin {
  object PARTIAL extends Stageable(Bits(32 bits))
  object REMAINING extends Stageable(UInt(3 bits))
  object SHIFT_SIGN extends Stageable(Bool)
  object SHIFT_LEFT extends Stageable(Bool)

  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    require(memory != null && writeBack == null)
    execute plug new Area {
      import execute._
      val left = input(SHIFT_CTRL) === ShiftCtrlEnum.SLL
      val data = Mux(left, Reverse(input(SRC1)), input(SRC1))
      val sign = input(SHIFT_CTRL) === ShiftCtrlEnum.SRA && data.msb
      val amount = input(SRC2)(4 downto 0).asUInt
      val firstAmount = if (coarseFirst) (amount(4 downto 3) ## U(0, 3 bits)).asUInt else amount(2 downto 0).resize(5)
      val partial = (((sign ## data).asSInt) >> firstAmount).resize(32).asBits
      insert(PARTIAL) := partial
      insert(REMAINING) := (if (coarseFirst) amount(2 downto 0) else amount(4 downto 3).resize(3))
      insert(SHIFT_SIGN) := sign
      insert(SHIFT_LEFT) := left
    }
    memory plug new Area {
      import memory._
      val remaining = input(REMAINING)
      val secondAmount = if (coarseFirst) remaining.resize(5) else (remaining(1 downto 0) ## U(0, 3 bits)).asUInt
      val extended = (input(SHIFT_SIGN) ## input(PARTIAL)).asSInt
      val shifted = (extended >> secondAmount).resize(32).asBits
      val result = Mux(input(SHIFT_LEFT), Reverse(shifted), shifted)
      if (sys.env.getOrElse("VEX_GROUP_STUDY", "none") == "writeback") {
        insert(GroupedWritebackParts.SHIFT_DATA) := result
        insert(GroupedWritebackParts.SHIFT_VALID) := arbitration.isValid && input(SHIFT_CTRL) =/= ShiftCtrlEnum.DISABLE
      } else when(arbitration.isValid && input(SHIFT_CTRL) =/= ShiftCtrlEnum.DISABLE) {
        output(REGFILE_WRITE_DATA) := result
      }
    }
  }
}

// Decode shift instructions without building a separate shifter.
class SharedMulShiftDecode extends LightShifterPlugin {
  override def build(pipeline: VexRiscv): Unit = ()
}
