# V3.0.1 分支预测与 Load 旁路

当前版本命名为 V3.0.1。默认构建使用 `./build.ps1`，CoreMark 测试使用 `./tools/release_v301/test_coremark.ps1`。V3.0.0 配置可用 `./build.ps1 -V293` 重建。

## Goal
- Hypothesis: 静态分支预测和 Load 快速旁路可减少流水线停顿。
- Question this experiment should answer: V3.0.0 的 CoreMark、资源及布线频率如何变化？

## Baseline
- Repository: D:\2026work\Vex\murax_tangnano4k
- Base ref: V3.0.0
- Base commit: d43a4c1da705479b8ec1d639c065c10d70914ef0
- Experiment mode (detached / long-lived branch): Branch
- Started (local time): 2026-12-18 23:41:07 -05:00

## Changes
- 启用静态后向分支预测，保留 decode firing 握手修正。
- 启用 LB/LBU/LH/LHU/LW 格式化结果 MEM→EX 旁路。
- 保留原始 cmd.ready、两拍移位、ALU 和写回缓冲旁路。所有生成物位于实验工作树。

## Build and test
| Type | Exact command | Result |
|---|---|---|
| Build | `./tools/experiment_static_load/build.ps1` | Gowin 综合、布线、明文网表生成通过 |
| Test | `./tools/experiment_static_load/test_coremark.ps1` | Verilator CRC PASS |
| Test | `tools/release_v293/test.ps1 -Boot` 与 `tools/harvard/test_v28_pipeline.ps1` 指定实验 RTL | Boot、流水回归通过 |

## Measurements
| Metric | Baseline | Experiment | Method |
|---|---:|---:|---|
| LUT | 1810 | 1989 | Gowin 1.9.11.03 |
| FF | 1199 | 1230 | Gowin |
| ALU | 309 | 339 | Gowin |
| BSRAM / DSP | 8 / 2 | 8 / 2 | Gowin |
| Fmax | 27.063 MHz | 23.308 MHz | 27 MHz 约束，单次布线 |
| Setup slack | +0.087 ns | -5.866 ns | 27 MHz |
| CoreMark cycles | 322380 | 269334 | Clang O3 LTO，2 KiB 单次 RTL CRC |
| CoreMark/MHz | 3.1019 | 3.7129 | 同一编译配置 |
| Dhrystone 100 cycles | 44020 | 41122 | RTL |
| 计时窗口周期 | 322379 | 269333 | Verilator，定时器读取握手之间 |
| 完成指令 | 250891 | 250891 | 最后一级 `memory_arbitration_isFiring` |
| 空泡周期 | 71488 | 18442 | 窗口周期减完成指令 |
| IPC | 0.77825 | 0.93153 | 完成指令 / 窗口周期 |
| CPI | 1.28494 | 1.07351 | 窗口周期 / 完成指令 |

IPC 复现使用 `./tools/release_v293/build.ps1 -GenerateOnly`，随后依次运行 `./tools/experiment_static_load/test_ipc.ps1 -Baseline` 和 `./tools/experiment_static_load/test_ipc.ps1`。两版 CRC 均通过。窗口计数与固件计时值相差 1 拍。空泡包含停顿和冲刷等无指令完成周期。

## Conclusion
- Result: CoreMark/MHz 提升约 19.7%，Fmax 降低 3.755 MHz，未满足 27 MHz。
- Limitations / uncertainty: 两项优化同时启用，无法单独归因。每版仅布线一次，未上板。CoreMark 为短测，未满足官方 10 秒要求。
- Follow-up: 可分开测试预测与 Load 旁路以判断各自收益。

## Archive
- Commit: 本记录随实验代码提交。
- Branch or tag: `exp/v300-static-load-20261218`
- Kept outputs: `build/exp_static_load_soc/`、`build/exp-static-load-*.log`，构建产物为本地忽略文件。
