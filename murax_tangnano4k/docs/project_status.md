# 项目状态

## V4.8

固定未连接的旧调试注入状态，布线选项 2。全局 27.238 MHz，1485 LUT。见 [报告](official_v48.md)。

## 2026-12-21 V4.7

写数据分级复制、移位因子行列译码及有符号比较共用借位已合入。默认构建和测试详见 [V4.7](official_v47.md)。尚未上板，36 ns 定向约束未完全满足。

## 2026-12-21 脚本目录迁移

版本脚本及配套源码移至 `script/`，共享链接器保留在 `tools/`。V4.6.2 完整构建及布线通过。

## 2026-12-21 V4.6.2（area）

正式采用 14 位跳转目标。整机 1643 LUT、578 FF、196 ALU，Fmax 24.922 MHz。CoreMark、Dhrystone 和乘移仿真通过，27 MHz 约束未满足，尚未上板。高位跳转目标会回绕。见 [资源报告](../script/release_v462/resources.md)。

## 2026-12-21 14 位跳转目标实验

减少 36 ALU、18 FF，增加 11 LUT。Fmax 24.922 MHz，基准周期不变。布局约束有调整，未上板。默认保持 32 位。见 [实验记录](target14_study.md)。

## 2026-12-21 EX 乘移实验

EX 计算方案布线 1680 LUT、627 FF、232 ALU，Fmax 26.080 MHz。CoreMark、Dhrystone 和乘移测试通过，周期与 V4.6.1 相同。默认保留 MEM 计算。未上板。见 [实验记录](mul_ex_study.md)。

## 2026-12-26 V4.6.1（area）

裁剪整个 Mailbox，基准计时复用 Timer A，测试结果写入预留的 32 字节数据 RAM。USER1 在程序结束后复位 CPU 并读回。整机 1632 LUT、596 FF、232 ALU，Fmax 26.272 MHz。完整构建、基准、乘移和 USER1 串行仿真通过。未上板。见 [V4.6.1](official_v461.md)。

## V4.6 Mailbox 裁剪实验

移除 Mailbox 独立计数，基准计时改用 Timer A。整机节省 32 FF、32 ALU、7 LUT，布线 Fmax 为 24.963 MHz。定向计时与中断仿真通过，CoreMark 和 Dhrystone 回归通过。未上板。详见 [实验记录](../EXPERIMENT.md)。

## 2026-12-21 V4.6（area）

乘法与移位共用乘法器，CPU 综合 LUT 减少 12.33%。完整构建、CoreMark、Dhrystone 和移位乘法专项仿真通过。36 ns 定向约束下 Fmax 25.976 MHz，27 MHz 未满足。未上板。见 [V4.6](official_v46.md)。

## 2026-12-19 V4.4 单板验证

SRAM 校验、USER1 定向读写恢复和 USER2 状态均通过。CoreMark 板测 CRC 通过，269334 周期。见 [单板记录](board_v44.md)。

## 2026-12-19 V4.4（area）

合入 CPU ALU 与三类 RAM 位置约束，Fmax 27.194 MHz，WNS +0.265 ns。CoreMark CRC 通过，269334 周期。尚未上板。见 [V4.4 报告](official_v44.md)。

## 2026-12-19 V4.3.1

USER2 改为系统时钟扫描，整机节省 225 FF，布线 Fmax 25.337 MHz。JTAG 仿真和 CoreMark CRC 通过，27 MHz 未满足，尚未上板。见 [分析](user2_system_clock.md)。

## 2026-12-19 V4.3

area 分支合入 APB 原选择信号加掩码 OR。布线 Fmax 27.028 MHz，CoreMark CRC 通过，APB 等价仿真 20000 拍通过。未上板。见 [V4.3 报告](official_v43.md)。

## 2026-12-19 V4.2.3

合入 GPIO 1 位、原预分频与 Timer A。布线 24.709 MHz，CoreMark CRC 通过，269334 拍。未上板。见 [V4.2.3 报告](official_v423.md)。

## 2026-12-19 V3.1

