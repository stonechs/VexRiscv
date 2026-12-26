# V4.8.48 复用 DSP 结果选择和移位操作数

本版基于 [V4.8.47](official_v4847.md)，参考本地 fazy V5.0.20（1f392b42）中的 V5.0.15 和 V5.0.17–19 优化。保留 MEM 到 EX 的旁路、32 个整数寄存器、CSR、异常处理、RAS、静态分支预测、原有总线和 JTAG 越界检查。取指仍为固定 32 位，未启用 RVC。

## 数据通路

- [AreaDatapath.scala](../src/area/scala/AreaDatapath.scala) 并行选择两个半字中的字节。用地址和访问宽度预先决定符号位来源，避免先形成整个字节再选符号。窄 Load 直接复用 DSP 高低字选择器完成扩展，低字节独立保留地址偏移，避免组合反馈。
- [ExMulShift.scala](../src/area/scala/ExMulShift.scala) 用 Gowin 的 MUX2_LUT5 选择加法或逻辑结果。SLT 和 SLTU 把比较结果放在 A 的第 32 位，乘数为 1，取高字得到 0 或 1。DSP 寄存器和高低字选择在 MEM 停顿时同步保持。
- [AreaPipeline.scala](../src/area/scala/AreaPipeline.scala) 让 SRC2 低五位同时为立即移位和寄存器移位提供移位量。CSR 指令将 SRC2 清零并选 AND，允许 CSR 读数据独立写回，SRC1 仍提供寄存器值或 zimm。
- [AreaSoC.scala](../src/area/scala/AreaSoC.scala) 在 Store 数据复制逻辑之后用局部选择器切换到 JTAG 加载数据。低字节维持普通选择器。

## 资源和时序

|指标|V4.8.47|V4.8.48|变化|
|---|---:|---:|---:|
|CPU 综合 LUT / FF / ALU|603 / 108 / 42|552 / 108 / 42|−51 / 0 / 0|
|整机布线 LUT / FF / ALU|957 / 238 / 45|863 / 238 / 45|−94 / 0 / 0|
|Logic|1002|908|−94|
|CLS|598|575|−23|
|BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax MHz|27.026|28.843|+1.817|

整机 LUT 降低 9.82%，CPU 综合 LUT 降低 8.46%，CLS 降低 3.85%。CPU 取综合报告的 system_cpu 子树，整机取布线报告。跨层次打包会改变逻辑归属，两者的差额不能直接作为外设用量。

沿用布局 2、布线 2 和 39 ns RAM 定向约束。27 MHz 下 Setup 和 Hold 违规端点均为 0，最差余量分别为 2.367 ns 和 0.441 ns。全局最差 Setup 路径从数据 RAM 的 DO[8] 到取指 PC 寄存器第 9 位。定向路径报告的最差余量为 3.779 ns。尚未上板，JTAG 一级采样裕量仍需实测。

## 实验记录

[实验表](experiments_v4848.csv) 包含基线、11 组逻辑实现和 19 组额外布局布线试验。目录为 D:/CodexWork/Vex/experiments/area4848。表中 store 代表 Store 与加载器共享选择，load 代表 Load 与 DSP 共享扩展，src 代表 SRC2 选择，shamt 代表移位量共享，alu 包含移位量共享及 ALU、SLT 和 CSR 适配，fast 代表提前选符号，tag 代表提前寄存定时器读响应选择。末尾数字区分重跑目录。p、r、d 分别表示布局选项、布线选项和定向约束纳秒数。只对入选方案执行版本回归。

|同约束试验|整机 LUT|CLS|全局 Fmax MHz|
|---|---:|---:|---:|
|单独共享 Store 选择|957|614|26.515|
|增加 Load 共享|919|589|26.593|
|再加 SRC2 选择|898|584|26.134|
|再加 ALU 和移位量共享|866|578|25.497|
|再提前选择符号位，入选|863|575|28.843|
|入选组合去掉 Store 共享|889|585|26.013|
|入选组合再提前寄存定时器读选择|860|580|25.027|

单独修改 Store 没有降低整机 LUT。在最终组合下去掉它会多用 26 LUT。提前寄存定时器读选择能再少 3 LUT，但多用 5 CLS，且未达 27 MHz。各行反映整机重新综合和布线后的结果。

## 性能

|基准|V4.8.47|V4.8.48|
|---|---:|---:|
|CoreMark 周期 / 退休指令|260113 / 250881|260113 / 250881|
|CoreMark/MHz|3.8445|3.8445|
|CoreMark @ 27 MHz / Fmax|103.80 / 103.90|103.80 / 110.89|
|Dhrystone 100 次周期 / 退休指令|38215 / 36213|38215 / 36213|
|DMIPS/MHz|1.4893|1.4893|
|DMIPS @ 27 MHz / Fmax|40.21 / 40.25|40.21 / 42.96|

两项测试沿用原固件，仿真监视器的 raw 和 dspRaw 均为 0。板级时钟保持 27 MHz，按 Fmax 折算的总分仅表示频率提升潜力。CoreMark 单次 2 KiB 仿真未满足官方 10 秒计分要求。

## 验证与复建

已复核同一 RTL 的 CoreMark、Dhrystone、旁路、异常返回、访存和 JTAG 系统仿真。首次取指组因无时钟测试台绕开 Decode 后未给定 CSR 标志产生未知值。分支比较和重定向测试现为注入的分支提供相符的非 CSR 标志，实际比较、目标和纠错逻辑均由 DUT 计算。另补充 SLTU、SLTI、SLTIU 和三种立即移位检查。最终 24/24 组通过，失败和跳过均为 0。复跑耗时 77.732 秒，复用了相同 RTL 哈希下已通过的系统组（91.020 秒，含 9 项子测）。单元 14/14、集成 5/5、形式检查 3/3、静态检查 1/1、构建检查 1/1。厂商原语库有非致命的弃用警告。未启用 RTL 覆盖率。

定向检查包括 DSP 共享结果 33792 次、EX/MEM 写回和停顿 4096 次、Load 与普通旁路 17408 次、分支比较 60408 次、重定向优先级 24576 次。

~~~powershell
./build.ps1 -V4848
python -B script/release_v4848/test.py
python -B script/record_area.py V4.8.48=build/v4848_soc
python -B script/release_v4848/package.py
~~~

旧版生成入口固定到本地 area 提交 c505ab94。复建的 V4.8.47 RTL 与原交付件 SHA-256 一致。重新打包可通过 --output 指定新目录。

[历版对比](area_performance.md) · [交付件](../dist/V4.8.48/README.md) · [回归记录](regression_v4848.json)
