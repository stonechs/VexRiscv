# 两级无旁路、直接 D-Bus

2026-12-16，基于 V1.0 关闭 bypassExecute、bypassMemory、bypassWriteBack、bypassWriteBackBuffer。保留两级流水、轻量移位、pipelineDBus=false 和 RV32I 软件乘除法。

| RTL 仿真 | V1.0 有旁路 | 无旁路 |
| --- | ---: | ---: |
| Dhrystone 100 次周期 | 96,219 | 127,320 |
| 周期/次 | 962.19 | 1,273.20 |
| 27 MHz 折算 DMIPS | 15.97 | 12.07 |
| DMIPS/MHz | 0.5915 | 0.4470 |
| 自检 | PASS | PASS |

周期增加 32.33%，同频吞吐下降 24.43%。DMIPS 按 1757 Dhrystones/s 每 DMIPS 换算，未测实板频率。

生成 RTL 使用 `./script/jtag_port/build.ps1 -TwoStageNoBypassDirect -GenerateOnly`。仿真日志位于 `build/jtag_two_stage_no_bypass_direct/dhrystone_rerun.log`。尚未综合或上板。