默认构建合入快速总线命中判断和加载保持控制。Gowin 布线 Fmax 27.262 MHz，27 MHz 约束下 Setup WNS +0.356 ns。CoreMark 单轮 CRC 通过，269334 拍。尚未上板。见 [V3.1 报告](official_v31.md)。

## 2026-12-19 V3.0.2

主线合入分支条件简化。正式布线 25.039 MHz，CoreMark CRC 通过，269334 拍。27 MHz 约束尚未满足，未上板。见 [V3.0.2 报告](official_v302.md)。

## 2026-12-18 V3.0.1

默认启用静态分支预测和 Load MEM→EX 旁路。CoreMark CRC 通过，3.7129/MHz；布线 Fmax 23.308 MHz，未满足 27 MHz。详见 [V3.0.1 报告](../EXPERIMENT.md)。

2026-12-18 CoreMark 上游源码纳入 `third_party/coremark`，Dhrystone 使用仓库内 `tests/dhrystone` 源码。统一构建入口与参数说明见 [基准测试构建](benchmarks.md)。

2026-12-18 V2.9.3 进一步精简 CoreMark 非计时 main，Clang `-O3 -flto` 允许循环展开，CRC 通过，322380 拍，3.1019 CoreMark/MHz。详见 [V2.9.3 报告](official_v293.md)。

## 2026-12-18 V2.9.3

恢复 `cmd.ready` 原始逻辑，保持 Load 快速旁路关闭。验证见 [V2.9.3 报告](official_v293.md)。

## 2026-12-18 V2.9.2

默认构建关闭 Load MEM→EX 快速旁路，保留 ALU、写回缓冲旁路及 `cmd.ready` 简化。验证见 [V2.9.2 报告](official_v292.md)。

## 2026-12-18 V2.9.1

默认构建合入 `cmd.ready` 简化，保留 V2.9 的完整 Load 旁路和原始 RS1 匹配。布线 Fmax 25.190 MHz，27 MHz 约束未满足。详见 [V2.9.1 报告](official_v291.md)。

## 2026-12-18 V2.9

主线采用两拍移位及全部 Load MEM→EX 旁路，关闭静态分支预测。RS1 显式末级 MUX 实验未合入。构建与验证见 [V2.9 报告](official_v29.md)。

正式提交 `1f61c64`。交付目录禁用 Git 换行转换，以保留 SHA256 校验对应的原始字节。

## 2026-12-18 V2.6 基线加两拍移位

默认构建切换为 V2.6 最终配置，合入 V2.8 两拍移位。Gowin 布线 Fmax 27.063 MHz，RTL 回归与 CoreMark CRC 通过。详见 [配置与验证](shift_v26.md)。尚未上板，未分配新版本号。

## 2026-12-18 V2.8

主线新增 EX/MEM 两拍先粗后细推断移位，连续独立移位可重叠处理。布线得到 1989 LUT、1230 FF、23.308 MHz，未满足 27 MHz 约束。V2.7 构建与交付件保留。见 [V2.8 配置](official_v28.md)。

## 2026-12-18 V2.7

主线合入 Load 格式化结果直连和两级桶形移位，Shift 旁路关闭。RTL 回归通过，CoreMark 为 3.1042/MHz。布线 Fmax 25.055 MHz，未满足 27 MHz 约束。见 [V2.7 配置与验证](official_v27.md) 和 [交付件](../dist/V2.7/README.md)。尚未上板。

## 2026-12-17 V2.3 正式版本

采用三级流水、简单 ALU 与写回缓冲旁路、8 KiB 指令 RAM 和 4 KiB SP 数据 RAM。已生成 [V2.3 交付件](../dist/V2.3/README.md)。Dhrystone RTL 仿真为 52,019 拍，1.0941 DMIPS/MHz。布线 Actual Fmax 25.734 MHz，27 MHz 下 setup slack -1.822 ns。原记录 27.029 MHz 有误。访存、加载边界及 JTAG RTL 仿真通过，单板回读失败。见 [V2.3 配置](official_v23.md)。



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

