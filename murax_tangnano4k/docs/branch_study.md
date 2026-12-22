# 分支跳转优化实验分析

## 基线与方法

2026-12-17，基线 3237a3b。Tang Nano 4K，双 RAM、三级流水、选择性旁路、快速地址及预译码操作数，pipelineDBus=false。所有实验分别从同一配置生成 RTL，保持相同固件、27 MHz 约束和 Gowin 工具。

Dhrystone 使用 RV32I，100 次，DMIPS/MHz = 100 × 10^6 / 周期 / 1757。Fmax 根据布线后最差 setup slack 和 27 MHz 周期折算。每项使用一次布局布线结果，未上板。

## 测量结果

| 方案 | 周期 | DMIPS/MHz | Fmax MHz | 27 MHz slack ns | LUT | ALU | FF |
|---|---:|---:|---:|---:|---:|---:|---:|
| 基线 | 73,116 | 0.7784 | 27.114 | +0.156 | 1639 | 311 | 1113 |
| JAL Decode 提前跳转 | 73,016 | 0.7795 | 26.781 | -0.303 | 1657 | 342 | 1114 |
| PC 目标提前计算 | 73,116 | 0.7784 | 27.743 | +0.992 | 1667 | 342 | 1143 |
| 取指提前请求 | 73,516 | 0.7742 | 25.907 | -1.562 | 1677 | 316 | 1213 |
| 静态后向预测 | 68,318 | 0.8331 | 25.195 | -2.654 | 1716 | 342 | 1115 |
| JALR 独立加法 | 73,116 | 0.7784 | 27.009 | +0.013 | 1602 | 341 | 1113 |

各版均使用 10 块 BSRAM。按各自 Fmax 推算，基线约 21.11 DMIPS，目标预计算约 21.60，静态预测约 20.99。27 MHz 时序未满足的版本不能保证在该频率可靠运行。

## 各项分析

### JAL Decode 提前跳转

在 Decode 用 PC + J 立即数发跳转，执行级保留链接寄存器写入并取消重复重定向。100 次仅少 100 拍，与此前统计的 100 次 JAL 相符。布线频率略降，收益有限。

### PC 目标提前计算

在 Decode 计算条件分支和 JAL 的 PC 相对目标，Execute 仍判断条件并处理 JALR。跳转确认时间未提前，周期不变。布线 Fmax 从 27.114 提升到 27.743 MHz，增加 28 LUT、31 ALU、30 FF。关键路径仍经过执行相关逻辑到指令 RAM 地址。此版最适合继续评估时序。

### 取指提前请求

使用已有 HarvardEarlyIBusPlugin，在下游停顿时允许发出一次请求，保留请求标记和响应 FIFO，刷新时丢弃旧响应。基线的跳转刷新已允许目标当拍发请求。实验版增加 400 拍，布线 Fmax 降至 25.907 MHz。进一步分析多出的周期需逐拍对齐请求和退休轨迹。

### 静态后向预测

启用上游 STATIC，JAL 和后向条件分支在 Decode 预测跳转，错误预测由 Execute 修正。周期减少 6.56%，等频吞吐提高约 7.0%。Fmax 降至 25.195 MHz，27 MHz 时序未满足。后续可尝试将预测目标计算与取指控制解耦，并测量误预测次数。

### JALR 独立加法

并行计算 RS1 + I 立即数和 PC 相对目标，再选择目标。JALR 仍在 Execute 重定向，周期保持不变。频率接近基线，LUT 减少 37，ALU 增加 30。要提前执行 JALR 还需处理 RS1 依赖和旁路。

## 验证与复现

五项实验的 Dhrystone、JTAG 同步仿真、32,768 组地址向量和主机单测均通过。每项报告位于 build/jtag_harvard_three_stage_alu_fast_addr_sel_study_模式_no_uart/impl/pnr/。日志位于 build/study_模式.log 和 build/test_study_模式.log。

~~~powershell
foreach ($mode in 'jal','target','redirect','static','jalr') {
  .\script\jtag_port\build.ps1 -Harvard -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable -FastAddress -FastOperands -BranchStudy $mode
  .\script\harvard\test_fast_paths.ps1 -Variant Both -BranchStudy $mode
}
~~~

建议先保留基线，复测目标预计算版的布线稳定性。静态预测值得继续缩短关键路径。各方案尚未组合测试，板上运行结果尚未验证。
