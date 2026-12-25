# Murax Tang Nano 4K V4.8.1

基于 V4.8 合入写回选择优化。普通结果与 Load 共用选择器，乘积高低位在写回处选择。复位写 x0 的清零合入写回使能。保留上升沿寄存器堆和 WB 缓冲。

| 指标 | V4.8 | V4.8.1 |
|---|---:|---:|
| CPU LUT / FF / ALU（综合） | 1008 / 336 / 140 | 937 / 336 / 140 |
| 整机 LUT / FF / ALU | 1485 / 575 / 196 | 1413 / 575 / 196 |
| CLS / BSRAM / DSP | 1056 / 8 / 2 | 1052 / 8 / 2 |

布局 2、布线 2。V4.8.1 的报告 Fmax 为 26.426 MHz，27 MHz 全局 Setup 未满足。按本轮资源优先的要求保留此版本，板载 27 MHz 使用前需要解决时序问题。未上板。

运行 ./build.ps1 或 ./build.ps1 -V481 构建。运行 python -B script/release_v481/test.py 验证。RTL 基于生成后的 Verilog 修改，Scala 生成器尚未同步。
