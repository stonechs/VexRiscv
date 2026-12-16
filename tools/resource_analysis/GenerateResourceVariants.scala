package vexriscv.demo

import spinal.core._
import vexriscv.plugin._

object GenerateResourceVariants {
  def main(args: Array[String]): Unit = {
    require(args.length == 1, "Pass the analysis output directory")
    for (variant <- Seq("baseline", "rv32e", "no_shift", "barrel", "bypass", "early_branch")) {
      val config = (if (variant == "bypass") MuraxConfig.fast else MuraxConfig.default).copy(
        coreFrequency = 27 MHz,
        onChipRamHexFile = "src/main/ressource/hex/muraxDemo.hex"
      )
      // Do not write cpu0.yaml into the upstream checkout during analysis.
      config.cpuPlugins --= config.cpuPlugins.collect { case p: YamlPlugin => p }
      variant match {
        case "rv32e" =>
          config.cpuPlugins(config.cpuPlugins.indexWhere(_.isInstanceOf[RegFilePlugin])) =
            new RegFilePlugin(regFileReadyKind = vexriscv.plugin.SYNC, zeroBoot = false, rv32e = true)
        case "no_shift" =>
          config.cpuPlugins --= config.cpuPlugins.collect { case p: LightShifterPlugin => p }
        case "barrel" =>
          config.cpuPlugins(config.cpuPlugins.indexWhere(_.isInstanceOf[LightShifterPlugin])) =
            new FullBarrelShifterPlugin()
        case "early_branch" =>
          config.cpuPlugins(config.cpuPlugins.indexWhere(_.isInstanceOf[BranchPlugin])) =
            new BranchPlugin(earlyBranch = true, catchAddressMisaligned = false)
        case _ =>
      }
      SpinalConfig(targetDirectory = s"${args(0)}/$variant/generated").generateVerilog(Murax(config))
    }
  }
}
