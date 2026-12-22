# Murax Tang Nano 4K V4.8

基于 V4.7 合入 idle@r2。当前顶层旧 JTAG 的 TCK、TDI、TMS 均接地，将旧调试指令注入状态固定为空闲。独立 USER1 加载和 USER2 状态读取保留。重新接入旧调试注入时需要恢复状态机。

| 指标 | V4.7 | V4.8 |
|---|---:|---:|
| CPU LUT / FF / ALU | 1050 / 339 / 140 | 1008 / 336 / 140 |
| 整机 LUT / FF / ALU | 1532 / 578 / 196 | 1485 / 575 / 196 |
| CLS / BSRAM / DSP | 1080 / 8 / 2 | 1056 / 8 / 2 |
| Fmax MHz | 27.134 | 27.238 |

布局 2、布线 2。全局频率满足 27 MHz，Hold 无违规。原 36 ns 定向约束仍有 1 个违规端点，裕量 −0.140 ns，按用户要求仅记录。

运行 ./build.ps1 或 ./build.ps1 -V48 构建，python -B script/release_v48/test.py 回归，python -B script/release_v48/package.py 打包。输入位于 src/v48。采用生成后的 Verilog，Scala 生成器尚未同步。

CoreMark 269323 拍，Dhrystone 100 次 39616 拍、50000 次 19850016 拍。写入比较、乘移、移位穷举和 USER1 回读通过。实验目录另有紧凑 USER2 测试。未上板。
