# V4.4.1 布局与路径约束

基于 area 分支 V4.4，保留正式 RTL、JTAG、RAM 位置和板级引脚。CPU 分组范围由 R[1:21]C[3:35] 收紧为 R[2:19]C[5:31]。

新增两条最大时延约束，均为 36 ns。

- 数据 RAM DO → 指令 RAM ADB
- 数据 RAM DO → 取指 PC 寄存器 CE

## 正式构建结果

Gowin 1.9.11.03 Education，GW1NSR-4C，布局 2、布线 1，时钟约束 27 MHz。综合、布线、位流生成通过。

| 指标 | V4.4 | V4.4.1 |
| --- | ---: | ---: |
| 工具 Fmax | 27.194 MHz | 27.116 MHz |
| LUT / FF / ALU | 1842 / 854 / 306 | 1842 / 854 / 306 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |

V4.4.1 两条约束均匹配。RAM→ADB 的最大时延 slack 为 −0.201 ns，RAM→PC CE 为 +0.513 ns。ADB 路径仍未满足 36 ns 要求，报告存在 PR1014 时钟布线警告。工具 Fmax 受路径约束影响，不能据此认定所有路径通过。

## 复现

运行 `./build.ps1 -V441`，布线报告位于 `build/v441_soc/impl/pnr/`。CoreMark 回归运行 `./tools/release_v441/test_coremark.ps1`。本版尚未上板验证。

CoreMark Verilator 回归通过 CRC，269334 周期。普通时钟检查 WNS +0.159 ns。
