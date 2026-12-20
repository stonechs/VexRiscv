// Adapted from HazardSimplePlugin. Respect result readiness even when MEM is the last stage.
package vexriscv.plugin

import vexriscv._
import spinal.core._
import spinal.lib._

object HarvardRawRegFile {
  object RS1_RAW extends Stageable(Bits(32 bits))
  object RS2_RAW extends Stageable(Bits(32 bits))
  object LOAD_FORMATTED extends Stageable(Bits(32 bits))
}

class HarvardSelectiveBypass extends HazardSimplePlugin(
  bypassExecute = true, bypassMemory = true, bypassWriteBack = true,
  bypassWriteBackBuffer = true, pessimisticUseSrc = false,
  pessimisticWriteRegFile = false, pessimisticAddressMatch = false
) {
  import Riscv._
  override def build(pipeline: VexRiscv): Unit = {
    val bypassStudy = sys.env.getOrElse("VEX_BYPASS_STUDY", "full")
    require(Set("full", "none", "wb", "load", "alu").contains(bypassStudy))
    val experimentBypass = sys.env.getOrElse("VEX_EXPERIMENT_BYPASS", "none")
    require(Set("none", "shift", "load", "both").contains(experimentBypass))
    val shiftForward = Set("shift", "both").contains(experimentBypass)
    val loadForward = Set("load", "both").contains(experimentBypass)
    val loadPath = sys.env.getOrElse("VEX_EXPERIMENT_LOAD_PATH", "legacy")
    require(Set("legacy", "formatted").contains(loadPath))
    val bypassExecute = bypassStudy == "full"
    val bypassMemory = Set("full", "load", "alu").contains(bypassStudy)
    val bypassWriteBack = bypassStudy == "full"
    val bypassWriteBackBuffer = bypassStudy != "none"
    val pessimisticUseSrc = false
    val pessimisticWriteRegFile = false
    val pessimisticAddressMatch = false
    import pipeline._
    import pipeline.config._

    pipeline plug new Area {
      val src0Hazard = False
      val src1Hazard = False

      val readStage = service(classOf[RegFileService]).readStage()
      val earlyRs1 = sys.env.getOrElse("VEX_EARLY_RS1", "0") == "1"
      val earlyMemMatch = Bool()
      val earlyWbMatch = Bool()
      if (earlyRs1) {
        require(readStage == execute && withMemoryStage && !withWriteBackStage)
        val decRs = decode.input(INSTRUCTION)(rs1Range)
        val exeRs = execute.input(INSTRUCTION)(rs1Range)
        val exeRd = execute.input(INSTRUCTION)(rdRange)
        val memRd = memory.input(INSTRUCTION)(rdRange)
        val nextMemMatch = Mux(decode.arbitration.isFiring,
          Mux(execute.arbitration.isFiring, decRs === exeRd, decRs === memRd),
          exeRs === memRd)
        val nextWbMatch = Mux(decode.arbitration.isFiring, decRs === memRd, exeRs === memRd)
        // Refresh while EX is held, since the writeback buffer can still change.
        earlyMemMatch := RegNext(nextMemMatch) init(False)
        earlyWbMatch := RegNext(nextWbMatch) init(False)
      }
      val sharedMemStudy = sys.env.getOrElse("VEX_CPU_STUDY", "none") == "bypass"
      val maskStudy = sys.env.getOrElse("VEX_RESOURCE_STUDY", "none").split(",").contains("bypass")
      val selectStudy = sys.env.getOrElse("VEX_LOAD_SELECT_STUDY", "legacy")
      require(Set("legacy", "finalmux", "onehot", "fullfinal").contains(selectStudy))
      if (selectStudy != "legacy") {
        require(withMemoryStage && !withWriteBackStage && readStage == execute)
        require(if (selectStudy == "fullfinal") sys.env.getOrElse("VEX_LOAD_BYPASS_STUDY", "none") == "none"
          else Set("lwonly", "both").contains(sys.env.getOrElse("VEX_LOAD_BYPASS_STUDY", "none")))
      }
      val dbus = pipeline.plugins.collectFirst { case p: DBusSimplePlugin => p }.get
      val simpleReady = Set("ready", "combo").contains(sys.env.getOrElse("VEX_TIMING_STUDY", "none"))
      def loadCanForward: Bool = if (simpleReady) {
        memory.arbitration.isValid && dbus.dBus.rsp.ready && !memory.arbitration.isFlushed
      } else memory.arbitration.isFiring

      def trackHazardWithStage(stage: Stage, bypassable: Boolean, runtimeBypassable: Stageable[Bool]): Unit = {
        val baseBypassable = if (runtimeBypassable != null) stage.input(runtimeBypassable) else True
        val insn = stage.input(INSTRUCTION)
        val registerAlu = insn(6 downto 0) === B(0x33, 7 bits) && insn(31 downto 25) =/= B(1, 7 bits)
        val simpleAlu = ((insn(6 downto 0) === B(0x13, 7 bits) || registerAlu) &&
          insn(14 downto 12) =/= B(1, 3 bits) && insn(14 downto 12) =/= B(5, 3 bits)) ||
          insn(6 downto 0) === B(0x37, 7 bits) || insn(6 downto 0) === B(0x17, 7 bits)
        def shiftResult = ((insn(6 downto 0) === B(0x13, 7 bits)) || registerAlu) &&
          (insn(14 downto 12) === B(1, 3 bits) || insn(14 downto 12) === B(5, 3 bits))
        val memoryAlu = withMemoryStage && stage == memory
        // The last stage may forward a load only when its response can retire.
        val study = sys.env.getOrElse("VEX_LOAD_BYPASS_STUDY", "none")
        require(Set("none", "branchguard", "lwonly", "both").contains(study))
        val consumerOpcode = readStage.input(INSTRUCTION)(6 downto 0)
        val branchConsumer = consumerOpcode === B(0x63, 7 bits) || consumerOpcode === B(0x67, 7 bits)
        val loadTypeAllowed = if (study == "lwonly" || study == "both")
          insn(14 downto 12) === B(2, 3 bits) else True
        val consumerAllowed = if (study == "branchguard" || study == "both") !branchConsumer else True
        val fastLoad = if (memoryAlu && (loadForward || Set("full", "load").contains(bypassStudy))) {
          insn(6 downto 0) === B(0x03, 7 bits) && loadCanForward && loadTypeAllowed && consumerAllowed
        } else False
        val normalBypassable = if (!memoryAlu) baseBypassable
          else if (shiftForward) baseBypassable && (simpleAlu && Bool(Set("full", "alu").contains(bypassStudy)) || shiftResult)
          else baseBypassable && simpleAlu && Bool(Set("full", "alu").contains(bypassStudy))
        val runtimeBypassableValue = normalBypassable || fastLoad
        // Use the registered execute result. The MEM output also contains
        // the load-response mux, which would retain a RAM-to-EX path.
        val bypassData = if (memoryAlu) stage.input(REGFILE_WRITE_DATA) else stage.output(REGFILE_WRITE_DATA)
        val addr0Match = if (pessimisticAddressMatch) True
          else if (earlyRs1 && memoryAlu) earlyMemMatch
          else stage.input(INSTRUCTION)(rdRange) === readStage.input(INSTRUCTION)(rs1Range)
        val addr1Match = if (pessimisticAddressMatch) True else stage.input(INSTRUCTION)(rdRange) === readStage.input(INSTRUCTION)(rs2Range)
        when(stage.arbitration.isValid && stage.input(REGFILE_WRITE_VALID)) {
          if (bypassable) {
            if (!maskStudy && !(sharedMemStudy && memoryAlu) && (selectStudy != "onehot" || !memoryAlu)) when(normalBypassable) {
              when(addr0Match) {
                readStage.input(RS1) := bypassData
              }
              when(addr1Match) {
                readStage.input(RS2) := bypassData
              }
            }
            // Load data is formatted at the MEM output, after the bus response.
            if (!maskStudy && (selectStudy == "legacy" || !memoryAlu) && !(loadPath == "formatted" && memoryAlu)) when(fastLoad) {
              when(addr0Match) { readStage.input(RS1) := stage.output(REGFILE_WRITE_DATA) }
              when(addr1Match) { readStage.input(RS2) := stage.output(REGFILE_WRITE_DATA) }
            }
          }
        }
        when(stage.arbitration.isValid && (if (pessimisticWriteRegFile) True else stage.input(REGFILE_WRITE_VALID))) {
          when((Bool(!bypassable) || !runtimeBypassableValue)) {
            when(addr0Match) {
              src0Hazard := True
            }
            when(addr1Match) {
              src1Hazard := True
            }
          }
        }
      }


      val writeBackWrites = Flow(cloneable(new Bundle {
        val address = Bits(5 bits)
        val data = Bits(32 bits)
      }))
      writeBackWrites.valid := stages.last.output(REGFILE_WRITE_VALID) && stages.last.arbitration.isFiring
      writeBackWrites.address := stages.last.output(INSTRUCTION)(rdRange)
      writeBackWrites.data := stages.last.output(REGFILE_WRITE_DATA)
      val writeBackBuffer = writeBackWrites.stage()

      val addr0Match = if (pessimisticAddressMatch) True
        else if (earlyRs1) earlyWbMatch
        else writeBackBuffer.address === readStage.input(INSTRUCTION)(rs1Range)
      val addr1Match = if (pessimisticAddressMatch) True else writeBackBuffer.address === readStage.input(INSTRUCTION)(rs2Range)
      when(writeBackBuffer.valid) {
        if (bypassWriteBackBuffer && selectStudy != "onehot" && !maskStudy) {
          when(addr0Match) {
            readStage.input(RS1) := writeBackBuffer.data
          }
          when(addr1Match) {
            readStage.input(RS2) := writeBackBuffer.data
          }
        } else if (!bypassWriteBackBuffer) {
          when(addr0Match) {
            src0Hazard := True
          }
          when(addr1Match) {
            src1Hazard := True
          }
        }
      }

      if (withWriteBackStage) trackHazardWithStage(writeBack, bypassWriteBack, null)
      if (withMemoryStage) trackHazardWithStage(memory, bypassMemory, BYPASSABLE_MEMORY_STAGE)
      if (readStage != execute) trackHazardWithStage(execute, bypassExecute, if (stages.last == execute) null else BYPASSABLE_EXECUTE_STAGE)

      // A newer MEM load overrides the normal register and writeback-buffer
      // selections. Tap the formatted value before the writeback result mux.
      if (!maskStudy && !sharedMemStudy && loadPath == "formatted" && loadForward) {
        require(selectStudy == "legacy" && bypassMemory && withMemoryStage && readStage == execute)
        val insn = memory.input(INSTRUCTION)
        val study = sys.env.getOrElse("VEX_LOAD_BYPASS_STUDY", "none")
        val typeAllowed = if (study == "lwonly" || study == "both") insn(14 downto 12) === B(2, 3 bits) else True
        val consumer = readStage.input(INSTRUCTION)(6 downto 0)
        val branch = consumer === B(0x63, 7 bits) || consumer === B(0x67, 7 bits)
        val consumerAllowed = if (study == "branchguard" || study == "both") !branch else True
        val ready = memory.arbitration.isValid && memory.input(REGFILE_WRITE_VALID) &&
          insn(6 downto 0) === B(0x03, 7 bits) && loadCanForward && typeAllowed && consumerAllowed
        val loadRs1Match = if (earlyRs1) earlyMemMatch
          else insn(rdRange) === readStage.input(INSTRUCTION)(rs1Range)
        when(ready && loadRs1Match) {
          readStage.input(RS1) := memory.output(HarvardRawRegFile.LOAD_FORMATTED)
        }
        when(ready && insn(rdRange) === readStage.input(INSTRUCTION)(rs2Range)) {
          readStage.input(RS2) := memory.output(HarvardRawRegFile.LOAD_FORMATTED)
        }
      }


      if (sharedMemStudy) {
        require(withMemoryStage && !withWriteBackStage && readStage == execute && loadPath == "formatted" && loadForward && !shiftForward)
        val insn = memory.input(INSTRUCTION)
        val op = insn(6 downto 0)
        val regAlu = op === B(0x33, 7 bits) && insn(31 downto 25) =/= B(1, 7 bits)
        val simple = ((op === B(0x13, 7 bits) || regAlu) &&
          insn(14 downto 12) =/= B(1, 3 bits) && insn(14 downto 12) =/= B(5, 3 bits)) ||
          op === B(0x37, 7 bits) || op === B(0x17, 7 bits)
        val load = op === B(0x03, 7 bits) && loadCanForward
        val ready = memory.arbitration.isValid && memory.input(REGFILE_WRITE_VALID) &&
          ((simple && memory.input(BYPASSABLE_MEMORY_STAGE)) || load)
        val data = Mux(load, memory.output(HarvardRawRegFile.LOAD_FORMATTED), memory.input(REGFILE_WRITE_DATA))
        when(ready && insn(rdRange) === readStage.input(INSTRUCTION)(rs1Range)) { readStage.input(RS1) := data }
        when(ready && insn(rdRange) === readStage.input(INSTRUCTION)(rs2Range)) { readStage.input(RS2) := data }
      }

      if (maskStudy) {
        require(withMemoryStage && !withWriteBackStage && readStage == execute && loadPath == "formatted" && loadForward)
        val m = memory.input(INSTRUCTION)
        val op = m(6 downto 0)
        val regAlu = op === B(0x33, 7 bits) && m(31 downto 25) =/= B(1, 7 bits)
        val simple = ((op === B(0x13, 7 bits) || regAlu) &&
          m(14 downto 12) =/= B(1, 3 bits) && m(14 downto 12) =/= B(5, 3 bits)) ||
          op === B(0x37, 7 bits) || op === B(0x17, 7 bits)
        val memValid = memory.arbitration.isValid && memory.input(REGFILE_WRITE_VALID)
        val normal = simple && memory.input(BYPASSABLE_MEMORY_STAGE)
        val load = op === B(0x03, 7 bits) && loadCanForward
        def mask(sel: Bool, data: Bits): Bits = Mux(sel, data, B(0, 32 bits))
        def select(range: Range, raw: Bits, wbMatch: Bool): Bits = {
          val matchMem = memValid && m(rdRange) === readStage.input(INSTRUCTION)(range)
          val ld = matchMem && load
          val alu = matchMem && normal && !ld
          val wb = writeBackBuffer.valid && wbMatch && !(ld || alu)
          mask(!(ld || alu || wb), raw) | mask(wb, writeBackBuffer.data) |
            mask(alu, memory.input(REGFILE_WRITE_DATA)) |
            mask(ld, memory.output(HarvardRawRegFile.LOAD_FORMATTED))
        }
        readStage.input(RS1).allowOverride
        readStage.input(RS2).allowOverride
        readStage.input(RS1) := select(rs1Range, readStage.input(HarvardRawRegFile.RS1_RAW), addr0Match)
        readStage.input(RS2) := select(rs2Range, readStage.input(HarvardRawRegFile.RS2_RAW), addr1Match)
      }

      if (selectStudy != "legacy") {
        val m = memory.input(INSTRUCTION)
        val study = sys.env.getOrElse("VEX_LOAD_BYPASS_STUDY", "none")
        val alu = ((m(6 downto 0) === B(0x13, 7 bits) || m(6 downto 0) === B(0x33, 7 bits)) &&
          m(14 downto 12) =/= B(1, 3 bits) && m(14 downto 12) =/= B(5, 3 bits)) ||
          m(6 downto 0) === B(0x37, 7 bits) || m(6 downto 0) === B(0x17, 7 bits)
        val consumer = readStage.input(INSTRUCTION)(6 downto 0)
        val branch = consumer === B(0x63, 7 bits) || consumer === B(0x67, 7 bits)
        val loadReady = m(6 downto 0) === B(0x03, 7 bits) && m(14 downto 12) === B(2, 3 bits) &&
          loadCanForward && (if (study == "both") !branch else True)
        val memValid = memory.arbitration.isValid && memory.input(REGFILE_WRITE_VALID)
        val aluReady = alu && memory.input(BYPASSABLE_MEMORY_STAGE)
        val loadData = memory.output(dbus.MEMORY_READ_DATA)
        def memMatch(range: Range): Bool = memValid && m(rdRange) === readStage.input(INSTRUCTION)(range)
        if (selectStudy == "fullfinal") {
          val fullReady = m(6 downto 0) === B(0x03, 7 bits) && loadCanForward
          when(memMatch(rs1Range) && fullReady) { readStage.input(RS1) := memory.output(REGFILE_WRITE_DATA) }
          when(memMatch(rs2Range) && fullReady) { readStage.input(RS2) := memory.output(REGFILE_WRITE_DATA) }
        } else if (selectStudy == "finalmux") {
          // Forward the raw word directly, after the ordinary bypass selections.
          when(memMatch(rs1Range) && loadReady) { readStage.input(RS1) := loadData }
          when(memMatch(rs2Range) && loadReady) { readStage.input(RS2) := loadData }
        } else {
          // One-hot priority: the MEM producer is newer than the writeback buffer.
          val mem1 = memMatch(rs1Range) && (aluReady || loadReady)
          val mem2 = memMatch(rs2Range) && (aluReady || loadReady)
          val ld1 = mem1 && loadReady
          val ld2 = mem2 && loadReady
          val a1 = mem1 && aluReady
          val a2 = mem2 && aluReady
          val wb1 = if (bypassWriteBackBuffer) writeBackBuffer.valid && addr0Match && !mem1 else False
          val wb2 = if (bypassWriteBackBuffer) writeBackBuffer.valid && addr1Match && !mem2 else False
          def mask(sel: Bool, data: Bits): Bits = Mux(sel, data, B(0, 32 bits))
          readStage.input(RS1).allowOverride
          readStage.input(RS2).allowOverride
          readStage.input(RS1) := mask(!(mem1 || wb1), readStage.input(HarvardRawRegFile.RS1_RAW)) |
            mask(wb1, writeBackBuffer.data) | mask(a1, memory.input(REGFILE_WRITE_DATA)) | mask(ld1, loadData)
          readStage.input(RS2) := mask(!(mem2 || wb2), readStage.input(HarvardRawRegFile.RS2_RAW)) |
            mask(wb2, writeBackBuffer.data) | mask(a2, memory.input(REGFILE_WRITE_DATA)) | mask(ld2, loadData)
        }
      }

      if (!pessimisticUseSrc) {
        when(!readStage.input(RS1_USE)) {
          src0Hazard := False
        }
        when(!readStage.input(RS2_USE)) {
          src1Hazard := False
        }
      }

      when(readStage.arbitration.isValid && (src0Hazard || src1Hazard)) {
        readStage.arbitration.haltByOther := True
      }
    }
  }
}
