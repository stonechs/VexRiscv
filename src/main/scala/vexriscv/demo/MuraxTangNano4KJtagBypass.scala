package vexriscv.demo

import spinal.core._
import vexriscv.plugin.HazardSimplePlugin

object MuraxTangNano4KJtagBypass {
  def main(args: Array[String]): Unit = {
    require(args.length == 1, "Pass the generated RTL directory")
    val config = MuraxConfig.default.copy(
      coreFrequency = 27 MHz,
      onChipRamHexFile = "src/main/ressource/hex/muraxDemo.hex"
    )
    val index = config.cpuPlugins.indexWhere(_.isInstanceOf[HazardSimplePlugin])
    require(index >= 0)
    config.cpuPlugins(index) = new HazardSimplePlugin(
      bypassExecute = true, bypassMemory = true,
      bypassWriteBack = true, bypassWriteBackBuffer = true,
      pessimisticUseSrc = false, pessimisticWriteRegFile = false,
      pessimisticAddressMatch = false
    )
    SpinalConfig(targetDirectory = args(0)).generateVerilog(MuraxJtag(config))
  }
}
