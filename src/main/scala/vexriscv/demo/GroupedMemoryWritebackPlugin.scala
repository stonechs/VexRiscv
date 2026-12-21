package vexriscv.demo

import vexriscv._
import vexriscv.plugin._
import spinal.core._

object GroupedWritebackParts {
  object SHIFT_DATA extends Stageable(Bits(32 bits))
  object SHIFT_VALID extends Stageable(Bool)
  object MUL_DATA extends Stageable(Bits(32 bits))
  object MUL_LOW extends Stageable(Bits(32 bits))
  object MUL_HIGH extends Stageable(Bits(32 bits))
  object MUL_VALID extends Stageable(Bool)
  object MUL_LOW_SELECT extends Stageable(Bool)
}

class GroupedMemoryWritebackPlugin extends Plugin[VexRiscv] {
  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._
    require(memory != null && writeBack == null)
    val dbus = pipeline.plugins.collectFirst { case p: DBusSimplePlugin => p }.get
    memory plug new Area {
      import memory._
      import GroupedWritebackParts._
      val mul = output(MUL_VALID)
      val shift = output(SHIFT_VALID) && !mul
      val load = arbitration.isValid && input(dbus.MEMORY_ENABLE) && !mul && !shift
      val ordinary = !(mul || shift || load)
      def mask(sel: Bool, data: Bits): Bits = Mux(sel, data, B(0, 32 bits))
      output(REGFILE_WRITE_DATA).allowOverride
      if (sys.env.getOrElse("VEX_MUL_SPLIT_WRITEBACK", "0") == "1") {
        val mulLow = mul && (if (sys.env.getOrElse("VEX_MUL_SHIFT", "0") == "1")
          input(MUL_LOW_SELECT) else input(INSTRUCTION)(13 downto 12) === B"00")
        val mulHigh = mul && !mulLow
        output(REGFILE_WRITE_DATA) := mask(ordinary, input(REGFILE_WRITE_DATA)) |
          mask(load, output(HarvardRawRegFile.LOAD_FORMATTED)) | mask(shift, output(SHIFT_DATA)) |
          mask(mulLow, output(MUL_LOW)) | mask(mulHigh, output(MUL_HIGH))
      } else {
        output(REGFILE_WRITE_DATA) := mask(ordinary, input(REGFILE_WRITE_DATA)) |
          mask(load, output(HarvardRawRegFile.LOAD_FORMATTED)) |
          mask(shift, output(SHIFT_DATA)) | mask(mul, output(MUL_DATA))
      }
    }
  }
}
