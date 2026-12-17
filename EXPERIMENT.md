# Experiment record: v21-timing

## Goal
- Hypothesis: 合并加减法进位链可在不增加数据通路拍数的情况下满足 27 MHz。
- Question this experiment should answer: 恢复旁路后能否满足 27 MHz 布线时序。

## Baseline
- Repository: D:\2026work\Vex\murax_tangnano4k
- Base ref: HEAD
- Base commit: 7062b399ce4afeec4714f663177610837bc66423
- Experiment mode (detached / long-lived branch): Branch
- Started (local time): 2026-12-16 20:53:48 -05:00

## Changes
- 恢复 V1.1 数据旁路。新增组合加减法进位实现和 V2.1 生成入口，保持流水级与总线配置。
- 上游 baf7dc82 使用独立归档副本构建，所有实验输出保存在本工作树。

## Build and test
| Type | Exact command | Result |
|---|---|---|
| Build | ./tools/jtag_port/build.ps1 -V21 | SBT、Gowin 综合布线和位流成功 |
| Package | ./tools/release_v21/package_v21.ps1 -SkipBuild | 29 项文件哈希 |
| Test | ./tools/jtag_port/test.ps1 -V21；交付 RTL Dhrystone 100 次；独立 Gowin 重建 | PASS，87,720 拍，10,000 组算术通过，Fmax 27.058 MHz |

## Measurements
| Metric | Baseline | Experiment | Method |
|---|---:|---:|---|
| Fmax MHz | 26.575 | 27.058 | Gowin 布线 STA，27 MHz 约束 |
| Setup slack ns | -0.592 | +0.080 | Gowin timing_paths |
| LUT | 1542 | 1531 | Gowin PnR |
| ALU | 264 | 264 | Gowin PnR |
| FF | 1010 | 1010 | Gowin PnR |
| BSRAM | 6 | 6 | Gowin PnR |

其他独立布线试验使用分离加减法得到 25.105 MHz，8 位分段进位得到 21.495 MHz，组合总线 ready 改写得到 27.003 MHz。选用单条进位链。

## Conclusion
- Result: 达到 27 MHz 约束，保留原数据通路拍数。
- Limitations / uncertainty: +0.080 ns 余量很小，PR1014 警告仍在，未写单板。
- Follow-up: 单板运行及实测时钟需另行验证。

## Archive
- Commit: 见 exp/v21-timing 的最新提交
- Branch or tag: exp/v21-timing
- Kept outputs: dist/V2.1；试验综合报告保存在 build/ 下。
