package vexriscv.demo

import spinal.core._
import spinal.lib.misc.HexTools

// 2048 words per byte lane. INIT_RAM_nn holds 32 consecutive bytes.
private class InstructionBank(image: Array[Int]) extends BlackBox {
  setDefinitionName("SP")
  addGeneric("BIT_WIDTH", 8)
  addGeneric("READ_MODE", B(0, 1 bits))
  addGeneric("WRITE_MODE", B(2, 2 bits))
  addGeneric("RESET_MODE", "SYNC")
  for ((chunk, n) <- image.grouped(32).zipWithIndex) {
    val value = chunk.reverse.foldLeft(BigInt(0))((v, b) => (v << 8) | b)
    if (value != 0) addGeneric(f"INIT_RAM_$n%02X", B(value, 256 bits))
  }
  val DI = in Bits(32 bits)
  val DO = out Bits(32 bits)
  val BLKSEL = in Bits(3 bits)
  val AD = in Bits(14 bits)
  val WRE, CLK, CE, OCE, RESET = in Bool()
  mapClockDomain(clock = CLK)
}

class AreaInstructionRam(hexFile: String) extends Component {
  val io = new Bundle {
    val cpuAddress, loaderAddress = in UInt(32 bits)
    val cpuEnable, loaderSelect, loaderEnable, loaderWrite, clearOutput = in Bool()
    val loaderData = in Bits(32 bits)
    val cpuData, loaderRead = out Bits(32 bits)
  }
  val image = Array.fill(8192)(0)
  HexTools.readHexFile(hexFile, 0, (address: Int, data: Int) => {
    require(address >= 0 && address < image.length)
    image(address) = data
  })
  val address = Mux(io.loaderSelect, io.loaderAddress, io.cpuAddress)
  val enable = Mux(io.loaderSelect, io.loaderEnable, io.cpuEnable)
  for (i <- 0 until 4) {
    val bank = new InstructionBank(image.drop(i).grouped(4).map(_.head).toArray)
    bank.setName(s"ram_ram_$i") // Keep the existing SDC address pin pattern.
    bank.AD := address(12 downto 2).asBits ## B"000"
    bank.DI := io.loaderData(i*8+7 downto i*8).resize(32)
    bank.BLKSEL := 0
    bank.CE := enable
    bank.OCE := True
    bank.WRE := io.loaderSelect && io.loaderEnable && io.loaderWrite
    bank.RESET := io.clearOutput
    io.cpuData(i*8+7 downto i*8) := bank.DO(7 downto 0)
  }
  io.loaderRead := io.cpuData
}

// Each product is an unsigned halfword times zero or one. Exactly one
// product contributes. Bypass all registers to retain single-cycle stores.
private class WriteSelector extends BlackBox {
  setDefinitionName("MULTADDALU18X18")
  val A0, A1, B0, B1, SIA, SIB = in Bits(18 bits)
  val C = in Bits(54 bits)
  val ASIGN, BSIGN, ASEL, BSEL = in Bits(2 bits)
  val CASI = in Bits(55 bits)
  val ACCLOAD, CLK, CE, RESET = in Bool()
  val DOUT = out Bits(54 bits)
  val CASO = out Bits(55 bits)
  val SOA, SOB = out Bits(18 bits)
  mapClockDomain(clock = CLK)
}

private object WriteSelector {
  def apply(hold: Bool, loader: Bits, cpu: Bits): Bits = {
    val word = Bits(32 bits)
    for (i <- 0 until 2) {
      val m = new WriteSelector
      val lane = i*16+15 downto i*16
      m.A0 := cpu(lane).resize(18)
      m.A1 := loader(lane).resize(18)
      m.B0 := (!hold).asBits.resize(18)
      m.B1 := hold.asBits.resize(18)
      m.SIA := 0
      m.SIB := 0
      m.C := 0
      m.CASI := 0
      m.ASIGN := 0
      m.BSIGN := 0
      m.ASEL := 0
      m.BSEL := 0
      m.ACCLOAD := False
      m.CE := True
      m.RESET := False
      word(lane) := m.DOUT(15 downto 0)
    }
    word
  }
}

private class TimerAccumulator extends BlackBox {
  setDefinitionName("ALU54D")
  addGeneric("OUT_REG", true)
  addGeneric("ALUD_MODE", 0)
  val A, B = in Bits(54 bits)
  val CASI = in Bits(55 bits)
  val ACCLOAD, ASIGN, BSIGN, CLK, CE, RESET = in Bool()
  val DOUT = out Bits(54 bits)
  val CASO = out Bits(55 bits)
  mapClockDomain(clock = CLK)
}
