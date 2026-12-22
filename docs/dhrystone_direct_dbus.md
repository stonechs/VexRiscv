# 关闭数据总线请求流水级

2026-12-16，基于两级有旁路、硬件乘除法、轻量移位配置，将 `pipelineDBus` 设为 `false`。两版使用相同的 RV32IM Dhrystone 50,000 次镜像。

| 项目 | 原 halfPipe | 直接数据总线 |
| --- | ---: | ---: |
| 周期 | 55,250,021 | 47,000,019 |
| 周期/次 | 1105.00 | 940.00 |
| DMIPS | 13.907 | 16.348 |
| DMIPS/MHz | 0.51507 | 0.60548 |
| LUT | 2241 | 2188 |
| FF | 1581 | 1513 |
| BSRAM | 6 | 6 |
| DSP | 2 | 2 |
| STA Fmax | 29.315 MHz | 27.304 MHz |

同频性能提高 17.55%，周期减少 14.93%。27 MHz 为板载标称时钟。关闭 halfPipe 后，LW 测试中 Execute 占用由 3 拍减为 2 拍，依赖 ADD 和连续加载结果均通过断言。

Gowin SRAM 校验、JTAG 回读、Dhrystone 自检通过。未写 Flash。Fmax 仅高于约束 0.304 MHz，仍有 PR1014 通用时钟布线警告。

使用 `./script/jtag_port/build.ps1 -DirectDBus` 构建。位流与日志位于 `build/jtag_direct_dbus/`，波形为 `load_timing.vcd`。
