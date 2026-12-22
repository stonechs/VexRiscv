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

    val fastBusHits = None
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
    // Mask unused address bits. RAM aliases within the low half of the map.
    val instructionAddressValid = (iBus.cmd.pc & U(0x80002000L, 32 bits)) === 0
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
    instructionRam.io.loaderWrite := io.loaderWe
    val instructionRspValid = RegNext(iBus.cmd.fire) init(False)
    // Experimental mode removes the range check while retaining word alignment.
    val checkFetchBounds = sys.env.getOrElse("VEX_CHECK_FETCH_BOUNDS", "1") == "1"
    val instructionRspAddressValid = RegNext(instructionAddressValid) init(False)
    iBus.rsp.valid := instructionRspValid
    iBus.rsp.inst := Mux(instructionRspAddressValid, instructionRam.io.cpuData, B(0, 32 bits))
    iBus.rsp.error := !instructionRspAddressValid

    val cpuRamBus = PipelinedMemoryBus(pipelinedMemoryBusConfig)
    if (dataSp4k) mainBusMapping += cpuRamBus -> (0x00002000l, 4 kB)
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

    val apbBridge = new DirectApbBridge
    // Pack device and register indices into the address carried through every
    // bridge pipeline stage. The explicit masked hits select D/E/F windows.
    val apbCmdBus = PipelinedMemoryBus(pipelinedMemoryBusConfig)
    val bridgeCmd = apbBridge.io.pipelinedMemoryBus.cmd
    bridgeCmd.valid := apbCmdBus.cmd.valid
    apbCmdBus.cmd.ready := bridgeCmd.ready
    bridgeCmd.write := apbCmdBus.cmd.write
    bridgeCmd.data := apbCmdBus.cmd.data
    bridgeCmd.mask := apbCmdBus.cmd.mask
    bridgeCmd.address := (B(0, 24 bits) ## apbCmdBus.cmd.address(30 downto 28).asBits ##
      apbCmdBus.cmd.address(4 downto 2).asBits ## B(0, 2 bits)).asUInt
    apbCmdBus.rsp.valid := apbBridge.io.pipelinedMemoryBus.rsp.valid
    apbCmdBus.rsp.data := apbBridge.io.pipelinedMemoryBus.rsp.data
    mainBusMapping += apbCmdBus -> (0xC0000000l, 1024 MB)



    // Only device ID and register index participate in APB decoding.
    require(!genXip && dataSp4k)
    val gpioACtrl = Apb3Gpio(gpioWidth = gpioWidth, withReadSync = true)
    io.gpioA <> gpioACtrl.io.gpio
    val useTimerCount = sys.env.get("VEX_RELEASE_V46").contains("1")
    val timer = new MuraxCompactTimer(withBenchmarkCount = useTimerCount)
    timerInterrupt setWhen(timer.io.interrupt)
    val mailbox = if (!useTimerCount) Some(new MuraxDebugMailbox()) else None
    io.debugMailbox := (if (useTimerCount) B(0, 40 bits) else mailbox.get.io.snapshot)
    val apb = apbBridge.io.apb
    val deviceId = apb.PADDR(7 downto 5)
    val regIndex = apb.PADDR(4 downto 2)
    val gpioSel = apb.PSEL(0) && deviceId === 7 && regIndex <= 2
    val timerSel = apb.PSEL(0) && deviceId === 6 && regIndex <= (if (useTimerCount) 6 else 5)
    val mailboxSel = if (useTimerCount) False else apb.PSEL(0) && deviceId === 5 && regIndex <= 2
    def connectPeripheral(port: Apb3, selected: Bool): Unit = {
      port.PADDR := (apb.PADDR(4 downto 0) & U(0x1c, 5 bits)).resized
      port.PSEL(0) := selected
      port.PENABLE := apb.PENABLE
      port.PWRITE := apb.PWRITE
      port.PWDATA := apb.PWDATA
    }
    connectPeripheral(gpioACtrl.io.apb, gpioSel)
    connectPeripheral(timer.io.apb, timerSel)
    if (!useTimerCount) connectPeripheral(mailbox.get.io.apb, mailboxSel)
    val mailboxData = if (useTimerCount) B(0, 32 bits) else mailbox.get.io.apb.PRDATA
    val mailboxReady = if (useTimerCount) True else mailbox.get.io.apb.PREADY
    val mailboxError = if (useTimerCount) False else mailbox.get.io.apb.PSLVERROR
    apb.PRDATA := Mux(gpioSel, gpioACtrl.io.apb.PRDATA, B(0, 32 bits)) |
      Mux(timerSel, timer.io.apb.PRDATA, B(0, 32 bits)) |
      Mux(mailboxSel, mailboxData, B(0, 32 bits))
    apb.PREADY := Mux(gpioSel, gpioACtrl.io.apb.PREADY,
      Mux(timerSel, timer.io.apb.PREADY, Mux(mailboxSel, mailboxReady, True)))
    apb.PSLVERROR := (gpioSel && gpioACtrl.io.apb.PSLVERROR) ||
      (timerSel && timer.io.apb.PSLVERROR) || (mailboxSel && mailboxError) ||
      (apb.PSEL(0) && !(gpioSel || timerSel || mailboxSel))

    val address = dataMaster.cmd.address
    val maskedHits = Bits(2 bits)
    maskedHits(0) := (address & U(0x80003000L, 32 bits)) === U(0x2000, 32 bits)
    maskedHits(1) := address(31) && address(30) && (address(29) || address(28))

    val mainBusDecoder = new Area {
      val logic = if (threeStage) {
        new HarvardMemoryDecoder(dataMaster, mainBusMapping.toSeq, Some(maskedHits), busLoaderGuard)
      } else {
        new MuraxPipelinedMemoryBusDecoder(
          master = dataMaster,
          specification = mainBusMapping.toSeq,
          pipelineMaster = pipelineMainBus
        )
      }
    }
  }

  val cpuDebugPc = system.cpu.rework {
    val pc = out Bits(16 bits)
    pc := system.cpu.lastStagePc.asBits(15 downto 0)
    pc
  }
  io.debugPc := B(0, 16 bits) ## cpuDebugPc
}
