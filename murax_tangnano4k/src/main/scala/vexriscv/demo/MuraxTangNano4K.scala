package vexriscv.demo

import spinal.core._

object MuraxTangNano4K {
  def main(args: Array[String]): Unit = {
    require(args.nonEmpty, "Pass the generated RTL output directory as the first argument")

    val config = MuraxConfig.default.copy(
      coreFrequency = 27 MHz,
      onChipRamHexFile = "src/main/ressource/hex/muraxDemo.hex"
    )

    SpinalConfig(targetDirectory = args(0)).generateVerilog(Murax(config))
  }
}