默认使用两级流水、数据旁路、直接 D-Bus（pipelineDBus=false）和 RV32I 软件乘除法。使用 ./script/jtag_port/build.ps1 构建。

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

## 2026-12-17 V2.3 单板验证

FPGA 配置 SRAM Program and Verify 成功。Dhrystone USER1 写入后回读失败，CPU 保持暂停，STATUS=0x10。未运行 Dhrystone，未写 Flash。详见 [已知问题](known_failures.md)。

2026-12-17 只读定位发现指令 RAM lane 2 回读不稳定。交付位流对应的原始布线报告实际 Fmax 为 25.734 MHz，27 MHz 下 setup slack 为 -1.822 ns，最差路径到指令 RAM 地址。故障因果关系待确认。详见 [已知问题](known_failures.md)。

## 2026-12-17 V2.3 数据 RAM 原生双 SP

正式源码改为直接实例化两块 1024×16 Gowin SP，使用地址低两位作为字节写使能，READ_MODE=0。综合使用 8 块 BSRAM，其中 6 SP、2 SDPB。布线 Fmax 24.754 MHz，未满足 27 MHz 约束。Dhrystone RTL 100 次为 52,019 拍，访存及 JTAG 回归通过。未更新冻结的 dist/V2.3，未上板。
全部 16 种字节掩码定向测试通过。可选 Boot 仿真因耗时主动中止，未完成。27 MHz 时序未达标，暂不自动提交。

## 2026-12-17 双 SP 版本时序分析

27 MHz 约束下最差 setup slack -3.359 ns，Fmax 24.754 MHz。前 25 条 setup 路径均起于 decode_to_execute_INSTRUCTION[23]，经操作数选择、共享加减法及取指反馈，到指令 RAM、取指 PC 或地址有效寄存器。最差路径数据延迟约 40.353 ns，其中布线约 26.567 ns。建议先验证分支比较与 ALU 加法解耦、指令 RAM 地址路径布局优化。尚未实施优化。

## 2026-12-17 V2.4 正式版本

已合入 RS2 末级 MUX，构建并打包 [V2.4](../dist/V2.4/README.md)。布线 Fmax 27.023 MHz，Setup 裕量 0.033 ns；Dhrystone RTL 52,019 拍。标准回归、交付件 SHA256 和独立副本 Gowin 重建通过。未上板。关键路径与后续建议见 [V2.4 分析](official_v24.md)。

## 2026-12-17 V2.4 Dhrystone 流水空洞仿真

正式工作树保持 V2.4，未合入后续 RS1 实验。使用 V2.4 生成 RTL 和 100 次 Dhrystone，测量窗口 52,019 拍，完成 47,516 条，空洞 4,503 拍，CPI 1.0948。仿真通过，未进行板级验证。

按最近完成指令归组，分支后 2,501 拍、Load 后 1,100 拍、立即数运算后 500 拍、JALR/RET 后 300 拍、寄存器运算后 100 拍，窗口边界 2 拍。结合前一拍执行级信号，观察到 1,300 拍源操作数相关停顿（其中 1,100 拍为 Load 依赖）、500 拍移位自停顿，另有 2,701 拍与分支/返回取指空档相关。邻接归组不等同于直接因果计数。CSV、测试平台和日志位于 build/v24-bubble-profile/。本次仅仿真分析，未提交已有混合修改。

## 2026-12-17 V2.4 Dhrystone GCC 内建编译实验

使用 GCC 15.2.0，将原参数中的 -fno-builtin 替换为 -ffreestanding 后的 -fbuiltin，其余保持 V2.4 配置。100 次和 50,000 次均编译成功，输出在 build/dhrystone/builtin-v24-20261217-221841/。100 次 ELF 反汇编显示 strcpy 常量调用转换为 memcpy，strcmp 仍有函数调用。尚未运行 RTL 仿真，正式交付件未改动。

2026-12-17 补充：V2.4 RTL 对 -fbuiltin 固件仿真通过。100 次循环每次退休 392 条、432 拍、40 拍空洞；原版每次 475 条、520 拍。含计时边界共 43,222 拍、39,219 条。记录位于 build/v24-builtin-profile/。

