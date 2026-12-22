# 两级有旁路加桶形移位器

2026-12-16，Tang Nano 4K，标称 27 MHz。同一份 50,000 次 Dhrystone 2.1 镜像。

| 项目 | 轻量移位器 | 桶形移位器 |
| --- | ---: | ---: |
| 总周期 | 56,350,021 | 56,100,021 |
| 周期/次 | 1127.00 | 1122.00 |
| DMIPS | 13.635 | 13.696 |
| DMIPS/MHz | 0.50501 | 0.50727 |
| LUT | 1817 | 1999 |
| FF | 1441 | 1435 |
| ALU | 324 | 324 |
| BSRAM | 6 | 6 |
| STA Fmax | 27.334 MHz | 27.158 MHz |

桶形版同频性能提高 0.446%，每次迭代平均节省 5 周期，增加 182 LUT。使用 `FullBarrelShifterPlugin(earlyInjection = true)` 替换轻量移位插件，保留两级流水和旁路。

周期来自板上系统计数器，DMIPS 使用标称 27 MHz 换算。Fmax 来自布线后 STA，余量较小。PR1014 时钟布线警告仍存在。SRAM 校验、JTAG 回读和 Dhrystone 自检通过，未写 Flash。

运行 `./script/jtag_port/build.ps1 -TwoStageBarrel` 构建。位流、布线报告和板级日志位于 `build/jtag_two_stage_barrel/`。
