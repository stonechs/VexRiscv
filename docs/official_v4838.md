# V4.8.38 简化一项 RAS

以 V4.8.37 为基线。合入此前的 ras + qual 两项改动，保留 x1 / x5 调用、返回和错误预测恢复。无独立功能修复。全局 Fmax 降至 23.511 MHz，未满足板级 27 MHz 时钟。

## 资源与性能

|指标|V4.8.37|V4.8.38|
|---|---:|---:|
|CPU 综合 LUT / FF / ALU|620 / 137 / 56|608 / 137 / 56|
|整机 LUT / FF / ALU|986 / 268 / 60|977 / 268 / 60|
|CLS / BSRAM / DSP|632 / 8 / 2|622 / 8 / 2|
|全局 Fmax MHz|27.256|23.511|
|CoreMark 周期 / 退休|260113 / 250881|260113 / 250881|
|CoreMark/MHz|3.8445|3.8445|
|CoreMark @ Fmax 估算|104.79|90.39|
|CoreMark @ 27 MHz 估算|103.80|不满足时序|
|Dhrystone 100 次周期 / 退休|38215 / 36213|38215 / 36213|
|按 100 次换算 DMIPS/MHz|1.4893|1.4893|

CoreMark 使用相同 LLVM 23.1.5 固件，2 KiB 单次 RTL 仿真。总分为频率 Hz 除以迭代周期，供版本比较。每 MHz 效率不变，按 Fmax 估算总分下降 13.74%。Dhrystone 从本版起仅测 100 次，短测分数按 100 × 1000000 ÷ 38215 ÷ 1757 换算。上表旧版也按短测重算，历版表保留原长测成绩并标明计分次数。

## 逻辑与时序

[AreaFetch.scala](../src/area/scala/AreaFetch.scala) 中 rasPred 仅在 decRet 成立时置位，与 exRet 共用流水推进使能，EX 纠错不再重复检查 exRet。Decode 已预测且非 JAL 时，复用 returnPrediction 区分 RAS 返回和分支。返回地址直接取栈顶，增量为零。EX 压栈和出栈仍以指令完成为条件，阻塞时保持预测标记。

Gowin Education 1.9.11.03，GW1NSR-LV4CQN48PC6/I5，布局 2、布线 1，沿用原 SDC。Setup 66 个违规端点，Hold 0 个。最差路径由数据 RAM DO[15] 到指令 RAM AD[5]，数据延迟 42.489 ns，定向约束余量 −7.032 ns。未上板验证。

## 验证与交付

新增 RAS 返回分类检查 786432 组和 x5 / x1 连续调用、APB 阻塞及 EX 保持检查，均通过。正式短测约 219 秒，分支比较、ALU 译码、取指选择、乘移、旁路、异常、JTAG、定时器和 APB 测试全部通过。含补跑的 RAS 分类在内，5 组共 906111 项检查全部通过。未采集代码覆盖率。Verilator 的 146 条非致命警告与上版分类数量一致。

~~~powershell
./build.ps1 -V4838
python -B script/release_v4838/test.py
python -B script/record_area.py V4.8.38=build/v4838_soc
python -B script/release_v4838/package.py
~~~

版本标签 V4.8.38。打包目录已存在时另选 --output。[交付件](../dist/V4.8.38/README.md) · [历版对比](area_performance.md)
