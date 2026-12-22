# V4.5

V4.5 是 V4.4.5 的 27 MHz PLL 版本。PLL 输入和输出均标称 27 MHz，系统时钟约束 37.037 ns。物理时钟未独立测量。

| 项目 | 结果 |
|---|---:|
| LUT / FF / ALU | 1835 / 713 / 272 |
| BSRAM / MULT36X36 | 8 / 1 |
| 布线 Fmax / Setup WNS | 27.062 MHz / +0.086 ns |
| CoreMark 单轮周期 | 269334 |

2026-12-20 板测通过 SRAM 校验、USER1 写入回读、USER2 状态、CoreMark CRC 和 Dhrystone 50000 次。未写 Flash。

构建使用 `./build.ps1 -V45`。交付目录 `dist/V4.5`。从原 V4.4.5 打包结果生成 V4.5 命名文件的方法见 `script/release_v45/README.md`。