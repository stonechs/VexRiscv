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

## Load 旁路限制实验

基线 da058a5 开放所有 Load 的 MEM→EX 快速旁路。实验分别限制消费端分支/JALR、限制生产端仅 LW，并测试组合。未增加流水级。

| 方案 | Fmax MHz | 27 MHz setup slack ns | LUT | 周期 | DMIPS/MHz |
|---|---:|---:|---:|---:|---:|
| 原始全 Load 旁路 | 22.326 | -7.753 | 1778 | 65518 | 0.8687 |
| 1 分支/JALR 等待 | 22.739 | -6.940 | 1771 | 68018 | 0.8368 |
| 3 仅 LW 快速旁路 | 23.510 | -5.498 | 1801 | 67618 | 0.8417 |
| 1 + 3 | 24.083 | -4.486 | 1757 | 68018 | 0.8368 |
| 原始 ALU 专用快速旁路 | 27.020 | +0.027 | 1690 | 68318 | 0.8331 |

各版 FF 1175、ALU 372、BSRAM 10。Fmax 从 Gowin 布线 setup slack 换算，DMIPS/MHz 从相同 Dhrystone 周期换算。按各自 Fmax 折算，三个变体约 19.03、19.79、20.15 DMIPS，ALU 专用版约 22.51 DMIPS。未上板。

构建命令对 branchguard、lwonly、both 分别执行：

```powershell
.\tools\jtag_port\build.ps1 -Harvard -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable -FastAddress -FastOperands -BranchStudy targetstatic -LoadBypassStudy <mode>
.\tools\harvard\test_fast_paths.ps1 -Variant Both -BranchStudy targetstatic -LoadBypassStudy <mode>
```

各版 Dhrystone、JTAG RTL、32768 组地址向量和主机测试均通过。日志为 build/build_<mode>.log 和 build/test_<mode>.log。三个变体最差路径仍从数据 RAM 到指令 RAM 地址。限制消费端后静态时序仍可报告经过旁路选择和取指的组合路径。继续优化需核对映射后的实际门级路径。

## Load 直连末级与独热选择

基线 8dca769，保留仅 LW 快速旁路及分支/JALR 等待。对比直接将原始 LW 数据接到末级选择，以及各来源互斥掩码 OR。两版均不增加流水级。

| 方案 | Fmax MHz | 27 MHz slack ns | LUT | FF | Dhrystone 周期 | DMIPS/MHz |
|---|---:|---:|---:|---:|---:|---:|
| 原版 | 24.083 | -4.486 | 1757 | 1175 | 68018 | 0.8368 |
| 末级 MUX | 24.712 | -3.429 | 1798 | 1175 | 68018 | 0.8368 |
| 独热 OR | 22.625 | -7.162 | 1762 | 1175 | 68018 | 0.8368 |

ALU 372，BSRAM 10。Fmax 按 Gowin setup slack 换算。末级 MUX 最差路径从 loader hold 控制出发，经 RS1、加减法进入后续逻辑。独热版从 Decode/EX 指令寄存器出发，经选择控制和 RS1 到 D-Bus 地址。两版均未满足 27 MHz 约束。

两版 Dhrystone、JTAG、32768 地址向量、主机测试及紧邻 LW→ADD 定向仿真通过。未上板。

构建和测试分别使用 `-LoadBypassStudy both -LoadSelectStudy finalmux` 或 `-LoadBypassStudy both -LoadSelectStudy onehot`，其余参数沿用基线。日志位于 build/build_<mode>.log 和 build/test_<mode>.log。

末级 MUX 有小幅布线频率收益，独热版控制路径较长。建议保留末级 MUX 作为后续实验基线，原始 ALU 专用旁路版仍达到 27.020 MHz。

## 采用 Load 直连末级

当前 `-LoadBypassStudy both` 默认选择 `finalmux`，显式指定 `legacy` 或 `onehot` 可复现实验。重新构建和布线得到 Fmax 24.712 MHz，Dhrystone 68018 拍，回归通过。27 MHz 约束未满足，未上板。节点分析见 [时序报告](docs/load_finalmux_timing.md)。

