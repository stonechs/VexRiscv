# Murax 四种流水配置 Dhrystone 分析报告

2026-12-16，目标 Tang Nano 4K / GW1NSR-4C。四种配置使用同一份 Dhrystone 2.1 裸机镜像，均在板载标称 27 MHz 下完成 50,000 次循环。RAM 为 8 KiB，程序自检通过。

## 1. 性能

| 配置 | 总周期 | 周期/次 | Dhrystones/s | DMIPS | DMIPS/MHz |
| --- | ---: | ---: | ---: | ---: | ---: |
| 四级无旁路 | 93,250,025 | 1865.00 | 14,477.21 | 8.240 | 0.30518 |
| 四级有旁路 | 62,300,017 | 1246.00 | 21,669.34 | 12.333 | 0.45678 |
| 两级无旁路 | 72,100,023 | 1442.00 | 18,723.99 | 10.657 | 0.39470 |
| **两级有旁路** | 56,350,021 | 1127.00 | 23,957.40 | **13.635** | **0.50501** |

周期由 FPGA 内系统时钟计数器测得。Dhrystones/s 按 27 MHz 换算，DMIPS 为 Dhrystones/s ÷ 1757。板载时钟频率未用仪器独立测量。裸机版本缩小了整数数组，保留字符串长度，编译选项为 GCC 15.2.0、RV32I/ILP32、`-O2 -fno-inline -fno-builtin`。

以四级无旁路为基准，两级无旁路同频性能提高 29.3%，四级有旁路提高 49.7%，两级有旁路提高 65.5%。两级有旁路比两级无旁路提高 27.95%。

## 2. 布线资源与最高时钟

| 配置 | LUT | FF | ALU | BSRAM | 系统 STA Fmax |
| --- | ---: | ---: | ---: | ---: | ---: |
| 四级无旁路 | 1621 | 1721 | 350 | 6/10 | 43.277 MHz |
| 四级有旁路 | 1967 | 1756 | 352 | 6/10 | 36.297 MHz |
| 两级无旁路 | 1692 | 1377 | 324 | 6/10 | 28.755 MHz |
| 两级有旁路 | 1817 | 1441 | 324 | 6/10 | 27.334 MHz |

资源取自 Gowin 1.9.11.03 布线报告。LUT 为报告中的 LUT 计数，ALU 单独统计。包含 CPU、RAM、外设、JTAG 和调试计数器。Fmax 来自 STA，四版实板均按标称 27 MHz 测试。各版均有 PR1014 通用时钟布线警告。

两级有旁路的 DMIPS/MHz 最高，Fmax 距离 27 MHz 约束仅 0.334 MHz。四级有旁路在同频下较慢，布线时序余量更大。两级缩短了独立流水级，组合路径更长。报告中 Fmax 是整版设计的结果，布局布线也会影响差值。

## 3. ADD 指令 RTL 仿真

使用各版生成的 Verilog，Icarus Verilog 仿真相同指令序列。

```asm
addi x1, x0, 7
addi x2, x0, 11
add  x3, x1, x2
add  x4, x3, x2
```

测试平台在上升沿的非阻塞赋值更新前采样。表中 Execute 表示该周期有效，写入表示该边沿寄存器堆写使能有效。周期编号来自测试平台，取决于复位和取指启动延迟。

| 配置 | ADD x3 Execute | 写 x3=18 | ADD x4 Execute | 写 x4=29 | 两次 Execute 间隔 |
| --- | --- | --- | --- | --- | ---: |
| 四级无旁路 | C78 | C80 | C83 | C85 | 5 拍 |
| 四级有旁路 | C74 | C76 | C75 | C77 | 1 拍 |
| 两级无旁路 | C75 | C75 | C78 | C78 | 3 拍 |
| 两级有旁路 | C73 | C73 | C74 | C74 | 1 拍 |

四级采用 Decode、Execute、Memory、WriteBack。两级采用 Decode、Execute，执行级末端直接写寄存器堆。同步寄存器堆有两个并行读口。关闭旁路时，依赖指令等待前序写回并重新同步读取。开启旁路后，操作数可从前序流水结果取得。两级版同时采用提前分支、调整取指发起和源操作数计算配置。

两级有旁路的实测 Execute 输入依次为 7、11 和 18、11，结果分别为 18、29。以上间隔仅适用于该依赖序列，访存、分支及其他停顿会改变吞吐量。

## 4. 验证与复现

四版均完成位流生成、SRAM Program and Verify、JTAG 镜像回读及 Dhrystone 自检，未写 Flash。JTAG RTL 回归通过。ADD 仿真自检结果均为 x3=18、x4=29。

| 配置 | 构建参数 | 输出目录 |
| --- | --- | --- |
| 四级无旁路 | 无 | `build/jtag/` |
| 四级有旁路 | `-Bypass` | `build/jtag_bypass/` |
| 两级无旁路 | `-TwoStage` | `build/jtag_two_stage/` |
| 两级有旁路 | `-TwoStageBypass` | `build/jtag_two_stage_bypass/` |

在项目目录执行 `./script/jtag_port/build.ps1` 并附加对应参数。固件构建使用 `./tests/dhrystone/build.ps1`，镜像位于 `build/dhrystone/run-50000/dhrystone.bin`。下载和读取步骤见 [dhrystone.md](dhrystone.md)。

ADD 测试平台位于 `tests/jtag/add_timing_tb.v`（四级）和 `tests/jtag/add_two_stage_tb.v`（两级）。波形与日志位于各版本构建目录，四级使用 `add_timing.vcd`，两级使用 `add_two_stage.vcd`。
