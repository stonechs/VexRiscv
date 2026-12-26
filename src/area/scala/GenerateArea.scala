package vexriscv.demo

import spinal.core._
import vexriscv._
import vexriscv.plugin._

object GenerateArea {
  def main(args: Array[String]): Unit = {
    val width = args(0).toInt
    val debugAlignment = args(1).toBoolean
    val checkBounds = if (args.length > 2) args(2).toBoolean else true
    val checkLoaderAlignment = if (args.length > 3) args(3).toBoolean else true
    val decodeDataAddress = if (args.length > 4) args(4).toBoolean else true
    val fixedDataTarget = if (args.length > 5) args(5).toUpperCase else "RAM"
    val checkArithmeticOverflow = if (args.length > 6) args(6).toBoolean else false
    SpinalConfig(noRandBoot = true, headerWithRepoHash = false, targetDirectory = sys.env("VEX_OUT")).generateVerilog {
      val cfg = MuraxConfig.default.copy(coreFrequency = 27 MHz, gpioWidth = 1,
        pipelineDBus = false, onChipRamHexFile = sys.env("VEX_BOOT_HEX"))
      val plugins = cfg.cpuPlugins
      val bus = new AreaDBus
      val csr = new AreaCsr
      val branch = new AreaBranch(debugAlignment, width)
      val src = new AreaSrc(width)
      val shift = new AreaShift
      val mul = new AreaMul(shift)
      for (i <- plugins.indices) plugins(i) = plugins(i) match {
        case _: DBusSimplePlugin => bus
        case _: IBusSimplePlugin => new AreaFetch(width, branch, csr)
        case _: BranchPlugin => branch
        // Initialize both synchronous RF copies in the FPGA image. x0
        // stays zero across warm resets because writes to rd=0 are blocked
        // by AreaPipeline and again at the physical RF write port.
        case _: RegFilePlugin => new AreaRegFile
        case _: HazardSimplePlugin => new AreaHazard(bus, src.upperStart)
        case _: IntAluPlugin => new AreaAlu(shift, mul, csr)
        case _: SrcPlugin => src
        case _: LightShifterPlugin => shift
        case _: CsrPlugin => csr
        case other => other
      }
      plugins += mul
      plugins += new AreaPipeline(bus, csr, src, shift, mul)
      val soc = AreaSoC(cfg, width, checkBounds, checkLoaderAlignment,
        decodeDataAddress, fixedDataTarget, checkArithmeticOverflow)
      soc.setDefinitionName("MuraxJtag")
      soc
    }
  }
}