2026-12-17 验证选择性字符串内建方案：保留 -fno-builtin，编译 dhry_1.c 和 dhry_2.c 时添加 -Dstrcpy=__builtin_strcpy -Dstrcmp=__builtin_strcmp，runtime_fixed.c 单独无宏编译。GCC 15.2 编译和链接通过，尚未进行 RTL 仿真。产物位于 build/dhrystone/select-builtin-check-20261217-222552/。

2026-12-17 选择性内建固件 RTL 仿真通过，100 次主循环每次 392 条。按退休 PC 统计，软件乘法例程每轮 15 条，除法及共享无符号除法部分 24 条，strcmp 78 条。记录位于 build/v24-select-builtin-profile/。

## 2026-12-17 V2.4 正式 Dhrystone 编译预设

新增 -V24 固定预设，选择性启用 strcpy/strcmp 显式内建，其他函数保持 -fno-builtin。V2.4 回归及 50,000 次固件构建通过。100 次 RTL 测得 43,222 拍，按 1,757 Dhrystones/s 每 DMIPS 归一化为 1.3168 DMIPS/MHz，原版为 1.0941。新交付包已在 build/release_v24_selectbuiltin/ 生成并通过 29 项 SHA256 校验，原 dist/V2.4 保留。未上板。

## 2026-12-17 CPU 资源对比

Gowin GW1NSR-4C 综合层级报告中，V2.4 SoC 内 CPU 为 1,235 LUT、461 FF、236 ALU、2 BSRAM。另以 CPU 为顶层独立综合，V2.4 为 1,293 LUT、540 FF、236 ALU、2 BSRAM。上游 GenSmallest 关闭 Memory/WriteBack 级并开启必要的 earlyBranch 后，独立综合为 812 LUT、426 FF、115 ALU、2 BSRAM。均为综合映射统计，未进行布局布线。报告位于 build/v24_cpu_standalone_resource/ 和 build/smallest2_resource/。

## 2026-12-17 V2.4 CPU 逐项资源分析

完成 Smallest 两级到 V2.4 的 13 步配置综合及两项桥接核对。独立 CPU 顶层从 812/426/115 增至 1293/540/236（LUT/FF/ALU）；末组与正式 V2.4 综合计数一致。报告见 [CPU 资源分析](cpu_resource_v24_vs_smallest.md)。仅综合映射，未做中间配置时序或功能验证。

## 2026-12-17 V2.4 逐项 Dhrystone 仿真

15 组同一 -V24 固件 100 次 RTL 仿真全部通过。Smallest 式两级 SoC 为 75,423 拍、0.7546 DMIPS/MHz；V2.4 为 43,222 拍、1.3168 DMIPS/MHz。已补充 [CPU 资源与性能分析](cpu_resource_v24_vs_smallest.md)。未测各组布线频率或上板。

2026-12-17 已将 CPU 逐项 LUT、FF、ALU 与 Dhrystone 周期、DMIPS/MHz 合并至 [同一张表](cpu_resource_v24_vs_smallest.md)，保留原始实验口径和限制说明。

2026-12-17 CPU 资源与性能表已补充各项资源的单步百分比及相对 Smallest 的累计性能提升。仅调整文档。

## 2026-12-17 V2.4 预测功能移除实验

分别关闭静态预测、1 项 RAS 及同时关闭两者，四组独立 CPU 综合及 100 次 Dhrystone RTL 仿真通过。基线 1293 LUT / 540 FF / 236 ALU、1.3168 DMIPS/MHz；同时关闭后为 1083 / 447 / 177、1.2261 DMIPS/MHz。详见 [CPU 资源与性能分析](cpu_resource_v24_vs_smallest.md)。正式 RTL 未改，尚未测布线频率或上板。

## 2026-12-17 预测功能移除时序验证

四组 SoC 布局布线完成。基线、关闭静态预测、关闭 RAS、同时关闭的 clk27M Fmax 分别为 27.023、26.410、26.231、27.115 MHz。报告已补入 CPU 资源与性能分析。每组单次布线，未上板。

