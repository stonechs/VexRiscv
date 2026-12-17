package vexriscv.demo

import spinal.core._
import vexriscv.plugin._

object MuraxTangNano4KJtagHarvard {
  def main(args: Array[String]): Unit = {
    require(args.length == 1)
    val config = MuraxConfig.default.copy(
      coreFrequency = 27 MHz,
      pipelineDBus = false,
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
      compressedGen = false, injectorStage = false
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[BranchPlugin])) = new BranchPlugin(
      earlyBranch = true, catchAddressMisaligned = false
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[SrcPlugin])) = new V21SrcPlugin(
      separatedAddSub = false, executeInsertion = true
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[HazardSimplePlugin])) = new HazardSimplePlugin(
      bypassExecute = true, bypassMemory = true, bypassWriteBack = true,
      bypassWriteBackBuffer = true, pessimisticUseSrc = false,
      pessimisticWriteRegFile = false, pessimisticAddressMatch = false
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[RegFilePlugin])) = new RegFilePlugin(
      regFileReadyKind = vexriscv.plugin.SYNC, zeroBoot = false, readInExecute = true
    )
    SpinalConfig(targetDirectory = args(0)).generateVerilog {
      val soc = MuraxHarvardJtag(config, twoStage = true)
      soc.setDefinitionName("MuraxJtag")
      soc
    }
  }
}
