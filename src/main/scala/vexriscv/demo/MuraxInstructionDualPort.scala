package vexriscv.demo

import spinal.core._
import spinal.lib.misc.HexTools

// Separate write port and synchronous read port. Loader readback shares the read port.
class MuraxInstructionDualPort(size: BigInt, hexFile: String, bigEndian: Boolean) extends Component {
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
  val ram = Mem(Bits(32 bits), size / 4)
  val readAddress = if (sys.env.getOrElse("VEX_RESOURCE_STUDY", "none").split(",").contains("loader")) {
    val loaderWord = Mux(io.loaderSelect, io.loaderAddress(12 downto 2).asBits, B(0, 11 bits))
    val cpuWord = Mux(!io.loaderSelect, io.cpuAddress(12 downto 2).asBits, B(0, 11 bits))
    val word = (loaderWord | cpuWord).asUInt
    (word ## U(0, 2 bits)).asUInt.resize(32)
  } else Mux(io.loaderSelect, io.loaderAddress, io.cpuAddress)
  val readData = ram.readSync((readAddress >> 2).resized, io.cpuEnable || io.loaderEnable)
  ram.write((io.loaderAddress >> 2).resized, io.loaderData,
    enable = io.loaderEnable && io.loaderWrite, mask = io.loaderMask)
  io.cpuData := readData
  io.loaderRead := readData
  if (hexFile != null) {
    HexTools.initRam(ram, hexFile, 0x80000000l)
    if (bigEndian) {
      for ((word, index) <- ram.initialContent.zipWithIndex) {
        ram.initialContent(index) = ((word & 0xffl) << 24) | ((word & 0xff00l) << 8) |
          ((word & 0xff0000l) >> 8) | ((word & 0xff000000l) >> 24)
      }
    }
  }
}