## 2026-12-17 V2.5 正式版本

关闭静态预测和单项 RAS，保留目标预计算与数据旁路。Gowin 布线 Fmax 27.124 MHz，100 次 Dhrystone RTL 仿真 46,420 拍、1.2261 DMIPS/MHz。交付件位于 dist/V2.5/，构建与测量见 [V2.5 配置](official_v25.md)。未上板。

## 2026-12-18 V2.5 Dhrystone 指令比例

使用 V2.5 RTL 与 -V24 固件，按计时器两次读取之间的退休指令统计。100 次共 39,219 条、46,420 拍，平均 CPI 1.1836。逐条记录位于 build/v25_instruction_profile/retired.csv，RTL 仿真通过。

## 2026-12-18 V2.5 启动验证短延时

点灯汇编增加 VEX_VERIFY_SHORT_BOOT 宏，验证延时由 0x100000 缩短为 0x1000。test_v25.ps1 -Boot 编译并加载独立短镜像。回归通过，短启动 12,374 拍；不定义宏编译的 BIN 与正式 hex 一致。位流未更改。

## 2026-12-18 CoreMark 编译与裁剪

V2.5 CoreMark 使用 RV32I、-O2 -flto，默认启用链接松弛。移除 main 格式化输出，CRC 和周期经邮箱报告。松弛后 .text 7144 B，较不松弛节省 196 B；数据区含 BSS 为 2816 B。仅不松弛性能种子完成一次 Icarus RTL 仿真，CRC 通过，1094262 拍。松弛版已编译，尚未仿真。详见 [CoreMark 说明](../tests/coremark/README.md)。

## 2026-12-18 回归波形开关

V2.5 版本回归和 CoreMark 仿真默认不记录波形。需要定位时使用 -Waveform，或直接向 vvp 传入 +WAVEFORM。默认版本回归及短 loader 波形开关验证通过，默认运行未生成 VCD/FST。

## 2026-12-18 V2.5 CoreMark 松弛版仿真

使用 RV32I、-O2 -flto、链接松弛，性能种子运行 1 次。Icarus RTL 仿真 CRC 通过，计时 1,083,324 拍，约 0.9231 CoreMark/MHz。默认未记录波形。此为单次短测，未上板，未完成正式长时间 CoreMark 测试。

## 2026-12-18 主线 RS1 提前匹配

合入 cmd.ready 简化与 RS1 提前匹配，独热数据选择未启用。27 MHz 约束布线为 2053 LUT、1232 FF、346 ALU、23.901 MHz。原 V2.8 交付件保留。RTL 全量、流水、CoreMark CRC 及匹配监视通过，CoreMark 322140 拍。尚未上板。

## 2026-12-18 主线仅 LW 快速旁路

默认构建仅对 LW 启用格式化快速旁路。27 MHz 约束下 2060 LUT、1232 FF、346 ALU、24.413 MHz。全量、Boot、pipeline、CoreMark 和定向旁路监视通过，CoreMark 330650 拍。未上板。

## 2026-12-18 明文网表输出

V2.8 完整构建启用 Gowin Verilog 仿真网表，并复制到构建目录 netlist/murax_jtag_post_pnr.v。构建成功，27 MHz 约束下 Fmax 24.413 MHz。仅生成 RTL 时不输出布局布线网表。

## 2026-12-18 回退 RS1 提前匹配

主线默认恢复当拍 RS1 地址匹配，保留 ready 简化及仅 LW 快速旁路。布线 2078 LUT、1230 FF、339 ALU、22.908 MHz，低于提前匹配版 24.413 MHz。明文网表已输出。全量、Boot、pipeline、CoreMark 及定向旁路监视通过，CoreMark 330650 拍。

## 2026-12-18 恢复 V2.8 + cmd.ready 简化

恢复全 Load 快速旁路和当拍 RS1 匹配，保留 cmd.ready 简化。27 MHz 约束下布线为 2048 LUT、1230 FF、339 ALU、24.950 MHz，未满足约束。明文网表位于 build/v28_ready_restored_soc/netlist/。全量 Boot、流水、CoreMark CRC 和定向旁路监视通过；CoreMark 为 322140 拍，Dhrystone 为 41122 拍。未上板。

