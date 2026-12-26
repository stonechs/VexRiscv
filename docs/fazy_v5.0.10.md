# V5.0.10 MEM 状态精简

基线为 `fazy-v5.0.8`。本版保留原来的主操作码编码、EX 译码和 32 寄存器配置。V5.0.9 的全面提前译码及 RV32E 未合入。

## 变更与已知问题

MEM 的 BYPASSABLE_MEMORY_STAGE 固定为有效。有效写回结果在 MEM 可用，加载仍等待总线响应。Store 命令在 EX 接受后完成，不需要 MEM 的访存响应处理。将 MEMORY_ENABLE 和 MEMORY_STORE 合为一个待读取位。

两种 DSP 写回模式均保留。默认 DSP 模式的 CLS 比基线增加 3，外部寄存器模式保持 537 CLS。两种模式均未满足 27 MHz 时序约束。

## 资源与时序

|配置|CPU LUT / FF / ALU|整机 LUT / FF / ALU|CLS|Fmax MHz|Setup TNS ns / 端点|
|---|---:|---:|---:|---:|---:|
|V5.0.8 DSP|480 / 68 / 45|849 / 198 / 50|537|25.725|−164.252 / 52|
|V5.0.10 DSP|484 / 66 / 45|853 / 196 / 50|540|26.298|−107.321 / 43|
|V5.0.8 外部|478 / 99 / 45|847 / 229 / 50|537|24.310|−259.867 / 54|
|V5.0.10 外部|475 / 97 / 45|837 / 227 / 50|537|25.781|−156.803 / 44|

四种配置均使用 8 BSRAM、2 DSP。Hold TNS 均为 0。CPU 资源取综合报告，整机资源取布线报告。CPU FF 数由布线网表实例核对。

## 回归与性能

两种模式的 CoreMark 均为 282495 周期、250881 条退休指令，3.5399/MHz。Dhrystone 100 次均为 41315 周期、36213 条退休指令，1.3776 DMIPS/MHz。与 V5.0.8 一致。

|类别|DSP 输出通过数|外部寄存器通过数|
|---|---:|---:|
|单元|14/14|13/13|
|集成|1/1|1/1|
|端到端|4/4|4/4|
|静态|3/3|3/3|
|仿真构建|2/2|2/2|
|测试编译|15/15|14/14|
|镜像准备|4/4|4/4|

最终均无失败或跳过。首次测试路径、GSR 包装及并行编译内存问题已处理。未采集代码覆盖率，未进行实板验证。详细记录见 [回归报告](fazy_reports/v5010.json)。

## 构建

```powershell
./script/release_fazy/build.ps1 -Version 5.0.10
./script/release_fazy/build.ps1 -Version 5.0.10 -DspOutputReg 0
python -B script/release_fazy/test_dsp.py
python -B script/release_fazy/test_dsp.py --dsp-output-reg 0
```
