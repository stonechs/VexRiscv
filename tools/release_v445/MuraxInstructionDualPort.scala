package vexriscv.demo

import spinal.core._
import spinal.lib.misc.HexTools

// Gowin 1024x16 SP. INIT_RAM parameters contain 16 consecutive words each.
class GowinInstructionSp16(words: Seq[BigInt]) extends BlackBox {
  require(words.length == 1024)
  addGeneric("BIT_WIDTH", 16)
  addGeneric("READ_MODE", 0)
  addGeneric("WRITE_MODE", 2)
  addGeneric("BLK_SEL", B(0, 3 bits))
  for (chunk <- 0 until 64) {
    val value = (0 until 16).foldLeft(BigInt(0)) { (acc, i) =>
      acc | ((words(chunk * 16 + i) & 0xffff) << (16 * i))
    }
    addGeneric(f"INIT_RAM_$chunk%02X", B(value, 256 bits))
  }
  setDefinitionName("SP")
  noIoPrefix()
  val io = new Bundle {
    val DO = out Bits(32 bits)
    val DI = in Bits(32 bits)
    val BLKSEL = in Bits(3 bits)
    val AD = in Bits(14 bits)
    val WRE = in Bool()
    val CLK = in Bool()
    val CE = in Bool()
    val OCE = in Bool()
    val RESET = in Bool()
  }
  mapClockDomain(clock = io.CLK)
}

class MuraxInstructionDualPort(size: BigInt, hexFile: String, bigEndian: Boolean) extends Component {
  require(size == 8192 && hexFile != null, "SP16 experiment requires an initialized 8 KiB instruction RAM")
  val io = new Bundle {
    val cpuAddress = in UInt(32 bits)
    val cpuEnable = in Bool()
    val cpuData = out Bits(32 bits)
    val loaderAddress = in UInt(32 bits)
    val loaderSelect = in Bool()
    val loaderEnable = in Bool()
    val loaderWrite = in Bool()
    val loaderData = in Bits(32 bits)
    val loaderMask = in Bits(4 bits)
    val loaderRead = out Bits(32 bits)
  }

  // Reuse Spinal's Intel HEX parsing and byte-order handling. This memory is
  // used only as an initialization container and is pruned from the netlist.
  val image = Mem(Bits(32 bits), 2048)
  HexTools.initRam(image, hexFile, 0x00000000l)
  if (bigEndian) {
    for ((word, index) <- image.initialContent.zipWithIndex) {
      image.initialContent(index) = ((word & 0xffl) << 24) | ((word & 0xff00l) << 8) |
        ((word & 0xff0000l) >> 8) | ((word & 0xff000000l) >> 24)
    }
  }
  val contents = image.initialContent.map(w => w & BigInt("ffffffff", 16)).toVector
  require(contents.length <= 2048)
  val address = Mux(io.loaderSelect, io.loaderAddress(12 downto 2), io.cpuAddress(12 downto 2))
  val enable = Mux(io.loaderSelect, io.loaderEnable, io.cpuEnable)
  val write = io.loaderSelect && io.loaderEnable && io.loaderWrite
  val bankSelect = RegNextWhen(address(10), enable)
  val banks = (0 until 2).map { bank =>
    val halves = (0 until 2).map { half =>
      val init = (0 until 1024).map { index =>
        val wordIndex = bank * 1024 + index
        val word = if (wordIndex < contents.length) contents(wordIndex) else BigInt(0)
        (word >> (16 * half)) & 0xffff
      }
      val ram = new GowinInstructionSp16(init)
      ram.setName(s"bank${bank}_half${half}")
      ram.io.CE := enable && (if (bank == 1) address(10) else !address(10))
      ram.io.WRE := write
      ram.io.OCE := False
      ram.io.RESET := False
      ram.io.BLKSEL := B(0, 3 bits)
      ram.io.AD := address(9 downto 0).asBits ## B(0, 2 bits) ## io.loaderMask(half * 2 + 1 downto half * 2)
      ram.io.DI := B(0, 16 bits) ## io.loaderData(half * 16 + 15 downto half * 16)
      ram.io.DO(15 downto 0)
    }
    halves.reverse.reduce(_ ## _)
  }
  val readData = Mux(bankSelect, banks(1), banks(0))
  io.cpuData := readData
  io.loaderRead := readData
}
