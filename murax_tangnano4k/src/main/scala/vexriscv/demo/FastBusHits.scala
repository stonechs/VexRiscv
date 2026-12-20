package vexriscv.demo

import spinal.core._

// Address-region comparisons for RV32 load/store base + signed 12-bit immediate.
object FastBusHits {
  def hit(base: Bits, instruction: Bits, regionBase: BigInt, regionBits: Int): Bool = {
    require(regionBits >= 12 && regionBits < 32)
    require((regionBase & ((BigInt(1) << regionBits) - 1)) == 0)
    val imm = Mux(instruction(5), instruction(31 downto 25) ## instruction(11 downto 7),
      instruction(31 downto 20))
    val lowSum = base(11 downto 0).asUInt.resize(13) + imm.asUInt.resize(13)
    val carry = lowSum(12)
    val negative = imm(11)
    val up = !negative && carry
    val down = negative && !carry
    val pageUp = if (regionBits == 12) up else up && base(regionBits - 1 downto 12).andR
    val pageDown = if (regionBits == 12) down else down && base(regionBits - 1 downto 12) === 0
    val high = base(31 downto regionBits).asUInt
    val width = 32 - regionBits
    val target = regionBase >> regionBits
    val mask = (BigInt(1) << width) - 1
    ((!(pageUp || pageDown)) && high === U(target, width bits)) ||
      (pageUp && high === U((target - 1) & mask, width bits)) ||
      (pageDown && high === U((target + 1) & mask, width bits))
  }
}
