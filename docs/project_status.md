# 项目状态

## 2026-12-17 V2.3 正式版本

采用三级流水、简单 ALU 与写回缓冲旁路、8 KiB 指令 RAM 和 4 KiB SP 数据 RAM。已生成 [V2.3 交付件](../dist/V2.3/README.md)。Dhrystone RTL 仿真为 52,019 拍，1.0941 DMIPS/MHz。布线 Fmax 27.029 MHz，余量仅 0.041 ns。访存、加载边界及 JTAG 仿真通过。尚未进行单板验证。见 [V2.3 配置](official_v23.md)。



## V2.2 交付

已生成 [dist/V2.2](../dist/V2.2/README.md)，包含 Gowin 工程、位流、下载与调试脚本、Dhrystone 固件及 SHA256 清单。交付件在独立副本中重建得到 25.361 MHz，Dhrystone RTL 仿真为 50,919 拍。校验值、工程路径和脚本语法检查通过。位流尚未写入单板。

## 2026-12-17 V2.2 正式三级流水

正式版本定为 V2.2，构建与测试使用 `-V22` 或 `-Optimized`。默认 JTAG 构建采用三级流水、独立 I/D RAM、完整数据旁路、单项 RAS 和取指时序优化。Dhrystone 编译预设使用 RV32I、O3、禁内联、字符串字操作及链接松弛。布线结果为 25.361 MHz，RTL 仿真为 1.1178 DMIPS/MHz。字节字符串基线为 0.9451 DMIPS/MHz。构建方式和测量条件见 [正式配置](official_harvard.md)。

## 2026-12-17 预测请求修正

正式 JTAG 构建在私有 SBT 源码副本中将预测请求条件改为 `decode.arbitration.isFiring`。译码停顿期间不重复发送跳转预测请求。上游工作树和既有版本交付件保持不变。该修正不包含 JALR 或分支旁路切断方案。

在独立副本中完成 V2.1 RTL 生成、JTAG 仿真、主机测试及 10,000 组 ALU 测试，均通过。预测补丁单测通过。未重新综合布线或上板，既有 V2.1 交付件未更新。

2026-12-16，Murax 默认 VexRiscv，Tang Nano 4K。

- JTAG 同步加载和 USER2 调试已在单板验证。
- JTAG 位流关闭配置安全位，Gowin SRAM Program and Verify 返回成功。未写 Flash。
- Dhrystone 2.1 裸机版本已在 8 KiB RAM 上完成 50,000 次运行，自检通过。标称 27 MHz 下约 8.24 DMIPS。
- JTAG 联合仿真、主机单测和 Dhrystone 固件构建通过。布线后系统时钟 Fmax 为 43.277 MHz。
- 当前板卡运行 Dhrystone 完成后的等待循环。测量方法见 [dhrystone.md](dhrystone.md)。
- 仍需独立测量板载时钟频率，并进一步验证 JTAG 异步跨域的物理时序。

## 数据旁路实验

开启四项数据旁路的独立 JTAG 位流已通过综合、仿真和单板验证。同一 Dhrystone 镜像测得 12.33 DMIPS，比默认配置提高 49.68%。当前板卡运行旁路版，未写 Flash。详见 [dhrystone_bypass.md](dhrystone_bypass.md)。

## 两级流水实验

两级无旁路版本已通过 RTL 回归、布线和单板 Dhrystone 自检。27 MHz 标称频率下测得 10.657 DMIPS。当前板卡运行两级版，未写 Flash。详见 [dhrystone_two_stage.md](dhrystone_two_stage.md)。

## 两级有旁路

两级有旁路版实测 13.635 DMIPS，0.50501 DMIPS/MHz。仿真和单板自检通过，Fmax 27.334 MHz，时序余量较小。当前板卡运行该版 Dhrystone，未写 Flash。见 [dhrystone_two_stage_bypass.md](dhrystone_two_stage_bypass.md)。

## 两级有旁路桶形移位

桶形移位版实测 13.696 DMIPS，0.50727 DMIPS/MHz，比轻量移位版提高 0.446%。RTL 回归和单板自检通过，未写 Flash。见 [dhrystone_two_stage_barrel.md](dhrystone_two_stage_barrel.md)。

## 两级有旁路硬件乘除法

硬件乘除版已通过 RTL 回归、SRAM 校验和 Dhrystone 自检。RV32IM 实测 13.907 DMIPS，0.51507 DMIPS/MHz，比 RV32I 版提高 1.99%。见 [dhrystone_two_stage_muldiv.md](dhrystone_two_stage_muldiv.md)。

## 关闭数据总线请求流水级

两级有旁路乘除法版关闭 pipelineDBus 后，LW 仿真 Execute 从 3 拍缩为 2 拍。相同 RV32IM 固件实板测得 16.348 DMIPS，0.60548 DMIPS/MHz，较原版提高 17.55%。Fmax 27.304 MHz，余量较小。见 [dhrystone_direct_dbus.md](dhrystone_direct_dbus.md)。

