scalaVersion := "2.12.18"
libraryDependencies ++= Seq(
  "com.github.spinalhdl" %% "spinalhdl-core" % "1.13.0",
  compilerPlugin("com.github.spinalhdl" %% "spinalhdl-idsl-plugin" % "1.13.0")
)
fork := true
