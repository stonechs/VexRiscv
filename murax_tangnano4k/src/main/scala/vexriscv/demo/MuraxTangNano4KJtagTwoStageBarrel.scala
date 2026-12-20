package vexriscv.demo

import spinal.core._
import vexriscv.plugin._

object MuraxTangNano4KJtagTwoStageBarrel {
  def main(args: Array[String]): Unit = {
    require(args.length == 1)
    val config = MuraxConfig.default.copy(
      coreFrequency = 27 MHz,
      onChipRamHexFile = "src/main/ressource/hex/muraxDemo.hex"
    )
    def indexOf(matches: Any => Boolean): Int = {
      val index = config.cpuPlugins.indexWhere(matches)
      require(index >= 0)
      index
    }
    config.cpuPlugins(indexOf(_.isInstanceOf[IBusSimplePlugin])) = new IBusSimplePlugin(
      resetVector = 0x80000000l, cmdForkOnSecondStage = false,
      cmdForkPersistence = false, prediction = NONE, catchAccessFault = false,
      compressedGen = false
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[BranchPlugin])) = new BranchPlugin(
      earlyBranch = true, catchAddressMisaligned = false
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[SrcPlugin])) = new SrcPlugin(
      separatedAddSub = false, executeInsertion = true
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[HazardSimplePlugin])) = new HazardSimplePlugin(
      bypassExecute = true, bypassMemory = true, bypassWriteBack = true,
      bypassWriteBackBuffer = true, pessimisticUseSrc = false,
      pessimisticWriteRegFile = false, pessimisticAddressMatch = false
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[LightShifterPlugin])) = new FullBarrelShifterPlugin(
      earlyInjection = true
    )
    SpinalConfig(targetDirectory = args(0)).generateVerilog(MuraxJtag(config, twoStage = true))
  }
}
