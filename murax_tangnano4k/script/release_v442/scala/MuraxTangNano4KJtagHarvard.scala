package vexriscv.demo

import spinal.core._
import vexriscv.plugin._

object MuraxTangNano4KJtagHarvard {
  def main(args: Array[String]): Unit = {
    require(args.length == 1 || (args.length == 2 && Set("injector", "fork", "buffer", "decoupled", "early", "three", "three_nomb", "three_alu", "three_fast", "three_alu_fast", "three_alu_fast_addr", "three_alu_fast_sel", "three_alu_fast_both", "three_alu_fast_sel_muldiv").contains(args(1))))
    val mode = if (args.length == 2) args(1) else "default"
    val study = sys.env.getOrElse("VEX_BRANCH_STUDY", "none")
    SpinalConfig(targetDirectory = args(0)).generateVerilog {
    val config = MuraxConfig.default.copy(
      coreFrequency = 27 MHz,
      gpioWidth = if (sys.env.getOrElse("VEX_RELEASE_V423", "0") == "1") 1 else 32,
      pipelineDBus = false,
      onChipRamHexFile = if (sys.env.getOrElse("VEX_DATA_SP4K", "0") == "1") sys.env("VEX_V23_BOOT_HEX") else "src/main/ressource/hex/muraxDemo.hex"
    )
    def indexOf(matches: Any => Boolean): Int = {
      val index = config.cpuPlugins.indexWhere(matches)
      require(index >= 0)
      index
    }
    config.cpuPlugins(indexOf(_.isInstanceOf[IBusSimplePlugin])) = if (mode == "early" || study == "redirect") {
      new HarvardEarlyIBusPlugin(resetVector = 0x00000000l)
    } else new IBusSimplePlugin(
      resetVector = 0x00000000l, cmdForkOnSecondStage = mode == "fork" || mode == "decoupled",
      cmdForkPersistence = mode == "buffer" || mode == "decoupled", prediction = if (study == "static" || study == "targetstatic") STATIC else NONE, catchAccessFault = false,
      compressedGen = false, injectorStage = mode == "injector",
      pendingMax = if (sys.env.getOrElse("VEX_RELEASE_V422", "0") == "1") 2 else 7
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[BranchPlugin])) = if (study == "targetstatic") new TargetStaticBranchPlugin else if (Set("jal", "target", "jalr").contains(study)) new StudyBranchPlugin(study) else new BranchPlugin(
      earlyBranch = true, catchAddressMisaligned = false
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[SrcPlugin])) = if (mode == "three_alu_fast_addr") new FastAddressSrcPlugin(executeInsertion = true) else if (mode == "three_alu_fast_sel" || mode == "three_alu_fast_both" || mode == "three_alu_fast_sel_muldiv") new PredecodedSrcPlugin(executeInsertion = true, fastAddress = mode == "three_alu_fast_both") else new V21SrcPlugin(
      separatedAddSub = false, executeInsertion = true
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[HazardSimplePlugin])) = if (mode.startsWith("three_alu")) {
      new HarvardSelectiveBypass
    } else new HazardSimplePlugin(
      bypassExecute = true, bypassMemory = mode != "three_nomb", bypassWriteBack = true,
      bypassWriteBackBuffer = true, pessimisticUseSrc = false,
      pessimisticWriteRegFile = false, pessimisticAddressMatch = false
    )
    config.cpuPlugins(indexOf(_.isInstanceOf[RegFilePlugin])) = new RegFilePlugin(
      regFileReadyKind = vexriscv.plugin.SYNC, zeroBoot = false, readInExecute = true
    )
    if (sys.env.getOrElse("VEX_MUL_SHIFT", "0") == "1") {
      config.cpuPlugins(indexOf(_.isInstanceOf[LightShifterPlugin])) = new SharedMulShiftDecode
    } else if (sys.env.getOrElse("VEX_PIPELINED_SHIFT", "0") == "1") {
      config.cpuPlugins(indexOf(_.isInstanceOf[LightShifterPlugin])) = new PipelinedInferredShifterPlugin(coarseFirst = true)
    } else if (sys.env.getOrElse("VEX_COARSE_FINE_SHIFT", "0") == "1") {
      config.cpuPlugins(indexOf(_.isInstanceOf[LightShifterPlugin])) = new CoarseFineShifterPlugin(sys.env.getOrElse("VEX_SHIFT_STRIDE", "8").toInt)
    }
    if (mode == "three_alu_fast_sel_muldiv") {
      config.cpuPlugins += new MuraxMulPlugin
      if (sys.env.getOrElse("VEX_GROUP_STUDY", "none") == "writeback") {
        config.cpuPlugins += new GroupedMemoryWritebackPlugin
      }
    }
      val threeStage = mode.startsWith("three")
      val soc = MuraxHarvardJtag(config, twoStage = !threeStage, threeStage = threeStage, fastFetchEnable = mode.endsWith("fast") || mode == "three_alu_fast_addr" || mode == "three_alu_fast_sel" || mode == "three_alu_fast_both" || mode == "three_alu_fast_sel_muldiv")
      soc.setDefinitionName("MuraxJtag")
      soc
    }
  }
}
