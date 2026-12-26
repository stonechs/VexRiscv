# V5.0.16 默认配置调整

默认 SocDsp=0。计时器和 CPU/JTAG 写数据选择均使用普通逻辑，保留合并 RAM 回读的实现。同步调整 Scala、PowerShell 和回归入口。CPU 流水线逻辑沿用 V5.0.15。SocDsp=1、3 仍可显式选择。

## 资源和时序

|配置|CPU LUT/FF/ALU|整机 LUT/FF/ALU|CLS|DSP|BSRAM|Fmax MHz|Setup/Hold ns|
|---|---:|---:|---:|---:|---:|---:|---:|---:|
|V5.0.15 默认 SocDsp=3|409/66/45|630/164/50|418|5|8|33.572|3.626/0.558|
|V5.0.16 默认 SocDsp=0|385/66/45|725/196/50|460|2|8|32.588|6.352/0.708|
|V5.0.16 外部写回 SocDsp=0|401/97/45|746/227/50|478|2|8|32.818|3.283/0.708|
|V5.0.16 对照 SocDsp=1|387/66/45|662/164/50|427|3|8|29.924|1.810/0.418|
|V5.0.16 外部写回 SocDsp=1|389/97/45|667/195/50|436|3|8|28.557|2.020/0.709|

默认配置相对 V5.0.15 默认增加 95 LUT、32 FF、42 CLS，释放 3 个 DSP。Fmax 下降 0.984 MHz，约 2.93%。相对 V5.0.13 默认，整机减少 29 LUT、18 CLS。CPU 子树减少的 24 LUT 主要来自写数据复制逻辑的综合归属变化。CPU RTL 与上版一致。

## 跑分

|配置|CoreMark/MHz|CoreMark @ Fmax|CoreMark @ 27 MHz|DMIPS/MHz|
|---|---:|---:|---:|---:|
|V5.0.15 默认|2.898064|97.29|78.25|1.190296|
|V5.0.16 默认|2.898064|94.44|78.25|1.190296|
|V5.0.16 外部写回|2.898064|95.11|78.25|1.190296|

两种写回模式的 CoreMark 均为 345058 周期、250881 条退休指令，Dhrystone 100 次为 47816 周期、36213 条退休指令。每 MHz 分数保持一致。总分按频率折算。

## 验证

两组默认选择的布线均通过 27 MHz 约束，Setup/Hold 零违例。默认写回回归 58/58，外部写回 54/54，均无失败和跳过。未进行实板验证及代码覆盖率统计。

[回归报告](fazy_reports/v5016_regression.md)和[机读数据](fazy_reports/v5016.json)包含分类统计。

```powershell
./script/release_fazy/build.ps1 -Version 5.0.16
./script/release_fazy/build.ps1 -Version 5.0.16 -DspOutputReg 0
python -B script/release_fazy/test_dsp.py
python -B script/release_fazy/test_dsp.py --dsp-output-reg 0
```
