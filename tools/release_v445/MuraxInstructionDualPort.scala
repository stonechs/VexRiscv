package vexriscv.demo

import spinal.core._
import spinal.lib.misc.HexTools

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

  require(size == 8192 && hexFile != null, "Instruction RAM requires an initialized 8 KiB image")
  // Shared address port lets Gowin infer a single-port RAM with byte write enables.
  val ram = Mem(Bits(32 bits), 2048)
  HexTools.initRam(ram, hexFile, 0x00000000l)
  if (bigEndian) {
    for ((word, index) <- ram.initialContent.zipWithIndex) {
      ram.initialContent(index) = ((word & 0xffl) << 24) | ((word & 0xff00l) << 8) |
        ((word & 0xff0000l) >> 8) | ((word & 0xff000000l) >> 24)
    }
  }
  val address = Mux(io.loaderSelect, io.loaderAddress(12 downto 2), io.cpuAddress(12 downto 2))
  val enable = Mux(io.loaderSelect, io.loaderEnable, io.cpuEnable)
  val readData = ram.readWriteSync(
    address = address,
    data = io.loaderData,
    enable = enable,
    write = io.loaderSelect && io.loaderEnable && io.loaderWrite,
    mask = io.loaderMask
  )
  io.cpuData := readData
  io.loaderRead := readData
}