## Loader、Load 就绪与分组比较实验

基线 28847d8，采用 Load 直连末级 MUX。保持原有三级流水。hold 方案等待 SoC 复位传播后授予 Loader RAM 所有权，CPU 侧握手去除 loaderHold 门控。ready 方案以有效响应和未冲刷状态判断旁路数据可用。compare 方案将分支大小比较拆为四组 8 位并行比较并分层合并。combo 使用三项。

| 配置 | Fmax MHz | 27 MHz slack ns | LUT | ALU | FF | Dhrystone 周期 |
|---|---:|---:|---:|---:|---:|---:|
| 基线 | 24.712 | -3.429 | 1798 | 372 | 1175 | 68018 |
| hold | 24.454 | -3.856 | 1815 | 372 | 1179 | 68018 |
| ready | 24.224 | -4.244 | 1786 | 372 | 1175 | 68018 |
| compare | 24.603 | -3.608 | 1828 | 410 | 1175 | 68018 |
| combo | 22.847 | -6.733 | 1838 | 410 | 1179 | 68018 |

BSRAM 均为 10。Fmax 由布线 setup slack 换算。hold 和 ready 的最差路径转为 EX→MEM 指令寄存器到取指 BSRAM；compare 从 Decode→EX 指令寄存器到取指 BSRAM。combo 布线最差。

四版 Dhrystone、JTAG、地址向量和主机测试通过。compare/combo 的 40016 组有符号和无符号分支比较通过，hold/combo 的板级包装仿真验证了复位、RAM 授权、写入与释放顺序。未上板。hold/combo 依赖该板级复位与授权协议，独立使用 SoC 时需保持相同约定。

复现构建使用现有 targetstatic、LoadBypassStudy both 配置，加 `-TimingStudy hold|ready|compare|combo`。测试使用 `tools/harvard/test_fast_paths.ps1 -Variant Both -BranchStudy targetstatic -LoadBypassStudy both -TimingStudy <mode>`。日志在 build/build_<mode>.log、build/rebuild_<mode>.log、build/test_<mode>.log 和 build/test_final_<mode>.log。

本次单次布局布线结果均未超过基线。保留基线作为当前推荐配置。不同布局种子可能改变排序，尚未做多种子测试。

## 分支决策与取指 PC 反馈实验

基线 69247ac 的默认配置，Load 直连末级。flat 将跳转优先选择与顺序 PC 选择合为一层掩码。decision 将分支 funct3 决策改为相等/大小选择及取反。combo 合并两项。保持三级流水。

| 方案 | Fmax MHz | 27 MHz slack ns | LUT | ALU | Dhrystone 周期 |
|---|---:|---:|---:|---:|---:|
| 基线 | 24.712 | -3.429 | 1798 | 372 | 68018 |
| flat | 24.463 | -3.841 | 1773 | 372 | 68018 |
| decision | 23.356 | -5.778 | 1766 | 372 | 68018 |
| combo | 23.766 | -5.040 | 1738 | 372 | 68018 |

各版 FF 1175，BSRAM 10。Fmax 按布线 setup slack 换算。flat 最差路径由 Decode→EX 指令寄存器到指令 RAM 地址。combo 最差路径到取指地址有效寄存器。单次布线未超过基线，flat 节省 25 LUT。

三版 Dhrystone、JTAG、地址向量和主机测试通过。flat/combo 的 10000 组 PC 优先级测试通过，decision/combo 的 40016 组分支比较通过。测试台修正了 Icarus force 位选和减法控制初值。未上板。

复现时在原 targetstatic、LoadBypassStudy both 构建命令后加入 `-PcFeedbackStudy flat|decision|combo`，测试脚本使用相同参数。日志 build/build_<mode>.log、build/test_<mode>.log。保留默认版本，实验分支独立保存。

## 取指地址有效性检查实验

基线 49ee6d4，三级流水、I/D RAM 分离、targetstatic、Load 末级 MUX。保持响应拍数与 CPU 数据通路级数不变。mask 用高位相等判断替代上下界比较。split 分别寄存高位、中位和对齐判断，响应端合并。retime 先寄存 PC 高位与对齐结果，再比较区域。combo 在原分支 PC 反馈组合上叠加 split 或 retime。

