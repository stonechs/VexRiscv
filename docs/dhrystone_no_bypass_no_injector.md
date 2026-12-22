# 无旁路、无注入级

基于同步寄存器堆的无注入级版本，关闭四项数据旁路，保留 readInExecute=true、pipelineDBus=false 和 RV32I。

| 同步寄存器堆 | Dhrystone 100 次周期 | DMIPS/MHz |
| --- | ---: | ---: |
| 有旁路，有注入级（V1.0） | 96,219 | 0.5915 |
| 有旁路，无注入级 | 87,720 | 0.6490 |
| 无旁路，无注入级 | 101,321 | 0.5617 |

无旁路使无注入级版本周期增加 15.51%，同频吞吐下降 13.42%。27 MHz 折算约 15.17 DMIPS。

Dhrystone 自检、连续加载与依赖 ADD、JTAG 同步仿真均通过。未综合或上板。

生成 RTL 使用 ./script/jtag_port/build.ps1 -TwoStageNoBypassNoInjectorSync -GenerateOnly。日志位于 build/jtag_two_stage_no_bypass_no_injector_sync/。