// Based on VexRiscv Murax.scala, upstream baf7dc82.
package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba3.apb._
import spinal.lib.bus.simple.{PipelinedMemoryBus, PipelinedMemoryBusConfig}
import spinal.lib.com.jtag.Jtag
import spinal.lib.com.spi.ddr.SpiXdrMaster
import spinal.lib.io.TriStateArray
import vexriscv.plugin._
import vexriscv.{VexRiscv, VexRiscvConfig, plugin}

// Fixed Harvard board configuration, derived from the V4.5.1 SoC.
case class AreaSoC(config: MuraxConfig, pcWidth: Int, checkBounds: Boolean = true, checkLoaderAlignment: Boolean = true,
                   decodeDataAddress: Boolean = true, fixedDataTarget: String = "RAM",
                   checkArithmeticOverflow: Boolean = false) extends Component {
  import config._
  require(Set("RAM", "GPIO", "TIMER").contains(fixedDataTarget))
  require(!genXip && !withNativeJtag && onChipRamSize == 8192 && gpioWidth == 1)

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
    // Optional diagnostic pulse. RV32 arithmetic still wraps normally.
    val arithmeticOverflow = if (checkArithmeticOverflow) out Bool() else null

    //Main components IO
    val jtag = ifGen(!config.withNativeJtag) (slave(Jtag()))

    //Peripherals IO
    val gpioA = master(TriStateArray(gpioWidth bits))

    val xip = ifGen(genXip)(master(SpiXdrMaster(xipConfig.ctrl.spi)))
  }

  val resetCtrlClockDomain = ClockDomain(
    clock = io.mainClk,
    config = ClockDomainConfig(
      resetKind = BOOT
    )
  )

  val resetCtrl = new ClockingArea(resetCtrlClockDomain) {
    val mainClkResetUnbuffered = Bool()

    // The feedback shift register cycles through the 63 nonzero states from 1.
    // Suppress the feedback at 0x20 so it enters zero and stays there.
    // Reset is asserted for the same 63 advances as the binary counter.
    val delay = Reg(Bits(6 bits)) init(1)
    val active = delay(4 downto 0).orR
    val feedback = (delay(5) ^ delay(4)) && active
    delay := delay(4 downto 0) ## feedback
    mainClkResetUnbuffered := delay.orR
    when(BufferCC(io.asyncReset)) { delay := 1 }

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

    val cpu = new VexRiscv(VexRiscvConfig(
      withMemoryStage = true, withWriteBackStage = false,
      plugins = cpuPlugins += new DebugPlugin(debugClockDomain, hardwareBreakpointCount)))

    // Connect interrupts and debug in their respective clock domains.
    val timerInterrupt = False
    val externalInterrupt = False
    for(plugin <- cpu.plugins) plugin match{
      case plugin : CsrPlugin        => {
        plugin.externalInterrupt := externalInterrupt
        plugin.timerInterrupt := timerInterrupt
      }
      case plugin : DebugPlugin         => plugin.debugClockDomain{
        resetCtrl.systemReset setWhen(RegNext(plugin.io.resetOut))
        io.jtag <> plugin.io.bus.fromJtag()
      }
      case _ =>
    }

    val iBus = cpu.plugins.collectFirst { case p: IBusSimplePlugin => p.iBus }.get
    val dBus = cpu.plugins.collectFirst { case p: DBusSimplePlugin => p.dBus }.get
    val dataMaster = dBus.toPipelinedMemoryBus()
    dBus.rsp.error := False

    //****** MainBus slaves ********
    val spRam = new MuraxDataSp4k
    val ramBus = PipelinedMemoryBus(pipelinedMemoryBusConfig)
    ramBus <> spRam.io.bus
    // Instruction RAM has its own synchronous port. The loader writes both
    // memories while the CPU is held in reset. CPU stores affect only data RAM.
    val instructionRam = new MuraxInstructionDualPort(onChipRamSize, onChipRamHexFile, bigEndianDBus)
    // Alignment remains part of the word-loader protocol.
    val loaderAligned = if (checkLoaderAlignment) io.loaderAdr(1 downto 0) === 0 else True
    val loaderAddressValid = if (checkBounds) loaderAligned && io.loaderAdr < U(12288, 32 bits)
                             else loaderAligned
    val loaderData = if (checkBounds) io.loaderAdr >= U(8192, 32 bits) else io.loaderAdr(13)
    iBus.cmd.ready := !io.loaderHold
    val fetchRamEnable = iBus.cmd.fire
    instructionRam.io.cpuEnable := fetchRamEnable
    instructionRam.io.cpuAddress := iBus.cmd.pc
    instructionRam.io.loaderEnable := io.loaderHold && io.loaderCyc && loaderAddressValid && !loaderData
    instructionRam.io.loaderAddress := io.loaderAdr
    instructionRam.io.loaderSelect := io.loaderHold
    instructionRam.io.loaderData := io.loaderDat
    instructionRam.io.loaderWrite := io.loaderWe
    val instructionRspValid = RegNext(iBus.cmd.fire) init(False)
    iBus.rsp.valid := instructionRspValid
    // The fetch unit clips every redirect, including traps, to pcWidth.
    // At most 13 bits address only the 8 KiB IRAM. Its output is ignored
    // until the first accepted request and held across Decode stalls.
    if (!checkBounds || pcWidth <= 13) {
      iBus.rsp.inst := instructionRam.io.cpuData
      iBus.rsp.error := False
    } else {
      val inRange = (iBus.cmd.pc & U(0x80002000L, 32 bits)) === 0
      val validAddress = RegNextWhen(inRange, fetchRamEnable) init(False)
      iBus.rsp.inst := Mux(validAddress, instructionRam.io.cpuData, B(0, 32 bits))
      iBus.rsp.error := !validAddress
    }

    val cpuRamBus = PipelinedMemoryBus(pipelinedMemoryBusConfig)
    // The board wrapper holds the SoC in reset while the loader owns RAM.
    ramBus.cmd.valid := Mux(io.loaderHold, io.loaderCyc && loaderAddressValid && loaderData, cpuRamBus.cmd.valid)
    ramBus.cmd.address := Mux(io.loaderHold, io.loaderAdr, cpuRamBus.cmd.address)
    // The forwarded low byte and replicated upper lanes already have LUT
    // drivers. Reuse their local muxes for loader writes while CPU is held.
    for (i <- 0 until 32)
      ramBus.cmd.data(i) := Cells.wide(cpuRamBus.cmd.data(i), io.loaderDat(i), io.loaderHold)
    ramBus.cmd.mask := Mux(io.loaderHold, io.loaderSel, cpuRamBus.cmd.mask)
    ramBus.cmd.write := Mux(io.loaderHold, io.loaderWe, cpuRamBus.cmd.write)
    cpuRamBus.cmd.ready := !io.loaderHold && ramBus.cmd.ready
    cpuRamBus.rsp.valid := !io.loaderHold && ramBus.rsp.valid
    cpuRamBus.rsp.data := ramBus.rsp.data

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
    // Fixed-target mode supplies the device ID at elaboration time.
    val bridgeDevice = if (decodeDataAddress) apbCmdBus.cmd.address(30 downto 28).asBits
                       else B(if (fixedDataTarget == "GPIO") 7 else if (fixedDataTarget == "TIMER") 6 else 0, 3 bits)
    bridgeCmd.address := (B(0, 24 bits) ## bridgeDevice ##
      apbCmdBus.cmd.address(4 downto 2).asBits ## B(0, 2 bits)).asUInt
    apbCmdBus.rsp.valid := apbBridge.io.pipelinedMemoryBus.rsp.valid
    // Only device ID and register index participate in APB decoding.
    val gpioACtrl = Apb3Gpio(gpioWidth = gpioWidth, withReadSync = true)
    io.gpioA <> gpioACtrl.io.gpio
    val timer = new MuraxCompactTimer
    io.debugMailbox := 0
    val apb = apbBridge.io.apb
    val deviceId = apb.PADDR(7 downto 5)
    val regIndex = apb.PADDR(4 downto 2)
    val gpioSel = apb.PSEL(0) && deviceId === 7 && regIndex <= 2
    val timerSel = apb.PSEL(0) && deviceId === 6 && (regIndex === 0 || regIndex === 6)
    def connectPeripheral(port: Apb3, selected: Bool): Unit = {
      port.PADDR := (apb.PADDR(4 downto 0) & U(0x1c, 5 bits)).resized
      port.PSEL(0) := selected
      port.PENABLE := apb.PENABLE
      port.PWRITE := apb.PWRITE
      port.PWDATA := apb.PWDATA
    }
    connectPeripheral(gpioACtrl.io.apb, gpioSel)
    connectPeripheral(timer.io.apb, timerSel)
    // The fixed-latency bridge still controls setup, access and response.
    // Keep the GPIO sample and the counter read enable across the edge.
    // Read the live timer in the response cycle, one tick after APB access.
    // A following command cannot change the source of this response.
    apb.PRDATA := Mux(timerSel, timer.io.apb.PRDATA,
      Mux(gpioSel, gpioACtrl.io.apb.PRDATA, B(0, 32 bits)))
    // This tag is consumed only on a valid APB response. Avoid decoding
    // PSEL and the timer control register again in the counter read path.
    val cycles = RegNext(deviceId === 6 && regIndex === 6)
    val gpio = RegNext(gpioSel && gpioACtrl.io.apb.PRDATA(0))
    apbCmdBus.rsp.data := Mux(cycles, timer.io.cycleCount, B(0, 32 bits)) |
      gpio.asBits.resize(32)
    apb.PREADY := Mux(gpioSel, gpioACtrl.io.apb.PREADY, Mux(timerSel, timer.io.apb.PREADY, True))
    apb.PSLVERROR := (gpioSel && gpioACtrl.io.apb.PSLVERROR) ||
      (timerSel && timer.io.apb.PSLVERROR) || (apb.PSEL(0) && !(gpioSel || timerSel))

    val address = dataMaster.cmd.address
    val maskedHits = Bits(2 bits)
    if (decodeDataAddress) {
      maskedHits(0) := (address & U(0x80003000L, 32 bits)) === U(0x2000, 32 bits)
      maskedHits(1) := address(31) && address(30) && (address(29) || address(28))
    } else {
      // All addresses go to one slave. The slave still uses its local address.
      maskedHits(0) := Bool(fixedDataTarget == "RAM")
      maskedHits(1) := Bool(fixedDataTarget != "RAM")
    }

    // The selected slave returns its read one clock after acceptance.
    // The APB bridge holds the request until its access phase. Unmapped
    // reads retain the same RAM output as the previous decoder.
    cpuRamBus.cmd.payload := dataMaster.cmd.payload
    apbCmdBus.cmd.payload := dataMaster.cmd.payload
    // RAM, unmapped reads and the APB access phase all return one cycle
    // after acceptance. A stalled APB setup or a loader transfer cannot fire.
    val readPending = RegNext(dataMaster.cmd.fire && !dataMaster.cmd.write) init(False)
    dataMaster.cmd.ready := !io.loaderHold && (!maskedHits(1) || apbCmdBus.cmd.ready)
    cpuRamBus.cmd.valid := dataMaster.cmd.valid && maskedHits(0) && !io.loaderHold
    apbCmdBus.cmd.valid := dataMaster.cmd.valid && maskedHits(1) && !io.loaderHold
    dataMaster.rsp.valid := readPending
    // Bits 31:1 have two possible nonzero sources. LUT4 0xf444 implements
    // (!apbValid & ramBit) | (tickRead & counterBit). Other APB reads return
    // zero here. Bit 0 also carries the GPIO sample, so keep its full mux.
    val ramRead = !apbCmdBus.rsp.valid
    val tickRead = cycles && !ramRead
    val readWord = Bits(32 bits)
    readWord(0) := Mux(ramRead, cpuRamBus.rsp.data(0), apbCmdBus.rsp.data(0))
    for (i <- 1 until 32)
      readWord(i) := Cells.lut(0xf444, !ramRead, cpuRamBus.rsp.data(i), tickRead, timer.io.cycleCount(i))
    dataMaster.rsp.data := readWord
    // The APB response is RegNext(readFire). With loaderHold asserted,
    // no APB command fires, so the first synchronous loader read already
    // sees RAM even if an APB response was valid before the read edge.
    // Reuse the read LUTs as the data inputs of the dedicated bank muxes.
    io.loaderRdt(0) := Mux(loaderData, readWord(0), instructionRam.io.loaderRead(0))
    for (i <- 1 until 32)
      io.loaderRdt(i) := Cells.wide(instructionRam.io.loaderRead(i), readWord(i), loaderData)
  }

  val cpuDebugPc = system.cpu.rework {
    val pc = out Bits(16 bits)
    pc := system.cpu.lastStagePc.asBits(15 downto 0)
    pc
  }
  if (checkArithmeticOverflow) {
    // Observe signed ADD/ADDI/SUB only. The result and exception behavior
    // remain unchanged. Qualify with firing to avoid pulses on stalled EX.
    val overflow = system.cpu.rework {
      import system.cpu._
      import system.cpu.config._
      val flag = out Bool()
      val inst = execute.input(INSTRUCTION)
      val opcode = inst(6 downto 0)
      val funct3 = inst(14 downto 12)
      val funct7 = inst(31 downto 25)
      val addi = opcode === B(0x13, 7 bits) && funct3 === 0
      val addSub = opcode === B(0x33, 7 bits) && funct3 === 0 &&
        (funct7 === 0 || funct7 === 0x20)
      val a = execute.input(SRC1)(31)
      val b = execute.input(SRC2)(31)
      val result = execute.input(SRC_ADD_SUB)(31)
      val sub = execute.input(SRC_USE_SUB_LESS)
      flag := execute.arbitration.isFiring && (addi || addSub) &&
        (a ^ result) && Mux(sub, a ^ b, !(a ^ b))
      flag
    }
    io.arithmeticOverflow := overflow
  }
  io.debugPc := B(0, 16 bits) ## cpuDebugPc
}
