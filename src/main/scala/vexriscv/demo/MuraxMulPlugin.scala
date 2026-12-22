/*
MIT License

Copyright (c) 2016 Spinal HDL contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/
// Adapted from upstream VexRiscv MulSimplePlugin (MIT), for the three-stage pipeline.
package vexriscv.demo
import vexriscv.plugin._
import vexriscv._
import vexriscv.VexRiscv
import spinal.core._
import spinal.lib.KeepAttribute

// Infer a signed multiplier for the FPGA synthesis tool.
// One extra sign bit supports both signed and unsigned RV32M variants.
class MuraxMulPlugin extends Plugin[VexRiscv] with VexRiscvRegressionArg {
  object MUL_A extends Stageable(SInt(33 bits))
  object MUL_B extends Stageable(SInt(33 bits))
  object IS_MUL extends Stageable(Bool)
  object SHARED_SHIFT extends Stageable(Bool)
  object SHIFT_LOW extends Stageable(Bool)
  object MUL_RESULT extends Stageable(Bits(32 bits))

  override def getVexRiscvRegressionArgs(): Seq[String] = List("MUL=yes")

  override def setup(pipeline: VexRiscv): Unit = {
    import Riscv._
    import pipeline.config._
    val decoder = pipeline.service(classOf[DecoderService])
    decoder.addDefault(IS_MUL, False)
    decoder.add(List(MULX -> List[(Stageable[_ <: BaseType], Any)](
      REGFILE_WRITE_VALID -> True,
      BYPASSABLE_EXECUTE_STAGE -> False,
      BYPASSABLE_MEMORY_STAGE -> False,
      RS1_USE -> True, RS2_USE -> True, IS_MUL -> True
    )))
  }

  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    require(memory != null && writeBack == null)
    val multiplyInExecute = sys.env.getOrElse("VEX_MUL_EX", "0") == "1"

    execute plug new Area {
      import execute._
      val op = input(INSTRUCTION)(13 downto 12)
      val signedA = op === B"01" || op === B"10"
      val signedB = op === B"01"
      val operandA = SInt(33 bits)
      val operandB = SInt(33 bits)
      val selectLow = Bool()
      if (sys.env.getOrElse("VEX_MUL_SHIFT", "0") == "1") {
        val shifter = pipeline.plugins.collectFirst { case p: SharedMulShiftDecode => p }.get
        import shifter._
        val shift = input(SHIFT_CTRL) =/= ShiftCtrlEnum.DISABLE
        val left = input(SHIFT_CTRL) === ShiftCtrlEnum.SLL
        val amount = input(SRC2)(4 downto 0).asUInt
        val factorAmount = Mux(left, amount, U(0, 5 bits) - amount)
        val factor = (U(1, 32 bits) |<< factorAmount).asBits
        val signA = Mux(shift, input(SHIFT_CTRL) === ShiftCtrlEnum.SRA, signedA) && input(RS1).msb
        val signB = !shift && signedB && input(RS2).msb
        operandA := (signA ## input(RS1)).asSInt
        operandB := (signB ## Mux(shift, factor, input(RS2))).asSInt
        selectLow := Mux(shift, left || amount === 0, op === B"00")
        insert(SHARED_SHIFT) := shift
        insert(SHIFT_LOW) := Mux(shift, left || amount === 0, op === B"00")
        insert(GroupedWritebackParts.MUL_LOW_SELECT) := Mux(shift, left || amount === 0, op === B"00")
      } else {
        operandA := ((signedA && input(RS1).msb) ## input(RS1)).asSInt
        operandB := ((signedB && input(RS2).msb) ## input(RS2)).asSInt
        selectLow := op === B"00"
      }
      if (multiplyInExecute) {
        val product = (operandA * operandB).asBits
        insert(MUL_RESULT) := Mux(selectLow, product(31 downto 0), product(63 downto 32))
      } else {
        insert(MUL_A) := operandA
        insert(MUL_B) := operandB
      }
    }

    memory plug new Area {
      import memory._
      if (multiplyInExecute) {
        if (sys.env.getOrElse("VEX_GROUP_STUDY", "none") == "writeback") {
          if (sys.env.getOrElse("VEX_MUL_SPLIT_WRITEBACK", "0") == "1") {
            insert(GroupedWritebackParts.MUL_LOW) := input(MUL_RESULT)
            insert(GroupedWritebackParts.MUL_HIGH) := input(MUL_RESULT)
          } else {
            insert(GroupedWritebackParts.MUL_DATA) := input(MUL_RESULT)
          }
          insert(GroupedWritebackParts.MUL_VALID) := arbitration.isValid && (input(IS_MUL) ||
            (if (sys.env.getOrElse("VEX_MUL_SHIFT", "0") == "1") input(SHARED_SHIFT) else False))
          if (sys.env.getOrElse("VEX_MUL_SHIFT", "0") == "1") {
            insert(GroupedWritebackParts.SHIFT_DATA) := B(0, 32 bits)
            insert(GroupedWritebackParts.SHIFT_VALID) := False
          }
        } else when(arbitration.isValid && (input(IS_MUL) ||
            (if (sys.env.getOrElse("VEX_MUL_SHIFT", "0") == "1") input(SHARED_SHIFT) else False))) {
          output(REGFILE_WRITE_DATA) := input(MUL_RESULT)
        }
      } else {
        val product = (input(MUL_A) * input(MUL_B)).asBits
        if (sys.env.getOrElse("VEX_GROUP_STUDY", "none") == "writeback") {
          if (sys.env.getOrElse("VEX_MUL_SPLIT_WRITEBACK", "0") == "1") {
            insert(GroupedWritebackParts.MUL_LOW) := product(31 downto 0)
            insert(GroupedWritebackParts.MUL_HIGH) := product(63 downto 32)
          } else {
            val low = if (sys.env.getOrElse("VEX_MUL_SHIFT", "0") == "1") input(SHIFT_LOW) else input(INSTRUCTION)(13 downto 12) === B"00"
            insert(GroupedWritebackParts.MUL_DATA) := Mux(low, product(31 downto 0), product(63 downto 32))
          }
          if (sys.env.getOrElse("VEX_MUL_SHIFT", "0") == "1") {
            insert(GroupedWritebackParts.SHIFT_DATA) := B(0, 32 bits)
            insert(GroupedWritebackParts.SHIFT_VALID) := False
            insert(GroupedWritebackParts.MUL_VALID) := arbitration.isValid && (input(IS_MUL) || input(SHARED_SHIFT))
          } else {
            insert(GroupedWritebackParts.MUL_VALID) := arbitration.isValid && input(IS_MUL)
          }
        } else when(arbitration.isValid && (input(IS_MUL) ||
            (if (sys.env.getOrElse("VEX_MUL_SHIFT", "0") == "1") input(SHARED_SHIFT) else False))) {
          val low = if (sys.env.getOrElse("VEX_MUL_SHIFT", "0") == "1") input(SHIFT_LOW) else input(INSTRUCTION)(13 downto 12) === B"00"
          when(low) {
            output(REGFILE_WRITE_DATA) := product(31 downto 0)
          } otherwise {
            output(REGFILE_WRITE_DATA) := product(63 downto 32)
          }
        }
      }
    }
  }
}
