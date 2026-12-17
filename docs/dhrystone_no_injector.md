# 关闭取指注入级实验

两级流水、数据旁路、直接 D-Bus 和 RV32I 软件乘除法保持不变。

| 寄存器堆 | injectorStage | Dhrystone 100 次周期 | 自检 |
| --- | --- | ---: | --- |
| 同步读（V1.0） | true | 96,219 | PASS |
| 异步读 | true | 96,219 | PASS |
| 异步读 | false | 87,720 | PASS |

异步读对照下，关闭注入级使周期减少 8.83%，同频吞吐提高 9.69%。按 27 MHz 折算约 17.52 DMIPS，0.649 DMIPS/MHz。

直接关闭注入级时，原同步读配置缺少 INSTRUCTION_ANTICIPATED 插入。尝试将其接到当前 Decode 指令可生成 RTL，但访存、JTAG 和 Dhrystone 自检失败。改用异步读寄存器堆后通过。异步读可能增加 FPGA LUT 消耗，尚未综合验证。

使用 ./tools/jtag_port/build.ps1 -TwoStageNoInjector -GenerateOnly 生成实验 RTL。保留注入级的异步读对照使用 -TwoStageAsyncInjector。日志位于 build/jtag_two_stage_no_injector/ 和 build/jtag_two_stage_async_injector/。未上板。
## 同步读寄存器堆方案

新增 -TwoStageNoInjectorSync，保留 injectorStage=false，使用 SYNC 和 readInExecute=true。Decode 提供读地址，时钟沿后同步读结果供 Execute 使用。数据旁路开启。

Dhrystone 100 次自检通过，87,720 拍。连续加载、依赖 ADD 和 JTAG 同步回归通过。27 MHz 折算 17.52 DMIPS。尚未综合及上板，需验证同步 RAM 映射和 Fmax。日志位于 build/jtag_two_stage_no_injector_sync/。
