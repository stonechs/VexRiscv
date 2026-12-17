// Adapted from HazardSimplePlugin. Respect result readiness even when MEM is the last stage.
package vexriscv.plugin

import vexriscv._
import spinal.core._
import spinal.lib._

class HarvardSelectiveBypass extends HazardSimplePlugin(
  bypassExecute = true, bypassMemory = true, bypassWriteBack = true,
  bypassWriteBackBuffer = true, pessimisticUseSrc = false,
  pessimisticWriteRegFile = false, pessimisticAddressMatch = false
) {
  import Riscv._
  override def build(pipeline: VexRiscv): Unit = {
    val bypassExecute = true
    val bypassMemory = true
    val bypassWriteBack = true
    val bypassWriteBackBuffer = true
    val pessimisticUseSrc = false
    val pessimisticWriteRegFile = false
    val pessimisticAddressMatch = false
    import pipeline._
    import pipeline.config._

    pipeline plug new Area {
      val src0Hazard = False
      val src1Hazard = False

      val readStage = service(classOf[RegFileService]).readStage()

      def trackHazardWithStage(stage: Stage, bypassable: Boolean, runtimeBypassable: Stageable[Bool]): Unit = {
        val baseBypassable = if (runtimeBypassable != null) stage.input(runtimeBypassable) else True
        val insn = stage.input(INSTRUCTION)
        val simpleAlu = ((insn(6 downto 0) === B(0x13, 7 bits) || insn(6 downto 0) === B(0x33, 7 bits)) &&
          insn(14 downto 12) =/= B(1, 3 bits) && insn(14 downto 12) =/= B(5, 3 bits)) ||
          insn(6 downto 0) === B(0x37, 7 bits) || insn(6 downto 0) === B(0x17, 7 bits)
        val memoryAlu = withMemoryStage && stage == memory
        // The last stage may forward a load only when its response can retire.
        val study = sys.env.getOrElse("VEX_LOAD_BYPASS_STUDY", "none")
        require(Set("none", "branchguard", "lwonly", "both").contains(study))
        val consumerOpcode = readStage.input(INSTRUCTION)(6 downto 0)
        val branchConsumer = consumerOpcode === B(0x63, 7 bits) || consumerOpcode === B(0x67, 7 bits)
        val loadTypeAllowed = if (study == "lwonly" || study == "both")
          insn(14 downto 12) === B(2, 3 bits) else True
        val consumerAllowed = if (study == "branchguard" || study == "both") !branchConsumer else True
        val fastLoad = if (memoryAlu) {
          insn(6 downto 0) === B(0x03, 7 bits) && stage.arbitration.isFiring && loadTypeAllowed && consumerAllowed
        } else False
        val normalBypassable = if (memoryAlu) baseBypassable && simpleAlu else baseBypassable
        val runtimeBypassableValue = normalBypassable || fastLoad
        // Use the registered execute result. The MEM output also contains
        // the load-response mux, which would retain a RAM-to-EX path.
        val bypassData = if (memoryAlu) stage.input(REGFILE_WRITE_DATA) else stage.output(REGFILE_WRITE_DATA)
        val addr0Match = if (pessimisticAddressMatch) True else stage.input(INSTRUCTION)(rdRange) === readStage.input(INSTRUCTION)(rs1Range)
        val addr1Match = if (pessimisticAddressMatch) True else stage.input(INSTRUCTION)(rdRange) === readStage.input(INSTRUCTION)(rs2Range)
        when(stage.arbitration.isValid && stage.input(REGFILE_WRITE_VALID)) {
          if (bypassable) {
            when(normalBypassable) {
              when(addr0Match) {
                readStage.input(RS1) := bypassData
              }
              when(addr1Match) {
                readStage.input(RS2) := bypassData
              }
            }
            // Load data is formatted at the MEM output, after the bus response.
            when(fastLoad) {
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

      val addr0Match = if (pessimisticAddressMatch) True else writeBackBuffer.address === readStage.input(INSTRUCTION)(rs1Range)
      val addr1Match = if (pessimisticAddressMatch) True else writeBackBuffer.address === readStage.input(INSTRUCTION)(rs2Range)
      when(writeBackBuffer.valid) {
        if (bypassWriteBackBuffer) {
          when(addr0Match) {
            readStage.input(RS1) := writeBackBuffer.data
          }
          when(addr1Match) {
            readStage.input(RS2) := writeBackBuffer.data
          }
        } else {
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
