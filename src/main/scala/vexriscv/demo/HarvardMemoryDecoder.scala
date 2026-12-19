package vexriscv.demo

import spinal.core._
import spinal.lib._
import spinal.lib.bus.misc.SizeMapping
import spinal.lib.bus.simple.PipelinedMemoryBus

// Keep response routing metadata from the accepted read until it completes.
class HarvardMemoryDecoder(master: PipelinedMemoryBus, specification: Seq[(PipelinedMemoryBus, SizeMapping)],
                           fastHits: Option[Bits] = None, loaderGuard: Option[Bool] = None) extends Area {
  val slaveBuses = specification.map(_._1)
  val hits = fastHits match {
    case Some(bits) =>
      require(specification.size == 2)
      (0 until 2).map(bits(_))
    case None => specification.map { case (_, mapping) => mapping.hit(master.cmd.address) }
  }
  val noHit = !hits.orR
  val pending = RegInit(False)
  val responseNoHit = RegInit(False)
  val responseSource = Reg(UInt(log2Up(specification.size) bits)) init(0)

  if (loaderGuard.isDefined) {
    require(fastHits.isDefined && slaveBuses.size == 2)
    // The loader owns RAM during reset. Suppress all new CPU requests then.
    master.cmd.ready := !loaderGuard.get && (!hits(1) || slaveBuses(1).cmd.ready)
  } else if (sys.env.getOrElse("VEX_SIMPLIFY_CMD_READY", "1") == "1") {
    // Address mappings are disjoint. Only an unready hit blocks a command.
    val blocked = (hits, slaveBuses).zipped.map((hit, slave) => hit && !slave.cmd.ready).orR
    master.cmd.ready := !blocked
  } else {
    master.cmd.ready := (hits, slaveBuses).zipped.map(_ && _.cmd.ready).orR || noHit
  }
  for (((slave, _), hit) <- specification.zip(hits)) {
    slave.cmd.valid := master.cmd.valid && hit && (if (loaderGuard.isDefined) !loaderGuard.get else True)
    slave.cmd.payload := master.cmd.payload.resized
  }

  master.rsp.valid := slaveBuses.map(_.rsp.valid).orR || (pending && responseNoHit)
  master.rsp.payload := slaveBuses.map(_.rsp.payload).read(responseSource)
  when(master.rsp.valid) { pending := False }
  when(master.cmd.fire && !master.cmd.write) {
    pending := True
    responseNoHit := noHit
    responseSource := OHToUInt(hits)
  }
  when(pending && !master.rsp.valid) {
    master.cmd.ready := False
    slaveBuses.foreach(_.cmd.valid := False)
  }
}