## 当前 JTAG 构建配置

默认使用两级流水、数据旁路、直接 D-Bus（pipelineDBus=false）和 RV32I 软件乘除法。使用 ./tools/jtag_port/build.ps1 构建。

## 两级关闭数据旁路实验

保持 pipelineDBus=false 和 RV32I，四项旁路均关闭。相同 100 次 Dhrystone RTL 自检通过，耗时 127,320 拍，较 V1.0 的 96,219 拍增加 32.33%。仅完成 RTL 仿真，未综合或上板。见 [实验报告](dhrystone_two_stage_no_bypass_direct.md)。

## 关闭取指注入级实验

异步读寄存器堆下关闭 injectorStage 后，Dhrystone 100 次自检通过，耗时 87,720 拍。同步读直接关闭版本未通过。详见 [实验报告](dhrystone_no_injector.md)。

## 同步寄存器堆、关闭注入级

使用 SYNC、readInExecute=true，保留数据旁路。Dhrystone 100 次自检 87,720 拍，访存和 JTAG 仿真通过。见 [实验报告](dhrystone_no_injector.md)。

同步无注入级版已完成 Gowin 综合布线，Fmax 26.367 MHz，27 MHz 时序未满足。RTL 回归通过，未上板。详见 [实验报告](dhrystone_no_injector.md)。

## 无旁路、无注入级

同步寄存器堆版本 Dhrystone 100 次自检通过，101,321 拍，约 0.5617 DMIPS/MHz。访存和 JTAG 仿真通过。见 [报告](dhrystone_no_bypass_no_injector.md)。

## V1.0.1

同步寄存器堆、有旁路、无注入级为默认 JTAG 构建。RTL 回归及 SRAM 校验通过，板上 Dhrystone 自检通过，43,900,020 拍。27 MHz 标称折算 17.502 DMIPS。Fmax 26.367 MHz，27 MHz 时序未满足。详见 [V1.0.1](v1.0.1.md)。


## JTAG 版移除 UART

V1.1 交付目录为 [dist/V1.1](../dist/V1.1/README.md)，包含 Gowin 工程、位流、下载脚本和 Dhrystone 镜像。验证范围见 [V1.1 报告](v1.1.md)。

2026-12-16，保留 GPIO、定时器、调试邮箱和 JTAG。移除 UART 控制器、APB 地址映射、中断连接及 SoC UART 端口。旧的独立点灯工程仍使用上游 Murax，未修改。RTL 仿真 Dhrystone 100 次通过，87,720 拍。JTAG 联合仿真和主机单测通过。Gowin 布线完成，26.575 MHz Fmax，27 MHz 时序仍未满足。未进行单板下载。详见 [UART 裁剪报告](uart_trim.md)。

## V2.0 无数据旁路

[V2.0 交付目录](../dist/V2.0/README.md) 已生成。Dhrystone 100 次 RTL 自检通过，101,321 拍。Gowin 布线 Fmax 27.055 MHz，27 MHz 时序余量很小。尚未写入单板。详见 [V2.0 报告](v2.0.md)。

## V2.1 有旁路时序优化

恢复数据旁路并调整组合加减法进位结构。27 MHz 约束下布线 Fmax 为 27.058 MHz，setup slack 为 +0.080 ns。交付目录为 [dist/V2.1](../dist/V2.1/README.md)。详见 [V2.1 报告](v2.1.md)。

## I-Bus / D-Bus 独立 RAM 实验

2026-12-16，基于 V2.1 的双 RAM 版本通过 Dhrystone 和 JTAG RTL 仿真。100 次 Dhrystone 为 82,718 拍，等频吞吐提高 6.05%。Gowin 布线 Fmax 为 27.119 MHz，BSRAM 使用 10/10，尚未上板。详见 [实验记录](../EXPERIMENT.md)。

取指提前请求及参数组合已完成 RTL 对比。修复跳转刷新时的取指延迟后，提前请求版与默认双 RAM 均为 82,718 拍。详见 [取指实验](harvard_fetch.md)。

## 双 RAM 三级流水

2026-12-16，加入 MEM/WriteBack 级后 Dhrystone 100 次为 70,116 拍，等频吞吐提高 17.97%。修复 APB 响应路由后计时检查和 JTAG 仿真通过。Gowin 布线 Fmax 为 22.675 MHz，未满足 27 MHz 约束。详见 [三级流水报告](harvard_three_stage.md)。

## 三级流水时序优化

2026-12-16，限制 MEM 旁路并简化取指 RAM 使能后，Gowin 布线 Fmax 达 27.021 MHz，27 MHz setup 余量 +0.030 ns。Dhrystone 100 次为 73,116 拍，各变体 Dhrystone 和 JTAG RTL 回归通过。尚未上板，后续应增加时序余量并核验时钟布线警告。详见 [时序实验报告](harvard_timing.md)。

