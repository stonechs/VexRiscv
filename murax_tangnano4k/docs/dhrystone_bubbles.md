# Dhrystone 流水空洞分析

2026-12-17，基线 91dd9b7。三级流水，取指地址比较后移，仿真运行 Dhrystone 100 次。对比全 Load MEM→EX 旁路和仅 LW 旁路且分支/JALR 等待两版。RTL 仿真，不含板级测量。

## 统计口径

以末级 MEM 的 `arbitration.isFiring` 作为指令完成，计时窗口使用 Dhrystone 的两次计时器读取。每拍没有末级完成即为空洞。首尾各有 1 拍窗口边界空洞。比较两个版本时逐条核对完成 PC 和指令，序列一致。按相邻完成间隔计数，多个并行停顿信号不可直接相加。

| 配置 | 周期 | 完成指令 | 空洞 | 空洞占比 | CPI |
|---|---:|---:|---:|---:|---:|
| 全 Load 旁路 | 65518 | 59815 | 5703 | 8.704% | 1.0953 |
| 仅 LW + 分支/JALR 等待 | 68018 | 59815 | 8203 | 12.060% | 1.1371 |

## 全旁路版剩余空洞

| 场景 | 空洞拍数 |
|---|---:|
| JALR 跳转，非 RET 形式 | 1900 |
| RET 形式（JALR x0, x1/x5, 0） | 1700 |
| 静态预测后向跳转，实际顺序执行 | 701 |
| 静态预测顺序执行，实际前向跳转 | 700 |
| 轻量移位器自身停顿 | 500 |
| 移位结果到后续 ALU 的数据相关等待 | 200 |
| 窗口首尾 | 2 |

分类按相邻完成指令的 PC、指令编码及执行级信号推断。静态预测对条件分支使用立即数符号。该次样本中 JALR 和预测失误各对应一拍空洞。轻量移位器仍为默认实现。200 拍移位相关等待观察到执行级源寄存器 hazard。具体成对指令与采样信号见分析脚本输出。

## 旁路收益

两版之间恰有 2500 组 Load→条件分支在受限版多一拍。按 Load 编码为 LBU 2100 组、LW 400 组。一次实际仿真中，地址 80000784 的 LBU x15,0(x10) 后接 80000788 的 BNE，受限版在两条指令完成之间插入一拍，全旁路版连续完成。

## 复现

使用 `script/jtag_port/build.ps1` 的 Harvard、ThreeStage、AluOnlyMemoryBypass、FastFetchEnable、FastAddress、FastOperands、BranchStudy targetstatic 和 FetchValidStudy retime 参数。全旁路使用 LoadBypassStudy none、LoadSelectStudy legacy。受限版使用 LoadBypassStudy both、LoadSelectStudy finalmux。先用现有 Dhrystone 构建脚本生成 100 次测试及 lane 文件。

运行 `script/harvard/profile_bubbles.ps1 -GeneratedDir <RTL生成目录> -LaneDir <lane文件目录> -OutputDir <输出目录>`。分别对两版运行后，执行 `python -B script/harvard/analyze_bubbles.py <全旁路bubbles.csv> --compare <受限版bubbles.csv>`。CSV 包含每拍末级及执行级指令和停顿信号。
