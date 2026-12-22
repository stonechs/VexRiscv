# V4.5.3 资源与性能

Gowin 1.9.11.03，布局 2、布线 1，27 MHz 约束。CPU RTL 与 V4.5.2 相同。

| 指标 | V4.5.2 | V4.5.3 |
|---|---:|---:|
| 整机 LUT / FF / ALU | 1775 / 705 / 272 | 1775 / 705 / 272 |
| CPU LUT / FF / ALU（含取指 FIFO） | 1289 / 394 / 176 | 1289 / 394 / 176 |
| BSRAM / DSP | 8 / 1 | 8 / 1 |
| Fmax | 27.064 MHz | 27.064 MHz |
| Setup WNS | +0.088 ns | +0.088 ns |
| Dhrystone 100 次周期 | 41121 | 40517 |
| Dhrystone DMIPS/MHz | 1.3841 | 1.4047 |
| CoreMark 单轮周期 | 269333 | 269322 |
| CoreMark/MHz | 3.7129 | 3.7130 |

Dhrystone 按 1757 Dhrystones/s 对应 1 DMIPS 换算。100 次测量含计时边界开销。CoreMark 为单轮 CRC 验证，未满足官方 10 秒计时要求。两项性能来自 RTL 仿真。未进行新的板级验证。
