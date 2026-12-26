package vexriscv.demo

import spinal.core._
import vexriscv._
import vexriscv.plugin._

object GenerateArea {
  def main(args: Array[String]): Unit = {
    val width = args(0).toInt
    val debugAlignment = args(1).toBoolean
    val dspOutputReg = args.lift(2).getOrElse("1") match {
      case "1" => true
      case "0" => false
      case value => throw new IllegalArgumentException(s"DspOutputReg must be 0 or 1, got $value")
    }
    SpinalConfig(noRandBoot = true, headerWithRepoHash = false, targetDirectory = sys.env("VEX_OUT")).generateVerilog {
      val cfg = MuraxConfig.default.copy(coreFrequency = 27 MHz, gpioWidth = 1,
        pipelineDBus = false, onChipRamHexFile = sys.env("VEX_BOOT_HEX"))
      val plugins = cfg.cpuPlugins
      val bus = new AreaDBus
      plugins --= plugins.collect { case p: CsrPlugin => p }.toList
      val branch = new AreaBranch(debugAlignment, width)
      val src = new AreaSrc(width)
      val shift = new AreaShift
      val mul = new AreaMul(shift, dspOutputReg)
      for (i <- plugins.indices) plugins(i) = plugins(i) match {
        case _: DBusSimplePlugin => bus
        case _: IBusSimplePlugin => new AreaFetch(width, branch)
        case _: BranchPlugin => branch
        // Initialize both synchronous RF copies in the FPGA image. x0
        // stays zero across warm resets because writes to rd=0 are blocked
        // by AreaPipeline and again at the physical RF write port.
        case _: RegFilePlugin => new AreaRegFile
        case _: HazardSimplePlugin => new AreaHazard
        case _: IntAluPlugin => new AreaAlu(shift, mul)
        case _: SrcPlugin => src
        case _: LightShifterPlugin => shift
        case other => other
      }
      plugins += mul
      plugins += new AreaPipeline(bus, src, shift, mul)
      val boundsCheck = args.lift(4).getOrElse("0") match {
        case "0" => false
        case "1" => true
        case value => throw new IllegalArgumentException(s"BoundsCheck must be 0 or 1, got $value")
      }
      val soc = AreaSoC(cfg, width, args.lift(3).getOrElse("0").toInt, boundsCheck)
      soc.setDefinitionName("MuraxJtag")
      soc
    }
  }
}
