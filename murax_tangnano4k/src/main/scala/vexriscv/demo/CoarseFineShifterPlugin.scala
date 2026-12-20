package vexriscv.demo

import spinal.core._
import spinal.lib.Reverse
import vexriscv.VexRiscv
import vexriscv.plugin.LightShifterPlugin

// Shared by the CPU plugin and the standalone synthesis top.
object CoarseFineShiftLogic {
  def apply(source: Bits, amount: UInt, left: Bool, arithmetic: Bool, stride: Int): Bits = {
    require(stride == 4 || stride == 8)
    val lowBits = log2Up(stride)
    val data = Mux(left, Reverse(source), source)
    val sign = arithmetic && data.msb
    val extended = (sign ## data).asSInt

    val coarse = (0 until 32 / stride).map { i =>
      val selected = amount(4 downto lowBits) === U(i, 5 - lowBits bits)
      val candidate = (extended >> (i * stride)).resize(32).asBits
      Mux(selected, candidate, B(0, 32 bits))
    }.reduce(_ | _)
    val coarseExtended = (sign ## coarse).asSInt
    val fine = (0 until stride).map { i =>
      val selected = amount(lowBits - 1 downto 0) === U(i, lowBits bits)
      val candidate = (coarseExtended >> i).resize(32).asBits
      Mux(selected, candidate, B(0, 32 bits))
    }.reduce(_ | _)
    Mux(left, Reverse(fine), fine)
  }
}

// Reuse the shift instruction decoder and replace the iterative datapath.
class CoarseFineShifterPlugin(stride: Int = 8) extends LightShifterPlugin {
  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._

    execute plug new Area {
      import execute._
      val left = input(SHIFT_CTRL) === ShiftCtrlEnum.SLL
      val arithmetic = input(SHIFT_CTRL) === ShiftCtrlEnum.SRA
      val result = CoarseFineShiftLogic(input(SRC1), input(SRC2)(4 downto 0).asUInt, left, arithmetic, stride)
      when(arbitration.isValid && input(SHIFT_CTRL) =/= ShiftCtrlEnum.DISABLE) {
        output(REGFILE_WRITE_DATA) := result
      }
    }
  }
}

class StandaloneCoarseFineShifter(stride: Int) extends Component {
  val io = new Bundle {
    val source = in Bits(32 bits)
    val amount = in UInt(5 bits)
    val left = in Bool()
    val arithmetic = in Bool()
    val result = out Bits(32 bits)
  }
  io.result := CoarseFineShiftLogic(io.source, io.amount, io.left, io.arithmetic && !io.left, stride)
}

object GenerateStandaloneCoarseFineShifter {
  def main(args: Array[String]): Unit = {
    require(args.length == 2)
    SpinalConfig(targetDirectory = args(0)).generateVerilog {
      val top = new StandaloneCoarseFineShifter(args(1).toInt)
      top.setDefinitionName("StandaloneCoarseFineShifter")
      top
    }
  }
}