## 三级流水地址与操作数优化

2026-12-16，独立访存地址计算和 Decode 独热操作数选择的组合版达到约 27.114 MHz，Dhrystone 仍为 73,116 拍。RTL 回归及地址向量测试通过，尚未上板。详见 [实验记录](../EXPERIMENT.md)。

## 分支跳转优化实验

2026-12-17，JAL 提前跳转、目标预计算、提前取指、静态预测及 JALR 独立加法均通过 RTL 回归。见 [分析报告](branch_study.md)。未上板。

## 目标预计算与静态预测组合

2026-12-17，组合版 Fmax 约 25.00 MHz，Dhrystone 68,318 拍。见 [分析](target_static.md)。

## 取指 PC 独热选择合入

2026-12-17，目标预计算加静态预测版合入 PC 独热选择。布线 Fmax 27.020 MHz，LUT 1690，FF 1175。Dhrystone 68318 拍，回归通过，未上板。见 [分析](target_static.md)。

## Load 快速旁路实验

2026-12-17，Load MEM→EX 旁路实验布线 Fmax 22.326 MHz，Dhrystone 65518 拍。RTL 和主机回归通过，未上板。见 [实验记录](../EXPERIMENT.md)。

## Load 旁路限制

2026-12-17，分别测试分支/JALR 等待、仅 LW 快速旁路及组合。Fmax 分别为 22.739、23.510、24.083 MHz，全部回归通过，未上板。详见 [实验记录](../EXPERIMENT.md)。

## Load 选择结构实验

2026-12-17，末级 MUX 和独热 OR 的 Fmax 分别为 24.712、22.625 MHz。两版均为 68018 拍，回归通过，未上板。见 [实验记录](../EXPERIMENT.md)。

## Load 直连末级

2026-12-17，双限制 Load 配置默认采用末级 MUX。重新布线 Fmax 24.712 MHz，Dhrystone 68018 拍，回归通过。27 MHz 时序未满足，未上板。见 [时序节点分析](load_finalmux_timing.md)。

## 时序控制优化实验

2026-12-17，Loader 解耦、Load 就绪简化、分组比较和组合的 Fmax 分别为 24.454、24.224、24.603、22.847 MHz。均通过回归，未超过 24.712 MHz 基线。详见 [实验记录](../EXPERIMENT.md)。

## 分支 PC 反馈实验

2026-12-17，flat、decision、combo 分别达到 24.463、23.356、23.766 MHz，回归和定向测试通过。默认版本仍为 24.712 MHz。见 [实验记录](../EXPERIMENT.md)。

## 取指地址有效性实验

2026-12-17，基线 49ee6d4。比较 mask、split、retime 及分支反馈组合。retime 单次布线达到 27.016 MHz，1193 FF，Dhrystone 68018 拍。五版回归通过，未上板，时序裕量仅 0.023 ns。默认配置保持不变。见 [实验记录](../EXPERIMENT.md)。

## 地址比较后移与全 Load 旁路

2026-12-17，恢复全 Load 旁路后 Dhrystone 65518 拍，布线 Fmax 26.145 MHz，回归通过。27 MHz 未满足，未上板。详见 [实验记录](../EXPERIMENT.md)。

## Dhrystone 流水空洞

2026-12-17，全旁路版 65518 拍中空洞 5703 拍，受限版 68018 拍中空洞 8203 拍。完成指令序列一致。见 [空洞分析](dhrystone_bubbles.md)。

## JALR 优化分析

2026-12-17，链接松弛将 Dhrystone 周期由 65518 降至 61718，RTL 仿真通过。4 项返回地址栈在退休序列模拟中命中 1700 次返回，尚未实现 RTL。见 [分析](dhrystone_jalr_optimization.md)。

## RAS 深度实验

2026-12-17，1/2 项 RAS 布线 Fmax 分别为 25.307/23.186 MHz，基线 26.145 MHz。回归及错误预测恢复通过，未上板。见 [分析](ras_depth_study.md)。

## RAS1 O3 松弛编译

2026-12-17，RV32I、O3、允许内联和链接松弛的 Dhrystone 100 次仿真为 47120 拍，约 1.2079 DMIPS/MHz。200 次为 94220 拍。见 [分析](ras_depth_study.md)。

## RAS1 O3 禁内联

2026-12-17，松弛、O3 禁内联版 100 次为 60219 拍，约 0.9451 DMIPS/MHz。200 次为 120419 拍。见 [分析](ras_depth_study.md)。

## RAS1 时序优化实验

2026-12-17，Load 末级选择、JALR 分组加法、取指 PC 分组递增和 RAS 直接校验均通过 RTL 回归，Fmax 分别为 23.850、18.515、23.449、23.541 MHz，均低于 25.307 MHz 基线。布局选项对照完成，未上板。保留基线作为推荐配置。见 [实验报告](timing_optimizations.md)。
