# V4.4.1 紧凑 JTAG 与布局约束

基于 area 分支 V4.4，CPU 分组范围收紧为 R[2:19]C[5:31]，RAM 固定位置和板级引脚保持不变。增加两条 36 ns 最大时延约束，分别为数据 RAM DO → 指令 RAM ADB、数据 RAM DO → 取指 PC 寄存器 CE。

## JTAG 裁剪

USER2 从 80 位缩至 32 位。位 7:0 为状态，23:8 为当前 CPU 最后流水级 PC 低 16 位，31:24 为 Mailbox 序号。移除独立的 32 位提交 PC 保持寄存器，扫描时直接捕获低 16 位。停顿时可捕获停顿流水级的 PC。

USER1 地址 0x3000 为只读 Mailbox 数据窗口，运行时可读取。RAM 访问仍需保持 CPU。Mailbox 数据与 USER2 序号分次读取，存在跨更新的可能。主机使用 murax_compact_debug.py 或交付件 read_debug.ps1。

## 构建结果

Gowin 1.9.11.03 Education，GW1NSR-4C，布局 2、布线 1，27 MHz 时钟约束。

| 指标 | V4.4 | V4.4.1 |
| --- | ---: | ---: |
| 工具 Fmax | 27.194 MHz | 27.418 MHz |
| LUT / FF / ALU | 1842 / 854 / 306 | 1853 / 760 / 306 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |

RAM→ADB 最大时延 slack −0.471 ns，RAM→PC CE +1.862 ns。ADB 的 36 ns 约束尚未满足。普通时钟 WNS +0.316 ns。52 个改名的 CPU ALU 约束已通过布线后模式及输入函数核对。工具报告 PR1014 时钟布线警告。

## 验证与复现

综合、布线、位流生成通过。定向 RTL 与主机测试通过，CoreMark Verilator CRC 通过，269334 周期。尚未上板验证。

运行 ./build.ps1 -V441，报告位于 build/v441_soc/impl/pnr/。运行 ./tests/compact_user2/test.ps1 进行定向测试，运行 ./script/release_v441/test_coremark.ps1 进行 CoreMark 回归。
