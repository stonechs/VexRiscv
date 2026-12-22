# V4.2.1

V4.2.1 在 V4.2 基础上共享 MEM 的 ALU / 格式化 Load 数据选择，再送 RS1、RS2。写回缓冲旁路和完整 Load 旁路保持启用，流水级数不变。

## 构建

`./build.ps1` 或 `./build.ps1 -V421` 构建 V4.2.1，输出到 `build/v421_soc`。使用 `./build.ps1 -V42` 重建 V4.2。

`./script/release_v421/test_coremark.ps1` 运行 CoreMark CRC 回归。

## 实验参考

| 配置 | CPU LUT/FF/ALU | 整机 LUT/FF/ALU | Fmax MHz | CoreMark/MHz |
|---|---:|---:|---:|---:|
| V4.2 | 1329/411/176 | 1971/1181/341 | 23.670 | 3.7129 |
| V4.2.1 | 1320/411/176 | 1966/1181/341 | 24.776 | 3.7129 |

CPU 数据来自综合层级报告，整机数据来自布线报告。V4.2.1 的 BSRAM 为 8、DSP 为 2，27 MHz 约束尚未满足。未上板。
