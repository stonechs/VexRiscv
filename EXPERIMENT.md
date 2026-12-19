# 无范围检查版恢复串行总线地址命中

## 基线与修改

基线 `d1c8d3a` 为无 CPU 取指范围检查版。关闭 V3.1 的并行总线命中计算，恢复先计算完整数据地址，再通过地址映射判断 RAM 和 APB 命中。保留 Loader 保护和取指对齐检查。

## 验证

| 命令 | 结果 |
|---|---|
| `./tools/experiment_serial_hits/build.ps1` | Gowin 综合布线通过，27 MHz 时序未满足 |
| `./tools/experiment_serial_hits/test_hits.ps1` | 10008 组地址命中测试通过 |
| `./tools/release_v31/test_coremark.ps1` | Verilator CRC 通过，269334 拍 |
| `./tools/test_bus_loader_guard.ps1` | Loader guard 和 JTAG 回归通过 |

## 结果

| 指标 | V3.1 | 无取指范围检查 | 再关闭并行命中 |
|---|---:|---:|---:|
| Fmax | 27.262 MHz | 24.840 MHz | 24.247 MHz |
| 27 MHz WNS | +0.356 ns | -3.221 ns | -4.205 ns |
| LUT | 2033 | 2042 | 2052 |
| FF | 1230 | 1211 | 1211 |
| ALU | 353 | 353 | 339 |
| BSRAM / DSP | 8 / 2 | 8 / 2 | 8 / 2 |
| CoreMark 周期 | 269334 | 269334 | 269334 |

Fmax 按 Setup 裕量换算。串行版最差路径从数据 RAM 经 RS1/RS2、加法、总线命中、取指使能相关逻辑到寄存器堆地址输入 ADB[9]。

## 结论

本次关闭并行命中后 ALU 减少 14 个，LUT 增加 10 个，Fmax 比无范围检查版低 0.593 MHz。建议保留 V3.1 的并行命中。尚未上板。

## 归档

分支 `exp/v31-no-bounds-serial-hit-20261219`。输出保留在本工作树 `build/`。
