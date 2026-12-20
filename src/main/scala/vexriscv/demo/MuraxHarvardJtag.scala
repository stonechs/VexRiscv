// Based on VexRiscv Murax.scala, upstream baf7dc82.
package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba3.apb._
import spinal.lib.bus.misc.SizeMapping
import spinal.lib.bus.simple.PipelinedMemoryBus
import spinal.lib.com.jtag.Jtag
import spinal.lib.com.spi.ddr.SpiXdrMaster
import spinal.lib.io.{InOutWrapper, TriStateArray}
import spinal.lib.misc.{InterruptCtrl, Prescaler, Timer}
import spinal.lib.soc.pinsec.{PinsecTimerCtrl, PinsecTimerCtrlExternal}
import vexriscv.plugin._
import vexriscv.{VexRiscv, VexRiscvConfig, plugin}
import spinal.lib.com.spi.ddr._
import spinal.lib.bus.simple._
import scala.collection.mutable.ArrayBuffer
import scala.collection.Seq
import spinal.lib.com.jtag.JtagTapInstructionCtrl

case class MuraxHarvardJtag(config : MuraxConfig, twoStage : Boolean = false, threeStage : Boolean = false, fastFetchEnable : Boolean = false) extends Component{
  import config._
  require(!(twoStage && threeStage))

  val io = new Bundle {
    //Clocks / reset
    val asyncReset = in Bool()
    val mainClk = in Bool()
    val loaderHold = in Bool()
    val loaderCyc = in Bool()
    val loaderWe = in Bool()
    val loaderAdr = in UInt(32 bits)
    val loaderDat = in Bits(32 bits)
    val loaderSel = in Bits(4 bits)
    val loaderRdt = out Bits(32 bits)
    val debugPc = out Bits(32 bits)
    val debugMailbox = out Bits(40 bits)

    //Main components IO
    val jtag = ifGen(!config.withNativeJtag) (slave(Jtag()))

    //Peripherals IO
    val gpioA = master(TriStateArray(gpioWidth bits))

    val xip = ifGen(genXip)(master(SpiXdrMaster(xipConfig.ctrl.spi)))
  }

  val jtagNative = withNativeJtag generate new ClockingArea(debugClockDomain){
    val jtagCtrl = JtagTapInstructionCtrl()
    val tap = jtagCtrl.fromXilinxBscane2(userId = 2)
  }

  val resetCtrlClockDomain = ClockDomain(
    clock = io.mainClk,
    config = ClockDomainConfig(
      resetKind = BOOT
    )
  )

  val resetCtrl = new ClockingArea(resetCtrlClockDomain) {
    val mainClkResetUnbuffered  = False

    //Implement an counter to keep the reset axiResetOrder high 64 cycles
    // Also this counter will automatically do a reset when the system boot.
    val systemClkResetCounter = Reg(UInt(6 bits)) init(0)
    when(systemClkResetCounter =/= U(systemClkResetCounter.range -> true)){
      systemClkResetCounter := systemClkResetCounter + 1
      mainClkResetUnbuffered := True
    }
    when(BufferCC(io.asyncReset)){
      systemClkResetCounter := 0
    }

    //Create all reset used later in the design
    val mainClkReset = RegNext(mainClkResetUnbuffered)
    val systemReset  = RegNext(mainClkResetUnbuffered)
  }


  val systemClockDomain = ClockDomain(
    clock = io.mainClk,
    reset = resetCtrl.systemReset,
    frequency = FixedFrequency(coreFrequency)
  )

  val debugClockDomain = ClockDomain(
    clock = io.mainClk,
    reset = resetCtrl.mainClkReset,
    frequency = FixedFrequency(coreFrequency)
  )

  val system = new ClockingArea(systemClockDomain) {
    val pipelinedMemoryBusConfig = PipelinedMemoryBusConfig(
      addressWidth = 32,
      dataWidth = 32
    )

    val bigEndianDBus = config.cpuPlugins.exists(_ match{ case plugin : DBusSimplePlugin => plugin.bigEndian case _ => false})

    require(!pipelineDBus && !pipelineMainBus && !genXip)

    val dataSp4k = sys.env.getOrElse("VEX_DATA_SP4K", "0") == "1"
    //Instanciate the CPU
    val cpu = new VexRiscv(
      config = VexRiscvConfig(
        withMemoryStage = !twoStage,
        withWriteBackStage = !twoStage && !threeStage,
        plugins = cpuPlugins += new DebugPlugin(debugClockDomain, hardwareBreakpointCount)
      )
    )

    val fastBusHits = if (sys.env.getOrElse("VEX_FAST_BUS_HITS", "0") == "1") {
      require(threeStage && dataSp4k && !genXip)
      Some(cpu.rework {
        val hits = out Bits(2 bits)
        val base = cpu.execute.input(cpu.config.RS1)
        val insn = cpu.execute.input(cpu.config.INSTRUCTION)
        hits(0) := FastBusHits.hit(base, insn, BigInt(0x80002000L), 12)
        hits(1) := FastBusHits.hit(base, insn, BigInt(0xF0000000L), 20)
        hits
      })
    } else None
    val busLoaderGuard = if (sys.env.getOrElse("VEX_BUS_LOADER_GUARD", "0") == "1") {
      require(dataSp4k)
      Some(io.loaderHold)
    } else None

    //Checkout plugins used to instanciate the CPU to connect them to the SoC
    val timerInterrupt = False
    val externalInterrupt = False
    for(plugin <- cpu.plugins) plugin match{
      case plugin : CsrPlugin        => {
        plugin.externalInterrupt := externalInterrupt
        plugin.timerInterrupt := timerInterrupt
      }
      case plugin : DebugPlugin         => plugin.debugClockDomain{
        resetCtrl.systemReset setWhen(RegNext(plugin.io.resetOut))
        if (withNativeJtag) {
          jtagNative.jtagCtrl <> plugin.io.bus.fromJtagInstructionCtrl(ClockDomain(jtagNative.tap.TCK),0)
        } else {
          io.jtag <> plugin.io.bus.fromJtag()
        }
      }
      case _ =>
    }



    val iBus = cpu.plugins.collectFirst { case p: IBusSimplePlugin => p.iBus }.get
    val dBus = cpu.plugins.collectFirst { case p: DBusSimplePlugin => p.dBus }.get
    val dataMaster = dBus.toPipelinedMemoryBus()
    dBus.rsp.error := False

    //****** MainBus slaves ********
    val mainBusMapping = ArrayBuffer[(PipelinedMemoryBus,SizeMapping)]()
    val ram = if (!dataSp4k) new MuraxPipelinedMemoryBusRam(
      onChipRamSize = onChipRamSize,
      onChipRamHexFile = onChipRamHexFile,
      pipelinedMemoryBusConfig = pipelinedMemoryBusConfig,
      bigEndian = bigEndianDBus
    ) else null
    val spRam = if (dataSp4k) new MuraxDataSp4k else null
    val ramBus = PipelinedMemoryBus(pipelinedMemoryBusConfig)
    if (dataSp4k) ramBus <> spRam.io.bus else ramBus <> ram.io.bus
    // Instruction RAM has its own synchronous port. The loader writes both
    // memories while the CPU is held in reset. CPU stores affect only data RAM.
    val instructionRam = new MuraxInstructionDualPort(onChipRamSize, onChipRamHexFile, bigEndianDBus)
    // Optional experiments keep the response latency unchanged.
    val fetchValidStudy = sys.env.getOrElse("VEX_FETCH_VALID_STUDY", "none")
    require(Set("none", "mask", "split", "retime").contains(fetchValidStudy))
    val regionBits = onChipRamSize.bitLength - 1
    if (fetchValidStudy != "none") {
      require(onChipRamSize > 0 && (onChipRamSize & (onChipRamSize - 1)) == 0)
      require(regionBits > 2 && regionBits < 22)
      require((BigInt(0x80000000L) & (onChipRamSize - 1)) == 0)
    }
    val instructionAddressValid = if (fetchValidStudy == "none") {
      iBus.cmd.pc >= U(0x80000000l, 32 bits) &&
        iBus.cmd.pc < U(0x80000000l + onChipRamSize, 32 bits) && iBus.cmd.pc(1 downto 0) === 0
    } else {
      (iBus.cmd.pc(31 downto regionBits) === U(BigInt(0x80000000L) >> regionBits, (32 - regionBits) bits)) &&
        iBus.cmd.pc(1 downto 0) === 0
    }
    val loaderAddressValid = io.loaderAdr < U(if (dataSp4k) BigInt(12288) else onChipRamSize, 32 bits) &&
      io.loaderAdr(1 downto 0) === 0
    val loaderData = if (dataSp4k) io.loaderAdr >= U(8192, 32 bits) else False
    val isolateLoader = Set("hold", "combo").contains(sys.env.getOrElse("VEX_TIMING_STUDY", "none"))
    iBus.cmd.ready := !io.loaderHold
    // Invalid fetches still return zero through instructionRspAddressValid.
    // Reading the RAM unconditionally removes the range check from its enable path.
    val fetchRamEnable = if (fastFetchEnable) iBus.cmd.fire else iBus.cmd.fire && instructionAddressValid
    instructionRam.io.cpuEnable := fetchRamEnable
    instructionRam.io.cpuAddress := iBus.cmd.pc
    instructionRam.io.loaderEnable := io.loaderHold && io.loaderCyc && loaderAddressValid && !loaderData
    instructionRam.io.loaderAddress := io.loaderAdr
    instructionRam.io.loaderSelect := io.loaderHold
    instructionRam.io.loaderData := io.loaderDat
    instructionRam.io.loaderMask := io.loaderSel
    instructionRam.io.loaderWrite := io.loaderWe
    val instructionRspValid = RegNext(iBus.cmd.fire) init(False)
    // Experimental mode removes the range check while retaining word alignment.
    val checkFetchBounds = sys.env.getOrElse("VEX_CHECK_FETCH_BOUNDS", "1") == "1"
    val instructionRspAddressValid = if (!checkFetchBounds) {
      RegNext(iBus.cmd.pc(1 downto 0) === 0) init(False)
    } else if (fetchValidStudy == "split") {
      val high = RegNext(iBus.cmd.pc(31 downto 22) === U(0x200, 10 bits)) init(False)
      val middle = RegNext(iBus.cmd.pc(21 downto regionBits) === 0) init(False)
      val aligned = RegNext(iBus.cmd.pc(1 downto 0) === 0) init(False)
      high && middle && aligned
    } else if (fetchValidStudy == "retime") {
      val high = RegNext(iBus.cmd.pc(31 downto regionBits)) init(0)
      val aligned = RegNext(iBus.cmd.pc(1 downto 0) === 0) init(False)
      (high === U(BigInt(0x80000000L) >> regionBits, (32 - regionBits) bits)) && aligned
    } else {
      RegNext(instructionAddressValid) init(False)
    }
    iBus.rsp.valid := instructionRspValid
    iBus.rsp.inst := Mux(instructionRspAddressValid, instructionRam.io.cpuData, B(0, 32 bits))
    iBus.rsp.error := !instructionRspAddressValid

    val cpuRamBus = PipelinedMemoryBus(pipelinedMemoryBusConfig)
    if (dataSp4k) mainBusMapping += cpuRamBus -> (0x80002000l, 4 kB)
    else mainBusMapping += cpuRamBus -> (0x80000000l, onChipRamSize)
    // The board wrapper holds the SoC in reset while the loader owns RAM.
    ramBus.cmd.valid := Mux(io.loaderHold, io.loaderCyc && loaderAddressValid && (if (dataSp4k) loaderData else True), cpuRamBus.cmd.valid)
    ramBus.cmd.address := Mux(io.loaderHold, io.loaderAdr, cpuRamBus.cmd.address)
    ramBus.cmd.data := Mux(io.loaderHold, io.loaderDat, cpuRamBus.cmd.data)
    ramBus.cmd.mask := Mux(io.loaderHold, io.loaderSel, cpuRamBus.cmd.mask)
    ramBus.cmd.write := Mux(io.loaderHold, io.loaderWe, cpuRamBus.cmd.write)
    cpuRamBus.cmd.ready := (if (isolateLoader) ramBus.cmd.ready else !io.loaderHold && ramBus.cmd.ready)
    cpuRamBus.rsp.valid := (if (isolateLoader) ramBus.rsp.valid else !io.loaderHold && ramBus.rsp.valid)
    cpuRamBus.rsp.data := ramBus.rsp.data
    // The CPU clock domain remains in reset during loading. The loader holds
    // its address until acknowledgement, so select the readback directly.
    io.loaderRdt := (if (dataSp4k) Mux(loaderData, ramBus.rsp.data, instructionRam.io.loaderRead) else ramBus.rsp.data)

    val apbBridge = new PipelinedMemoryBusToApbBridge(
      apb3Config = Apb3Config(
        addressWidth = 20,
        dataWidth = 32
      ),
      pipelineBridge = pipelineApbBridge,
      pipelinedMemoryBusConfig = pipelinedMemoryBusConfig
    )
    mainBusMapping += apbBridge.io.pipelinedMemoryBus -> (0xF0000000l, 1 MB)



    //******** APB peripherals *********
    val apbMapping = ArrayBuffer[(Apb3, SizeMapping)]()
    val gpioACtrl = Apb3Gpio(gpioWidth = gpioWidth, withReadSync = true)
    io.gpioA <> gpioACtrl.io.gpio
    apbMapping += gpioACtrl.io.apb -> (0x00000, 4 kB)

    val timerApb = if (sys.env.getOrElse("VEX_RELEASE_V423", "0") == "1") {
      val timer = new MuraxSingleTimer()
      timerInterrupt setWhen(timer.io.interrupt)
      timer.io.apb
    } else {
      val timer = new MuraxApb3Timer()
      timerInterrupt setWhen(timer.io.interrupt)
      timer.io.apb
    }
    apbMapping += timerApb -> (0x20000, 4 kB)

    val mailbox = new MuraxDebugMailbox
    apbMapping += mailbox.io.apb -> (0x30000, 4 kB)
    io.debugMailbox := mailbox.io.snapshot

    val xip = ifGen(genXip)(new Area{
      val ctrl = Apb3SpiXdrMasterCtrl(xipConfig)
      ctrl.io.spi <> io.xip
      externalInterrupt setWhen(ctrl.io.interrupt)
      apbMapping += ctrl.io.apb     -> (0x1F000, 4 kB)

      val accessBus = new PipelinedMemoryBus(PipelinedMemoryBusConfig(24,32))
      mainBusMapping += accessBus -> (0xE0000000l, 16 MB)

      ctrl.io.xip.fromPipelinedMemoryBus() << accessBus
      val bootloader = Apb3Rom("src/main/c/murax/xipBootloader/crt.bin")
      apbMapping += bootloader.io.apb     -> (0x1E000, 4 kB)
    })



    //******** Memory mappings *********
    val apbDecoder = Apb3Decoder(
      master = apbBridge.io.apb,
      slaves = apbMapping.toSeq
    )

    val mainBusDecoder = new Area {
      val logic = if (threeStage) {
        new HarvardMemoryDecoder(dataMaster, mainBusMapping.toSeq, fastBusHits, busLoaderGuard)
      } else {
        new MuraxPipelinedMemoryBusDecoder(
          master = dataMaster,
          specification = mainBusMapping.toSeq,
          pipelineMaster = pipelineMainBus
        )
      }
    }
  }

  val cpuDebug = system.cpu.rework {
    val pc = out Bits(32 bits)
    val valid = out Bool()
    pc := system.cpu.lastStagePc.asBits
    valid := system.cpu.lastStageIsFiring
    (pc, valid)
  }
  val debug = new ClockingArea(systemClockDomain) {
    val pc = Reg(Bits(32 bits)) init(0)
    when(cpuDebug._2) {
      pc := cpuDebug._1
    }
  }
  io.debugPc := debug.pc
}
