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

    execute plug new Area {
      import execute._
      val op = input(INSTRUCTION)(13 downto 12)
      val signedA = op === B"01" || op === B"10"
      val signedB = op === B"01"
      insert(MUL_A) := ((signedA && input(RS1).msb) ## input(RS1)).asSInt
      insert(MUL_B) := ((signedB && input(RS2).msb) ## input(RS2)).asSInt
    }

    memory plug new Area {
      import memory._
      val product = (input(MUL_A) * input(MUL_B)).asBits
      if (sys.env.getOrElse("VEX_GROUP_STUDY", "none") == "writeback") {
        if (sys.env.getOrElse("VEX_MUL_SPLIT_WRITEBACK", "0") == "1") {
          insert(GroupedWritebackParts.MUL_LOW) := product(31 downto 0)
          insert(GroupedWritebackParts.MUL_HIGH) := product(63 downto 32)
        } else {
          insert(GroupedWritebackParts.MUL_DATA) := Mux(input(INSTRUCTION)(13 downto 12) === B"00", product(31 downto 0), product(63 downto 32))
        }
        insert(GroupedWritebackParts.MUL_VALID) := arbitration.isValid && input(IS_MUL)
      } else when(arbitration.isValid && input(IS_MUL)) {
        when(input(INSTRUCTION)(13 downto 12) === B"00") {
          output(REGFILE_WRITE_DATA) := product(31 downto 0)
        } otherwise {
          output(REGFILE_WRITE_DATA) := product(63 downto 32)
        }
      }
    }
  }
}