| 方案 | 布线 Fmax MHz | 27 MHz setup slack ns | LUT | ALU | FF | BSRAM | Dhrystone 周期 |
|---|---:|---:|---:|---:|---:|---:|---:|
| 基线 | 24.712 | -3.429 | 1798 | 372 | 1175 | 10 | 68018 |
| mask | 24.711 | -3.429 | 1798 | 372 | 1175 | 10 | 68018 |
| split | 24.093 | -4.468 | 1776 | 372 | 1176 | 10 | 68018 |
| retime | 27.016 | 0.023 | 1784 | 372 | 1193 | 10 | 68018 |
| split + PC combo | 24.205 | -4.277 | 1786 | 372 | 1176 | 10 | 68018 |
| retime + PC combo | 24.004 | -4.622 | 1785 | 372 | 1193 | 10 | 68018 |

Fmax 取 Gowin 布线报告，基线沿用前次记录的舍入值。retime 比基线提高约 9.3%，增加 18 个 FF，减少 14 个 LUT。Dhrystone 均为约 0.8368 DMIPS/MHz。retime 最差路径从 execute_to_memory_INSTRUCTION_8 经操作数选择、加法及 PC 选择到指令 RAM 地址，数据延迟 36.971 ns。第二条路径到地址有效性寄存器，slack 0.212 ns。与 PC combo 叠加后没有保持频率收益。

各版 Dhrystone、JTAG、32768 组地址生成、10007 组取指有效性和主机测试通过。PC combo 另通过 10000 组 PC 优先级与 40016 组分支比较测试。未上板。retime 仅在 RAM 区域大小为满足约束的二次幂时启用，默认配置保持原样。27 MHz 仅有 0.023 ns 正裕量，单次布线结果不足以确认稳定裕量。

构建沿用 -Harvard -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable -FastAddress -FastOperands -BranchStudy targetstatic -LoadBypassStudy both，增加 -FetchValidStudy mask|split|retime。组合另加 -PcFeedbackStudy combo。测试使用 tools/harvard/test_fast_paths.ps1 -BranchStudy targetstatic -LoadBypassStudy both -FetchValidStudy <mode>，组合另加 -PcFeedbackStudy combo。日志见 build/build_<mode>.log 和 build/test_<mode>.log，组合日志名为 split_combo、retime_combo。

## 地址比较后移与全 Load 旁路

基线 2ec6af2 的 retime，恢复所有 Load 的 MEM→EX 旁路并取消分支/JALR 消费端限制。使用 legacy 旁路选择，保持三级流水和取指响应拍数。

| 配置 | 布线 Fmax MHz | 27 MHz setup slack ns | LUT | ALU | FF | BSRAM | 周期 | DMIPS/MHz | 按 Fmax 估算 DMIPS |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 仅 LW，分支/JALR 等待 | 27.016 | +0.023 | 1784 | 372 | 1193 | 10 | 68018 | 0.8368 | 22.61 |
| 全 Load 旁路 | 26.145 | -1.211 | 1872 | 372 | 1193 | 10 | 65518 | 0.8687 | 22.71 |

全旁路周期减少 3.68%，Fmax 降低 3.22%，估算吞吐量提高约 0.47%。全旁路最差路径从数据 RAM DO[7] 经 RS1 选择、加法和取指 PC 到地址高位寄存器。27 MHz 未满足时序。单次布线差异不足以确认稳定收益，未上板。

构建使用 `tools/jtag_port/build.ps1 -Harvard -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable -FastAddress -FastOperands -BranchStudy targetstatic -LoadBypassStudy none -LoadSelectStudy legacy -FetchValidStudy retime`。测试使用 `tools/harvard/test_fast_paths.ps1 -BranchStudy targetstatic -LoadBypassStudy none -LoadSelectStudy legacy -FetchValidStudy retime`。Dhrystone、JTAG、32768 地址、10007 取指有效性和主机测试通过。日志见 build/build_retime_full.log、build/test_retime_full.log。
