# V5.0.13 SRC1 精简

基线为 V5.0.12。默认 DSP 配置的 CPU LUT 从 389 降至 385。整机 LUT 从 753 增至 754，CLS 从 477 增至 478。Fmax 从 32.108 升至 32.513 MHz。10% 面积目标尚未达到。

## 变更、修复与已知问题

- 移除无 CSR 配置中不使用的 URS1 选择及其译码。SRC1 仍支持寄存器、PC+4 和 U 型立即数。
- 清除无 CSR 配置残留的 zimm 控制。恢复 CSR 时须恢复该路径并验证。
- 默认配置整机面积略增。外部寄存器模式 Fmax 从 33.398 降至 29.678 MHz，仍通过 27 MHz 约束。

## 资源与性能

|版本与配置|CPU LUT / FF / ALU|整机 LUT / FF / ALU|CLS|Fmax MHz|CoreMark/MHz|CoreMark @ Fmax|CoreMark @ 27 MHz|DMIPS/MHz|
|---|---:|---:|---:|---:|---:|---:|---:|---:|
|V5.0.12 DSP|389 / 66 / 45|753 / 196 / 50|477|32.108|2.8981|93.05|78.25|1.1903|
|V5.0.13 DSP|385 / 66 / 45|754 / 196 / 50|478|32.513|2.8981|94.22|78.25|1.1903|
|V5.0.12 外部|396 / 97 / 45|764 / 227 / 50|495|33.398|2.8981|96.79|78.25|1.1903|
|V5.0.13 外部|385 / 97 / 45|764 / 227 / 50|490|29.678|2.8981|86.01|78.25|1.1903|

两种模式均使用 8 块 BSRAM、2 个 DSP。CPU LUT 取综合报告的 system_cpu 子树，整机 LUT、FF、ALU 和 CLS 取布线报告。CPU LUT 分别减少 1.03% 和 2.78%。默认整机 CLS 增加 1，外部模式减少 5。Fmax 总分按仿真每 MHz 分数折算，未进行实板测试。

27 MHz 下默认 Setup / Hold 最差裕量为 6.280 / 0.418 ns，外部模式为 1.672 / 0.414 ns。两种模式的 Setup 和 Hold 均无违例，TNS 为 0。

## 回归

默认模式 47/47，外部模式 45/45，均无失败或跳过。CoreMark 为 345058 周期、250881 条退休指令，Dhrystone 100 次为 47816 周期、36213 条退休指令，与 V5.0.12 一致。针对已裁剪 CSR，将内部 zimm 值断言改为无写回和访存副作用检查。未采集代码覆盖率，Lint 使用非致命警告模式。

分类统计及耗时见[回归报告](fazy_reports/v5013_regression.md)，资源、镜像校验和及测试数据见[统计文件](fazy_reports/v5013.json)。其他方案见[面积试验](fazy_v5.0.13_study.md)。

```powershell
./script/release_fazy/build.ps1 -Version 5.0.13
./script/release_fazy/build.ps1 -Version 5.0.13 -DspOutputReg 0
python -B script/release_fazy/test_dsp.py
python -B script/release_fazy/test_dsp.py --dsp-output-reg 0
```
