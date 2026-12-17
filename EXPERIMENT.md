# 目标预计算和静态预测组合

组合版布线 Fmax 约 25.00 MHz，Dhrystone 0.8331 DMIPS/MHz，RTL 回归通过。详见 [分析](docs/target_static.md)。

## Load MEM→EX 快速旁路实验

- 基线 `4bde12a`，目标预计算、静态预测、取指 PC 独热选择，三级流水。
- 假设开放 Load 结果旁路可减少紧邻依赖停顿。仅在 MEM 能完成时，将格式化结果旁路至 EX；保留普通 ALU 和写回缓冲旁路。
- 构建命令 `./tools/jtag_port/build.ps1 -Harvard -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable -FastAddress -FastOperands -BranchStudy targetstatic`。
- 测试命令 `./tools/harvard/test_fast_paths.ps1 -Variant Both -BranchStudy targetstatic`。Dhrystone、JTAG、32768 组地址向量及主机测试通过。

| 指标 | 基线 | 实验 |
|---|---:|---:|
| 27 MHz setup slack | +0.027 ns | −7.753 ns |
| 布线 Fmax | 27.020 MHz | 22.326 MHz |
| LUT / ALU / FF / BSRAM | 1690 / 372 / 1175 / 10 | 1778 / 372 / 1175 / 10 |
| Dhrystone 100 次周期 | 68318 | 65518 |
| DMIPS/MHz | 0.8331 | 0.8687 |

Fmax 由 27 MHz 约束的 setup slack 换算，DMIPS/MHz 按相同 Dhrystone 计分方法由周期换算。最差路径从数据 RAM 输出进入 EX 操作数选择和后续运算。按各自 Fmax 折算约 22.51 与 19.40 DMIPS。未上板，实际板级频率未测。日志在 `build/load_mem_ex_build.log` 和 `build/test_load_mem_ex.log`。

紧邻依赖的定向 RTL 仿真中，基线 C72 的 ADD 停顿，C73 完成 EX；实验版 C72 已完成 EX。两版结果均正确。实验版关键路径由数据 RAM 经 EX 操作数选择进入运算逻辑。
