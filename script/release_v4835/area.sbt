Compile / unmanagedSources := {
  val root = baseDirectory.value.getParentFile.getParentFile
  val upstream = file(sys.env("VEX_UPSTREAM"))
  val demo = root / "src/main/scala/vexriscv/demo"
  val board = Seq("DirectApbBridge", "HarvardMemoryDecoder").map(n => demo / (n + ".scala"))
  (upstream / "src/main/scala" ** "*.scala").get ++
    (file(sys.env("VEX_AREA_4835")) ** "*.scala").get ++ board ++ Seq(
      root / "script/release_v28/scala/MuraxDataSp4k.scala",
      root / "script/release_v445/MuraxInstructionDualPort.scala"
    )
}
