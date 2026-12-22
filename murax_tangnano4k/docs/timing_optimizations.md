# RAS 单项时序优化实验

2026-12-17，基于 `0cd8c90`。使用三级流水、I/D RAM 分离、数据旁路、单项 RAS，保持数据通路流水级数不变。每次只启用一项优化。

## 实验结果

Gowin GW1NSR-4C，27 MHz 约束，Gowin 综合和布局布线结果。LUT 与 ALU 分列，所有版本均使用 10/10 块 BSRAM。

| 方案 | Fmax MHz | Setup slack ns | LUT | ALU | FF | Dhrystone DMIPS/MHz |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 基线 | 25.307 | -2.477 | 1856 | 402 | 1255 | 1.2079 |
| Load 末级选择 | 23.850 | -4.891 | 1984 | 402 | 1255 | 1.2079 |
| JALR 分组加法 | 18.515 | -16.972 | 1960 | 408 | 1256 | 1.2079 |
| 顺序取指 PC 分组递增 | 23.449 | -5.608 | 1949 | 402 | 1255 | 1.2079 |
| RAS 目标直接校验 | 23.541 | -5.441 | 1909 | 409 | 1226 | 1.2079 |

统一使用 RV32I、GCC `-O3 -mrelax`、允许内联，100 次 Dhrystone。RTL 仿真计时均为 47,120 拍，退休 45,717 条，空洞 1,403 拍。按 Dhrystone 2.1 的 1757 次/秒每 DMIPS 换算。结果不代表实板测量。单项改动未改变该测试的周期数。

## 实现与关键路径

- Load 末级选择将已格式化的 MEM 写回数据放在 RS1/RS2 选择的最后一级，覆盖字节、半字和字读取。LUT 增加 128。关键路径从数据 RAM 经 RS1、JALR 目标和取指地址到指令 RAM。
- 基线已有独立的 JALR 目标加法。实验将其改成四组 8 位加法并计算组间进位。关键路径仍从数据 RAM 经 RS1、JALR 进位链到取指地址校验，LUT 增加 104，布线频率明显下降。
- PC 实验将顺序递增拆成 8 位组，组间使用低位与归约产生进位。LUT 增加 93，关键路径转为数据 RAM 经 RS1、JALR 目标到指令 RAM。
- RAS 实验取消随指令传递的 32 位预测目标快照，使用当前栈顶校验规范 RET。若译码时有更老的指令更新 RAS，则保守触发恢复。FF 减少 29，LUT 增加 53。关键路径经过数据 RAM、RS1、ALU 加法、取指 PC 选择到指令地址有效逻辑。
- 基线关键路径经过数据 RAM、RS2 选择、`PredecodedSrcPlugin_sumExtended`、取指 PC 递增和指令地址有效逻辑。优先检查 Load 到操作数、ALU 与取指控制之间的组合路径。

## 布局选项

本机 Gowin Tcl 不支持 `set_option -seed 2`。虽然帮助列出更多布局值，该器件工程实际接受 `-place_option` 0、1、2。基线三次分别得到 25.307、24.499、24.499 MHz。此项为布局策略对照，无法据此推断随机种子的分布。选项 3、4 被工具拒绝。

## 复现与验证

在仓库根目录运行以下命令。将 `load` 换成 `none`、`jalr`、`pc` 或 `ras` 可分别构建。

```powershell
./script/jtag_port/build.ps1 -Harvard -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable -FastAddress -FastOperands -BranchStudy targetstatic -LoadBypassStudy none -FetchValidStudy retime -RasDepth 1 -TimingOpt load
./script/harvard/test_fast_paths.ps1 -RasDepth 1 -FetchValidStudy retime -BranchStudy targetstatic -TimingOpt load
```

五版 RTL 回归、JTAG、取指有效性、地址生成、强制 RAS 恢复和主机测试通过。JALR 另通过 1000 个加法向量；Load 另通过 LB/LBU/LH/LHU/LW 后紧接 ADD/JALR 的定向测试。布线报告位于各版本 `build/.../impl/pnr`。未进行单板下载或测试。
