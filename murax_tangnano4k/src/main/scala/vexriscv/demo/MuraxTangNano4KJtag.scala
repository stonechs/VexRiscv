package vexriscv.demo

import spinal.core._

object MuraxTangNano4KJtag {
  def main(args: Array[String]): Unit = {
    require(args.length == 1, "Pass the generated RTL directory")
    SpinalConfig(targetDirectory = args(0)).generateVerilog(MuraxJtag(MuraxConfig.default.copy(
      coreFrequency = 27 MHz,
      onChipRamHexFile = "src/main/ressource/hex/muraxDemo.hex"
    )))
  }
}
