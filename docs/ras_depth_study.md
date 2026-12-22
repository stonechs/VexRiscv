# RAS 深度与资源、时序

2026-12-17，基线 b520fbb。三级流水、全 Load 旁路、取指地址比较后移。使用同一 Gowin 工程和 27 MHz 约束，分别布线无 RAS、1 项、2 项。Dhrystone 使用链接松弛版，100 次。

| 指标 | 基线 | 1 项 RAS | 2 项 RAS |
|---|---:|---:|---:|
| Fmax MHz | 26.145 | 25.307 | 23.186 |
| 27 MHz setup slack ns | -1.211 | -2.477 | -6.092 |
| LUT | 1872 | 1856 | 2007 |
| ALU | 372 | 402 | 378 |
| FF | 1193 | 1255 | 1292 |
| BSRAM | 10 | 10 | 10 |
| Dhrystone 周期 | 61718 | 60318 | 60118 |
| DMIPS/MHz 估算 | 0.9222 | 0.9436 | 0.9467 |
| 按 Fmax 估算 DMIPS | 24.11 | 23.88 | 21.95 |

1 项比基线增加 62 FF，LUT 减少 16。2 项增加 99 FF、135 LUT。布局布线和逻辑映射也会影响 LUT 数量。1 项和 2 项 Fmax 分别下降 3.2% 和 11.3%。按各自 Fmax 估算，基线总吞吐量最高。

## 实现与路径

RAS 在执行级指令完成时更新，保存调用的 PC+4。Decode 识别 JALR x0, 0(x1/x5) 并预测栈顶，预测目标随指令传到 EX，与真实目标比较。错误时执行原有重定向。栈满覆盖最老项，空栈走原路径。预测目标的流水寄存器和比较逻辑增加资源与扇出。

基线及 1 项最差路径均从数据 RAM 经 RS1、加法和取指地址有效性高位寄存器。2 项最差路径从数据 RAM 经 RS1、加法及 PC 选择到指令 RAM 地址。每版仅一次布局布线，尚未做多种子或板级验证。

## 验证

三版 Dhrystone、JTAG、地址生成及取指有效性回归通过。1/2 项另用仿真注入错误预测目标，确认执行级纠正且 Dhrystone 通过。默认配置不启用 RAS。

构建使用 `script/jtag_port/build.ps1 -Harvard -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable -FastAddress -FastOperands -BranchStudy targetstatic -LoadBypassStudy none -LoadSelectStudy legacy -FetchValidStudy retime -RasDepth <0|1|2>`。回归使用 `script/harvard/test_fast_paths.ps1 -BranchStudy targetstatic -LoadBypassStudy none -LoadSelectStudy legacy -FetchValidStudy retime -RasDepth <0|1|2>`。松弛版用 `tests/dhrystone/build.ps1 -Iterations 100 -Relax` 生成，按 profile_bubbles.ps1 流程统计。日志位于 build/build_ras*.log、build/test_ras*.log、build/profile_ras*。

## 1 项 RAS 的 O3 内联实验

2026-12-17，使用相同 RAS1 RTL，RV32I，开启链接松弛和 GCC -O3，允许内联。保留 -fno-builtin、关闭 GP 松弛。默认 O2 构建保持原样。

| 配置 | 100 次周期 | 完成指令 | 空洞 | DMIPS/MHz |
|---|---:|---:|---:|---:|
| O2、禁内联、松弛 | 60318 | 57915 | 2403 | 0.9436 |
| O3、允许内联、松弛 | 47120 | 45717 | 1403 | 1.2079 |

按 100×10^6 / (周期×1757) 换算。O3 比 O2 每 MHz 提高约 28.0%。200 次 O3 仿真为 94220 拍，较 100 次多 47100 拍。按原布线 Fmax 25.307 MHz 估算约 30.57 DMIPS。RTL 仿真校验通过，未上板。编译选项改变了指令序列与内联行为，跨编译选项比较需保留这些条件。

复现使用 `tests/dhrystone/build.ps1 -Iterations 100 -Relax -O3`，输出至 build/dhrystone/relax/o3/run-100。仿真日志见 build/profile_ras1_o3.log 和 build/profile_ras1_o3_200.log。

## O3 禁内联对照

同一 RAS1 RTL、RV32I 和链接松弛，加入 GCC -fno-inline。

| 配置 | 100 次周期 | 完成指令 | 空洞 | DMIPS/MHz |
|---|---:|---:|---:|---:|
| O3 允许内联 | 47120 | 45717 | 1403 | 1.2079 |
| O3 禁内联 | 60219 | 57816 | 2403 | 0.9451 |

禁内联后每 MHz 性能降低约 21.8%。按 25.307 MHz 估算约 23.92 DMIPS。RTL 仿真通过，200 次为 120419 拍，未上板。

使用 `tests/dhrystone/build.ps1 -Iterations 100 -Relax -O3 -NoInline`，输出至 build/dhrystone/relax/o3/noinline/run-100。
