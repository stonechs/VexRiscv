# V5.0.15 CPU 加载字节选择

基线为 [V5.0.14](fazy_v5.0.14.md)。默认配置的 CPU 子树减少 19 LUT，整机减少 30 LUT、10 CLS，Fmax 从 29.864 升至 33.572 MHz。与本轮开始的 V5.0.13 对比，整机减少 124 LUT、32 FF、60 CLS，降幅分别为 16.45%、16.33%、12.55%，增加 3 个 DSP。

## 变更、修复和限制

- MEM 按地址位 0 在两个半字内部并行选字节，再按地址位 1 选择半字。保持 LB/LBU、LH/LHU、LW 和普通写回路径的时序及扩展规则。无新增流水级，无指令功能修复。
- Gowin 在结构调整后重新映射了其他逻辑。默认配置的加载器子树从 122 降到 114 LUT，计时器从 5 降到 4 LUT。整机节省的 30 LUT 包含这些变化。外部写回模式的整机 LUT 与上版持平。
- 默认模式 CPU 子树从本轮开始的 385 增至 409 LUT。布线网表中，原先位于总线侧的 24 个 SB/SH 数据复制 LUT 在 DSP 写选择开启后归入 CPU。CPU 指标沿用原始综合报告，未扣减这 24 个 LUT。
- 以 CLS 最少为目标，选择 DspOutputReg=1、SocDsp=3。若需保留两个 DSP 给其他外设，SocDsp=1 比默认多占 9 CLS。SocDsp=0 保持本轮开始的 DSP 总数，仍节省 29 LUT 和 18 CLS。全部配置使用 8 块 BSRAM。

## 资源和跑分

|配置|CPU LUT / FF / ALU|整机 LUT / FF / ALU|CLS|DSP|Fmax MHz|CoreMark/MHz|CoreMark @ Fmax|CoreMark @ 27 MHz|DMIPS/MHz|Setup / Hold ns|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|V5.0.13 默认|385 / 66 / 45|754 / 196 / 50|478|2|32.513|2.8981|94.22|78.25|1.1903|6.280 / 0.418|
|V5.0.14 默认|428 / 66 / 45|660 / 164 / 50|428|5|29.864|2.8981|86.55|78.25|1.1903|1.776 / 0.678|
|V5.0.15 仅合并回读|385 / 66 / 45|725 / 196 / 50|460|2|32.588|2.8981|94.44|78.25|1.1903|6.352 / 0.708|
|V5.0.15 加 DSP 计时器|387 / 66 / 45|662 / 164 / 50|427|3|29.924|2.8981|86.72|78.25|1.1903|1.810 / 0.418|
|V5.0.15 DSP 写回，默认|409 / 66 / 45|630 / 164 / 50|418|5|33.572|2.8981|97.29|78.25|1.1903|3.626 / 0.558|
|V5.0.15 外部写回|408 / 97 / 45|635 / 195 / 50|427|5|31.159|2.8981|90.30|78.25|1.1903|4.944 / 0.414|

同一器件、约束、布局选项 2 和布线选项 1。CPU 资源取综合报告 system_cpu 子树，整机取布线报告。四组均生成位流，27 MHz 下 Setup / Hold 违例和 TNS 均为零。默认最差 Setup 路径从数据 RAM 输出到寄存器堆写口。布线网表的启动镜像与 V5.0.13 的 8192 字节逐字节一致。

## 验证

四组配置的 CoreMark 均为 345058 周期、250881 条退休指令，Dhrystone 100 次均为 47816 周期、36213 条退休指令。各频率总分由仿真分数折算，未上板，未采集代码覆盖率。

SocDsp=3 的 DSP 写回、外部写回独立回归分别通过 48/48、46/46。两种模式各补测 45000 项字节、半字、字和普通写回检查。SocDsp=0 和 1 仅运行布线、加载器与计时器定向测试及两项跑分。详见[回归报告](fazy_reports/v5015_regression.md)和[机读数据](fazy_reports/v5015.json)。

检出 fazy-v5.0.15 后运行以下命令。SocDsp 指 CPU 以外额外占用的 DSP 数量。

```powershell
./script/release_fazy/build.ps1 -Version 5.0.15
./script/release_fazy/build.ps1 -Version 5.0.15 -DspOutputReg 0
./script/release_fazy/build.ps1 -Version 5.0.15 -SocDsp 1
./script/release_fazy/build.ps1 -Version 5.0.15 -SocDsp 0
python -B script/release_fazy/test_dsp.py
python -B script/release_fazy/test_dsp.py --dsp-output-reg 0
python -B script/release_fazy/benchmark.py build/v5015_soc
```
