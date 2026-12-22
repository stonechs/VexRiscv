# 两级流水硬件乘除法 Dhrystone

2026-12-16，Tang Nano 4K，标称 27 MHz。保留两级流水、数据旁路和轻量移位器，加入 `MulSimplePlugin` 和 `DivPlugin`。

| 项目 | 软件乘除 RV32I | 硬件乘除 RV32IM |
| --- | ---: | ---: |
| 50,000 次周期 | 56,350,021 | 55,250,021 |
| 周期/次 | 1127.00 | 1105.00 |
| DMIPS | 13.635 | 13.907 |
| DMIPS/MHz | 0.50501 | 0.51507 |
| LUT | 1817 | 2241 |
| FF | 1441 | 1581 |
| ALU | 324 | 358 |
| BSRAM | 6 | 6 |
| DSP | 未记录 | 2/8 |
| STA Fmax | 27.334 MHz | 29.315 MHz |

同频性能提高 1.99%。RV32IM 镜像由同一份 C 源码重新编译，反汇编确认包含 `mul` 和 `div`。编译目标改变后，编译器也可能调整其他指令，因此增益包含软件生成变化。测试采用相同的 50,000 次循环和计数器。DMIPS 按标称频率换算。

SRAM 校验、JTAG 回读和 Dhrystone 自检通过。未写 Flash。布线仍有 PR1014 通用时钟布线警告。

## 复现

```powershell
./script/jtag_port/build.ps1 -TwoStageMulDiv
./tests/dhrystone/build.ps1 -Rv32im
```

位流和日志位于 `build/jtag_two_stage_muldiv/`，固件位于 `build/dhrystone/rv32im/run-50000/`。下载方法见 [dhrystone.md](dhrystone.md)。
