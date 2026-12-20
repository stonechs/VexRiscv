// Adapted from VexRiscv SrcPlugin, upstream baf7dc82.
package vexriscv.demo

import vexriscv._
import vexriscv.plugin._
import spinal.core._
import spinal.lib.KeepAttribute


class PredecodedSrcPlugin(separatedAddSub : Boolean = false, executeInsertion : Boolean = false, decodeAddSub : Boolean = false, fastAddress : Boolean = false) extends Plugin[VexRiscv]{
  object SRC2_FORCE_ZERO extends Stageable(Bool)
  object SRC1_SELECT extends Stageable(Bits(4 bits))
  object SRC2_SELECT extends Stageable(Bits(4 bits))


  override def setup(pipeline: VexRiscv): Unit = {
    import pipeline.config._

    val decoderService = pipeline.service(classOf[DecoderService])
    decoderService.addDefault(SRC_ADD_ZERO, False) //TODO avoid this default to simplify decoding ?
  }

  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._

    decode.insert(SRC2_FORCE_ZERO) := decode.input(SRC_ADD_ZERO) && !decode.input(SRC_USE_SUB_LESS)

    decode.insert(SRC1_SELECT) :=
      (decode.input(SRC1_CTRL) === Src1CtrlEnum.URS1) ##
      (decode.input(SRC1_CTRL) === Src1CtrlEnum.IMU) ##
      (decode.input(SRC1_CTRL) === Src1CtrlEnum.PC_INCREMENT) ##
      (decode.input(SRC1_CTRL) === Src1CtrlEnum.RS)
    decode.insert(SRC2_SELECT) :=
      (decode.input(SRC2_CTRL) === Src2CtrlEnum.PC) ##
      (decode.input(SRC2_CTRL) === Src2CtrlEnum.IMS) ##
      (decode.input(SRC2_CTRL) === Src2CtrlEnum.IMI) ##
      (decode.input(SRC2_CTRL) === Src2CtrlEnum.RS)
    execute plug new Area {
      import execute._
      val imm = Riscv.IMM(input(INSTRUCTION))
      def selected(enable: Bool, value: Bits): Bits = Mux(enable, value, B(0, 32 bits))
      val pcIncrement = (if(pipeline.config.withRvc) Mux(input(IS_RVC), B(2, 32 bits), B(4, 32 bits)) else B(4, 32 bits))
      insert(SRC1) := selected(input(SRC1_SELECT)(0), output(RS1)) |
        selected(input(SRC1_SELECT)(1), pcIncrement) |
        selected(input(SRC1_SELECT)(2), imm.u.resized) |
        selected(input(SRC1_SELECT)(3), input(INSTRUCTION)(Riscv.rs1Range).resize(32))
      if (sys.env.getOrElse("VEX_SRC2_RS2_MUX", "0") == "1") {
        // RS2 is the final mux input, with highest priority.
        insert(SRC2) := Mux(input(SRC2_SELECT)(0), output(RS2),
          Mux(input(SRC2_SELECT)(1), imm.i_sext.resized,
            Mux(input(SRC2_SELECT)(2), imm.s_sext.resized,
              selected(input(SRC2_SELECT)(3), output(PC).asBits))))
      } else {
        insert(SRC2) := selected(input(SRC2_SELECT)(0), output(RS2)) |
          selected(input(SRC2_SELECT)(1), imm.i_sext.resized) |
          selected(input(SRC2_SELECT)(2), imm.s_sext.resized) |
          selected(input(SRC2_SELECT)(3), output(PC).asBits)
      }
    }

    val addSubStage = if(decodeAddSub) decode else execute
    if(separatedAddSub) {
      addSubStage plug new Area {
        import addSubStage._

        // ADD, SUB
        val add = (U(input(SRC1)) + U(input(SRC2))).asBits.addAttribute("keep")
        val sub = (U(input(SRC1)) - U(input(SRC2))).asBits.addAttribute("keep")
        when(input(SRC_ADD_ZERO)){ add := input(SRC1) }

        // SLT, SLTU
        val less = Mux(input(SRC1).msb === input(SRC2).msb, sub.msb,
          Mux(input(SRC_LESS_UNSIGNED), input(SRC2).msb, input(SRC1).msb))

        insert(SRC_ADD_SUB) := input(SRC_USE_SUB_LESS) ? sub | add
        insert(SRC_ADD) := add
        insert(SRC_SUB) := sub
        insert(SRC_LESS) := less
      }
    }else{
      addSubStage plug new Area {
        import addSubStage._

        // ADD, SUB
        // Append the carry-in to both operands to infer a single carry chain.
        val rhs = Mux(input(SRC_USE_SUB_LESS), ~input(SRC2), input(SRC2))
        val lhsExtended = (input(SRC1) ## input(SRC_USE_SUB_LESS)).asUInt
        val rhsExtended = (rhs ## input(SRC_USE_SUB_LESS)).asUInt
        val carryStudy = sys.env.getOrElse("VEX_RESOURCE_STUDY", "none").split(",").contains("carry")
        val wideSum = if (carryStudy) lhsExtended.resize(34) + rhsExtended.resize(34) else null
        val sumExtended = if (carryStudy) wideSum(32 downto 0) else lhsExtended + rhsExtended
        val addSub = sumExtended(32 downto 1).asBits
        when(input(SRC2_FORCE_ZERO)){ addSub := input(SRC1) }


        // SLT, SLTU
        val less = if (carryStudy) {
          val unsignedLess = !wideSum(33)
          val signedLess = Mux(input(SRC1).msb =/= input(SRC2).msb, input(SRC1).msb, addSub.msb)
          Mux(input(SRC_LESS_UNSIGNED), unsignedLess, signedLess)
        } else Mux(input(SRC1).msb === input(SRC2).msb, addSub.msb,
          Mux(input(SRC_LESS_UNSIGNED), input(SRC2).msb, input(SRC1).msb))

        insert(SRC_ADD_SUB) := addSub
        if (fastAddress) {
          val instruction = input(INSTRUCTION)
          val low = Mux(instruction(5), instruction(11 downto 7), instruction(24 downto 20))
          val offset = (instruction(31 downto 25) ## low).asSInt.resize(32).asUInt
          insert(SRC_ADD) := (input(RS1).asUInt + offset).asBits
        } else insert(SRC_ADD) := addSub
        insert(SRC_SUB) := addSub
        insert(SRC_LESS) := less
      }
    }
  }
}
