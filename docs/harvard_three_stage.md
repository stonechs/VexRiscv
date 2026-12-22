# 双 RAM 三级流水实验

基于 V2.1 双 RAM 配置，启用 MEM，关闭独立 WB 级。流水为 Decode → Execute → Memory/WriteBack，保持同步寄存器堆、数据旁路和直接 D-Bus。

## Dhrystone 与资源

同一 RV32I 固件运行 100 次，RTL 自检通过。

| 指标 | 两级双 RAM | 三级双 RAM |
| --- | ---: | ---: |
| 周期 | 82,718 | 70,116 |
| DMIPS/MHz | 0.6881 | 0.8117 |
| LUT | 1,528 | 1,682 |
| ALU | 263 | 278 |
| FF | 1,015 | 1,094 |
| BSRAM | 10 | 10 |
| Gowin 布线 Fmax | 27.119 MHz | 22.675 MHz |

等频吞吐提高 17.97%，周期减少 15.23%。三级版未满足 27 MHz 约束。按各自布线 Fmax 折算，两级约 18.66 DMIPS，三级约 18.41 DMIPS。未上板。

## 逐拍观察

测试程序包含 `LW x2` 后紧接依赖它的 `ADD x3,x2,x2`。下表来自 RTL 仿真。

| 周期 | 两级 | 三级 |
| --- | --- | --- |
| C71 | EX 发出 LW 请求 | EX 发出 LW 请求 |
| C72 | LW 在 EX 完成 | MEM 写回 LW，EX 执行 ADD |
| C73 | EX 完成 ADD | MEM 写回 ADD，EX 发出下一条 LW 请求 |

该序列的 ADD 写回时刻相同，三级版允许下一条指令与 Load 的 MEM 阶段重叠。波形输出可用 `tests/harvard/three_stage_trace_tb.v` 复现。

## 修复与时序限制

初次仿真发现外设计时读值为零。原总线译码器每拍更新未命中标志，空闲总线地址可使等待中的 APB 读提前返回。三级版改为在接受读请求时保存响应路由信息，并增加 Dhrystone 计时范围断言。修复后自检、计时检查和 JTAG 同步回归通过。

Gowin 最差 setup 路径从数据 RAM 经执行旁路和加法逻辑到后续控制，报告余量为 −7.063 ns。位流已生成，27 MHz 时序尚未满足。

## 复现

运行 `./script/harvard/test.ps1 -ThreeStage` 对比 Dhrystone。运行 `./script/jtag_port/build.ps1 -Harvard -ThreeStage` 构建 Gowin 工程，输出在 `build/jtag_harvard_three_stage_no_uart/`。