## 2026-12-19 取指范围检查移除实验

基于 V3.1 的独立实验保留对齐和 Loader 检查，移除 CPU 取指范围检查。综合布线通过，Fmax 24.840 MHz，27 MHz 时序未满足。CoreMark CRC 及 10004 组定向测试通过。建议保留 V3.1，详见 [实验记录](../EXPERIMENT.md)。尚未上板。

## 2026-12-19 串行总线地址命中实验

在无取指范围检查版关闭并行命中后，Fmax 为 24.247 MHz，回归通过。建议保留 V3.1 的并行命中。见 [实验记录](../EXPERIMENT.md)。

## 2026-12-19 指令 RAM 读写地址拆分

完全独立读写端口因器件不支持 DPB 而失败。改用 SDPB 分离写地址后布线为 23.397 MHz，回归通过。建议保留基线。见 [实验记录](../EXPERIMENT.md)。

## 2026-12-19 SDPB 与扁平 PC

组合实验达到 24.155 MHz，较 SDPB 基线提升 0.758 MHz。CoreMark 和定向回归通过，27 MHz 约束尚未满足。见 [实验记录](../EXPERIMENT.md)。

## 2026-12-19 V4 资源优化实验

基于 `4706f43` 分别测试五项措施。全部 CoreMark CRC 通过，均为 269334 拍。PC 加法复用节省最多资源，Loader 局部化的频率损失较小。详情见 [V4 实验报告](v4_resource_studies.md)。未合入 master，未上板。

## 2026-12-19 V4 组合实验

后四项与五项全开均通过 CoreMark 和定向回归。后四项资源与频率取舍更好，详见 [组合报告](v4_combination_studies.md)。尚未合入 master，未上板。

## 2026-12-19 V4 PC 加法复用与共享进位

组合通过布线、CoreMark 和定向测试，Fmax 23.670 MHz。详见 [组合报告](v4_pcadd_carry.md)。

## 2026-12-19 V4.2

默认启用 PC 加法复用与共享进位。实验布线 Fmax 23.670 MHz，1971 LUT、1181 FF、341 ALU。正式构建回归结果见 [V4.2 报告](official_v42.md)。

## 2026-12-19 V4.2.1

默认启用共享 MEM 旁路选择。实验参考 Fmax 24.776 MHz，CPU 1320 LUT、整机 1966 LUT。见 [版本报告](official_v421.md) 和 [下一轮优化](v421_next_optimizations.md)。

## 2026-12-19 V4.2.2

取指最大未完成请求数设为 2，合并 MEM 写回选择，保留响应 FIFO。正式布线 Fmax 24.500 MHz，整机 1925 LUT，CoreMark CRC 通过。见 [V4.2.2 报告](official_v422.md)。

## 2026-12-19 V4.4.1

正式 area 版本收紧 CPU 分组至 R[2:19]C[5:31]，增加两条 36 ns 最大时延约束。正式布线 Fmax 27.116 MHz，ADB 约束 slack −0.201 ns。见 [V4.4.1 报告](official_v441.md)。

2026-12-19 V4.4.1 补入紧凑 JTAG，正式布线 Fmax 27.418 MHz，CoreMark CRC 和 USER1/USER2 定向仿真通过。ADB 36 ns 约束 slack −0.471 ns。见 [报告](official_v441.md)。

## 2026-12-20 V4.5.2 板级验证

GW1NSR-4C SRAM 校验成功，USER1 固件回读和 USER2 状态通过。CoreMark CRC 和 Dhrystone 50000 次自检通过。未写 Flash。见 [板测记录](board_v452.md)。

## 2026-12-21 V4.5.3

正式固件启用 GP 链接松弛。Dhrystone 100 次 40517 拍，CoreMark 269322 拍。布线 Fmax 27.064 MHz。详见 docs/official_v453.md。尚未上板。
