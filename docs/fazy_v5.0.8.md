# V5.0.8

## 变更

`DspOutputReg` 在 SpinalHDL 生成 RTL 时选择 EX 到 MEM 的结果寄存位置。省略参数时取 1。切换配置需要重新构建比特流，硬件中没有运行时选择开关。

|参数|普通运算|乘法、移位|结果保存|输出目录|
|---|---|---|---|---|
|0|绕过 DSP|组合乘法器|32 位外部寄存器，访存时低两位保存地址偏移| `build/v508_ext_soc` |
|1（默认）|结果乘 1|共用同一 DSP|MULT36X36 的 OUT0_REG，单独寄存高低字选择| `build/v508_soc` |

两种模式均在 MEM 可以推进时更新结果，停顿时保持。参数 0 仍使用 DSP 进行乘法和移位。

## 修复与已知问题

本版没有独立指令功能修复。两种配置均未满足 27 MHz 约束，未进行实板验证。

## 构建和测试

在 `fazy-v5.0.8` 工作树根目录运行。每种模式各自保留一份产物，构建脚本会拒绝覆盖已有的 `impl` 目录。产物存在时可以直接运行对应测试命令。

```powershell
./script/release_fazy/build.ps1 -Version 5.0.8 -DspOutputReg 0
python script/release_fazy/test_dsp.py --dsp-output-reg 0

./script/release_fazy/build.ps1 -Version 5.0.8 -DspOutputReg 1
python script/release_fazy/test_dsp.py --dsp-output-reg 1
```

直接调用 `GenerateArea` 时，第三个位置参数为 0 或 1。仅传入原来的两个参数会生成默认配置。

## 实现结果

|指标|0 外部寄存器|1 DSP 输出寄存器|
|---|---:|---:|
|CPU LUT / FF / ALU|478 / 99 / 45|480 / 68 / 45|
|整机 LUT / FF / ALU|847 / 229 / 50|849 / 198 / 50|
|CLS|537|537|
|BSRAM / DSP|8 / 2|8 / 2|
|Fmax MHz|24.310|25.725|
|sys_clk Setup TNS / 违例端点|−259.867 ns / 54|−164.252 ns / 52|
|sys_clk Hold TNS / 违例端点|0 ns / 0|0 ns / 0|

重新生成的 `MuraxJtag.v` 与各自的参考版本逐字节一致。布线网表 `MuraxV4.vo` 在排除生成时间注释后也分别一致。两种网表的 `OUT0_REG` 分别为 0 和 1。

|配置|参考版|RTL SHA-256|
|---|---|---|
|0|V5.0.5|`2d90c042a835ad55c188b1fe541df953d4389180fa3717c9395a43747098b7fb`|
|1|V5.0.7|`70c50b84656ee7019bb9e5f82553eaf46d45e5527eac9be2a17f186c8efadf26`|

新增 `ex_writeback_tb` 在 MEM 输入和旁路输出检查两种配置，覆盖普通运算、乘法高低字、移位、SLT 以及停顿和恢复。两种模式各通过 2560 次写回检查和 3328 次访存地址检查。

## 基准测试

|指标|0 外部寄存器|1 DSP 输出寄存器|
|---|---:|---:|
|CoreMark 周期 / 退休指令|282495 / 250881|282495 / 250881|
|CoreMark/MHz|3.5399|3.5399|
|按 Fmax 折算 CoreMark|86.05|91.06|
|Dhrystone 100 次周期 / 退休指令|41315 / 36213|41315 / 36213|
|DMIPS/MHz|1.3776|1.3776|

两种配置均重新综合、布线并生成比特流。回归核对 RTL 哈希后，复用各参考版本已编译的 Verilator 仿真器，重新运行基准固件、乘移和访存定向程序。27 MHz 未通过时序检查，因此不列该频率折算值。

[回归报告](fazy_reports/v508.json)记录了外部寄存器模式 21/21 项和 DSP 模式 22/22 项通过，包含单元、集成、静态及端到端检查。DSP 模式多一项内部寄存器测试。首次操作码和 JTAG 测试缺少依赖，DSP 模式静态检查缺少 GSR 实例，补齐测试环境后均已通过。未采集代码覆盖率。
