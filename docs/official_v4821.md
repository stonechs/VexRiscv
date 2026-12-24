# V4.8.21 EX 乘移与写回选择优化

在 [V4.8.20](official_v4820.md) 上采用 shamt 组合。乘法、移位仍在 EX 完成，MEM 使用同一份 32 位结果寄存器进行前递和写回。生成的 RTL 与实验版逐字节相同，SHA-256 为 `6a3881d2b6444493d18546d166e16a7de0feccc62bda9fa9ef8148c898bd875c`。

## 正式构建结果

|Gowin 指标|V4.8.20|V4.8.21|变化|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|769 / 172 / 40|756 / 172 / 40|−13 / 0 / 0|
|整机 LUT / FF / ALU|1229 / 410 / 84|1220 / 410 / 84|−9 / 0 / 0|
|CLS|804|802|−2|
|BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax MHz|20.611|21.532|+0.921|

Gowin Education 1.9.11.03，GW1NSR-LV4CQN48PC6/I5，布局和布线选项均为 2。一个 MULT36X36 占用两个 DSP。27 MHz 下 sys_clk 有 80 个 setup 违规端点、0 个 hold 违规端点。已生成位流，未上板。见[历版资源及性能对比](area_performance.md)。

## RTL 仿真

|项目|周期|退休指令|RAW 等待|分数|
|---|---:|---:|---:|---:|
|CoreMark 单次|261142|250881|0|3.8293 CoreMark/MHz|
|Dhrystone 100 次|39416|36213|0|短回归|
|Dhrystone 50000 次|19750016|18150013|0|1.4409 DMIPS/MHz|

三项的周期与退休指令数均与 V4.8.20 相同。CoreMark 采用 2 KiB 单次迭代作版本比较，未达到官方 10 秒运行要求。

- [旁路冒烟](../tests/bypass_pipeline/README.md) 与 V4.8.20 在相同反压下对照，均为 932 拍、665 次退休、5 次存储。WB 命中 RS1 / RS2 分别为 97 / 72 次，双源命中 16 次，MEM 优先 44 次。单独对照 V4.8.19 也通过。
- [中断及返回](../tests/area_trap.S) 为 200 拍、156 次退休、1 次存储。两项对照的退休、寄存器写回、存储及事件周期均一致。
- Store 字节通道与比较、四种乘法、三种移位的寄存器与立即数形式、0 至 31 的移位量、JTAG USER1 加载与 HOLD 后读回均通过。

## 实现

- [AreaDatapath.scala](../src/area/scala/AreaDatapath.scala) 按指令位 5 选择前递后的 RS2 低 5 位或立即数。行列译码的第 0 行与第 0 列同时命中表示移位量为零。右移零位取乘积低字。
- [ExMulShift.scala](../src/area/scala/ExMulShift.scala) 保留共享的 33×33 有符号乘法。每位用一个 LUT4 完成乘积选字和使能，再用一个 LUT4 合并加减、乘移与其余结果。
- 按位运算用两位编码选择零、XOR、OR、AND。CSR 读回独占 EX 的 REGFILE_WRITE_DATA，默认值为零。逻辑运算、SLT 和加减结果单独传到最终组合逻辑。新增插件若需要完整的 EX 写回值，应使用 EX_RESULT。MEM 仍由 [AreaPipeline.scala](../src/area/scala/AreaPipeline.scala) 锁存结果和访存字节位置。

## 构建与回归

使用 [V4.8.20 的工具链和板级配置](official_v4820.md#构建与回归)。在仓库根目录使用 PowerShell 7，默认构建为 V4.8.21，也可指定 `./build.ps1 -V4821`。仅需生成 RTL 时加 `-GenerateOnly`。

```powershell
./build.ps1
python -B script/release_v4821/test.py
python -B script/record_area.py V4.8.21=build/v4821_soc
```

正式输出目录为 `build/v4821_soc`。旧版构建 `./build.ps1 -V4820` 从本地提交 `e8dced6bf16f60d7af275c4f7c72ec5e3866a35a` 提取旧版 Scala 源码。重新生成的基线 RTL 与 V4.8.20 记录的 SHA-256 相同。新版回归在缺少对应基线 RTL 时也需要该提交。

## 实验对比

|组合|乘移子层 LUT|CPU LUT|整机 LUT|CLS|全局 Fmax MHz|
|---|---:|---:|---:|---:|---:|
|V4.8.20|138|769|1229|804|20.611|
|pack，按位运算和乘积选择编码|110|780|1241|818|20.590|
|fused，合并加减结果使能|73|775|1237|802|21.339|
|sparse，拆分 CSR 读回|74|759|1225|805|20.091|
|shamt，简化移位量与零位移判定|73|756|1220|802|21.532|

各行依次叠加。Gowin 会把部分普通 ALU 逻辑映射到乘移子层，子层减少的 LUT 包含层级间的转移。CPU 总量使用综合 XML 的 system_cpu 子树。整机使用布线报告。实验目录为 `D:/CodexWork/Vex/experiments/v4820_mul/`。
