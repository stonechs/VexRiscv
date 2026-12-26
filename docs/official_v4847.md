# V4.8.47 MEM 与 DSP 写回复用

基于 [V4.8.46](official_v4846.md)，参考 fazy V5.0.8 和 V5.0.10。保留 area 的 RV32 寄存器、CSR、异常处理、RAS 和静态分支预测。

## 实现

- [ExMulShift.scala](../src/area/scala/ExMulShift.scala) 使用 MULT36X36 的 OUT0_REG 保存普通运算、CSR、乘法和移位结果。DSP 输出与高低字选择在 MEM 停顿时同步保持。
- [AreaPipeline.scala](../src/area/scala/AreaPipeline.scala) 复用 DSP 输出低两位保存访存地址偏移。MEM 的写回就绪固定有效，Load 仍等待总线响应，Store 在 EX 接受命令后不再保留 MEM 访存状态。
- 访存使能、CSR 和返回控制在 Decode 提前计算，使用与 EX 指令相同的停顿使能。[AreaDatapath.scala](../src/area/scala/AreaDatapath.scala) 对 DSP 的 ALU 结果选择限定操作码，避免 Load 的 funct3 误选逻辑或 SLT 结果。

## 资源与时序

|指标|V4.8.46|V4.8.47|变化|
|---|---:|---:|---:|
|CPU 综合 LUT / FF / ALU|603 / 137 / 42|603 / 108 / 42|0 / −29 / 0|
|整机布线 LUT / FF / ALU|958 / 267 / 45|957 / 238 / 45|−1 / −29 / 0|
|Logic|1003|1002|−1|
|CLS|596|598|+2|
|BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax MHz|27.251|27.026|−0.225|

本版采用布局及布线选项 2，数据 RAM 到指令 RAM 的定向最大延迟约束为 39 ns，前版为 33.5 ns。全局报告高于 27 MHz 仅 0.026 MHz。定向约束与全局时钟约束不同，不能据此保证实板稳定。全局最差 Setup 余量为 0.037 ns，Hold 违规为 0。未进行板上验证。

[实验汇总](experiments_v4847.csv)记录不同译码、DSP 输入选择和布线约束的比较。最终选择较低 LUT 和 CLS、全局 Fmax 达到 27 MHz 的方案。实验构建位于 D:/CodexWork/Vex/experiments/area4847。

## 基准

|指标|V4.8.46|V4.8.47|
|---|---:|---:|
|CoreMark 周期 / 退休指令|260113 / 250881|260113 / 250881|
|CoreMark/MHz|3.8445|3.8445|
|CoreMark @ 27 MHz / Fmax|103.80 / 104.77|103.80 / 103.90|
|Dhrystone 100 次周期 / 退休指令|38215 / 36213|38215 / 36213|
|DMIPS/MHz|1.4893|1.4893|
|DMIPS @ 27 MHz / Fmax|40.21 / 40.59|40.21 / 40.25|

两版使用相同基准镜像。每 MHz 分数及 27 MHz 折算分数不变，按各自 Fmax 折算的总分略降。CoreMark 使用单次 2 KiB 迭代，未满足官方 10 秒计分要求。

## 验证与复建

回归覆盖 DSP 保持、写回、旁路、访存地址与字节掩码、CSR、RAS、中断返回、取指、定时器和 JTAG。系统仿真使用经原厂 LUT4 真值表验证的等价行为模型。未采集 RTL 覆盖率。

[回归摘要](regression_v4847.json)记录 24/24 组通过，失败和跳过均为 0，汇总用时 119.138 秒。系统组含 9 项子测。

~~~powershell
./build.ps1 -V4847
python -B script/release_v4847/test.py
python -B script/record_area.py V4.8.47=build/v4847_soc
python -B script/release_v4847/package.py
~~~

交付件 25 个文件的 SHA-256 校验通过。厂商 JTAG 源文件保留原有 3 行尾随空格，与原工程逐字节一致。再次打包时可用 `--output` 指定新的目录。

[历版对比](area_performance.md) · [交付件](../dist/V4.8.47/README.md) · 本地标签 V4.8.47
