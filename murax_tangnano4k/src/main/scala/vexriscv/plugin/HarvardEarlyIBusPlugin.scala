// Experimental fetch command decoupling for the synchronous instruction RAM.
package vexriscv.plugin

import vexriscv._
import spinal.core._
import spinal.lib._

// Restricted to the Murax experiment, without MMU, compressed instructions or
// instruction access-fault handling.
class HarvardEarlyIBusPlugin(resetVector: BigInt)
  extends IBusSimplePlugin(
    resetVector = resetVector, cmdForkOnSecondStage = false,
    cmdForkPersistence = false, prediction = NONE, catchAccessFault = false,
    compressedGen = false, pendingMax = 3, injectorStage = false
  ) {
  override def build(pipeline: VexRiscv): Unit = {
    import pipeline._
    import pipeline.config._

    pipeline plug new FetchArea(pipeline) {
      val pending = new Area {
        val inc, dec = Bool()
        val value = Reg(UInt(log2Up(pendingMax + 1) bits)) init(0)
        value := value + U(inc) - U(dec)
      }

      val stage = iBusRsp.stages(0)
      val issued = RegInit(False)
      // Issue once while the PC waits for downstream space.
      // On a redirect the fetch PC already contains the target. It may be
      // issued immediately, even if the old PC had already been issued.
      val needsRequest = !issued || iBusRsp.flush
      iBus.cmd.valid := stage.input.valid && needsRequest && pending.value =/= pendingMax
      iBus.cmd.pc := stage.input.payload(31 downto 2) @@ U"00"
      stage.halt setWhen(stage.input.valid && needsRequest && !iBus.cmd.fire)
      when(stage.input.ready) {
        issued := False
      } elsewhen(iBusRsp.flush) {
        issued := iBus.cmd.fire
      } elsewhen(iBus.cmd.fire) {
        issued := True
      }
      pending.inc := iBus.cmd.fire

      val rspBuffer = new Area {
        // Enough space for all outstanding responses during a decode stall.
        val fifo = new StreamFifoLowLatency(IBusSimpleRsp(), 4, useVec = true)
        val discard = Reg(UInt(log2Up(pendingMax + 1) bits)) init(0)
        discard := discard - (fifo.io.pop.valid && discard =/= 0).asUInt
        when(iBusRsp.flush) {
          discard := pending.value - U(pending.dec)
        }
        fifo.io.push << iBus.rsp.toStream
        val output = Stream(IBusSimpleRsp())
        output.valid := fifo.io.pop.valid && discard === 0
        output.payload := fifo.io.pop.payload
        fifo.io.pop.ready := output.ready || discard =/= 0 || iBusRsp.flush
        pending.dec := fifo.io.pop.fire
      }

      val fetchRsp = FetchRsp()
      fetchRsp.isRvc := False
      fetchRsp.pc := iBusRsp.stages.last.output.payload
      fetchRsp.rsp := rspBuffer.output.payload
      fetchRsp.rsp.error.clearWhen(!rspBuffer.output.valid)

      val join = Stream(FetchRsp())
      join.valid := iBusRsp.stages.last.output.valid && rspBuffer.output.valid
      join.payload := fetchRsp
      iBusRsp.stages.last.output.ready := iBusRsp.stages.last.output.valid ? join.fire | join.ready
      rspBuffer.output.ready := join.fire
      iBusRsp.output << join
    }
  }
}
