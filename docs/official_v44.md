# V4.4 CPU ALU 与 RAM 布局约束

## 配置

area 分支在 V4.3.1 的 RTL 配置上增加物理约束。176 个 CPU ALU 限制在 R[1:21]C[3:35]，指令 RAM 固定 BSRAM_R10[0–3]，数据 RAM 固定 [4–5]，寄存器 RAM 固定 [8–9]。CPU LUT、FF、DSP 以及 JTAG 和外设由布局器自由放置。保留板级引脚和时钟约束。

## 验证

Gowin 1.9.11.03 Education，GW1NSR-4C，布局 2、布线 1，27 MHz 约束。

|项目|V4.3.1 布局 2/布线 1|V4.4|
|---|---:|---:|
|Fmax|26.686 MHz|27.194 MHz|
|Setup WNS|−0.435 ns|+0.265 ns|
|Setup 违规端点|1|0|
|LUT / FF / ALU|1842 / 854 / 306|1842 / 854 / 306|
|BSRAM / DSP|8 / 2|8 / 2|

V4.4 Hold 违规端点为 0。最差路径为数据 RAM DO[3] → CPU 操作数选择与加法 → 总线译码 → 指令 RAM ADB[3]，末段布线约 3.863 ns。工具报告 PR1014 时钟普通布线警告。

CoreMark Verilator CRC 通过，269334 周期。RTL 与 V4.3.1 仅 Git 版本注释不同。已完成综合、布局布线和位流生成。尚未对 V4.4 上板验证，V4.3.1 的指令区回读问题仍需在本版单独验证。

## 复现

运行 `./build.ps1 -V44`，CoreMark 回归运行 `./tools/release_v44/test_coremark.ps1`。布线报告位于 `build/v44_soc/impl/pnr/`。约束源文件为 `src/jtag/murax_tangnano4k_jtag_v44.cst`。
