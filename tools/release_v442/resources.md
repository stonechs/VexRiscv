# V4.4.2 资源与时序

Gowin 1.9.11.03 Education，GW1NSR-4C，布局 2、布线 1，27 MHz 约束。

| 指标 | V4.4.1 | V4.4.2 |
| --- | ---: | ---: |
| LUT | 1853 | 1776 |
| FF | 760 | 745 |
| ALU | 306 | 306 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |
| 工具 Fmax | 27.418 MHz | 24.860 MHz |

V4.4.2 未满足 27 MHz。最差 36 ns 定向约束路径为数据 RAM DO 到指令 RAM ADB，裕量 -4.224 ns。

CoreMark CRC 通过，计时 269334 拍。Dhrystone 50000 次通过，计时 20550023 拍。CPU 地址镜像、外设、保留寄存器和 USER1/USER2 定向仿真通过。尚未上板验证。
