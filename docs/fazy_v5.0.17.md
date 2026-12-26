# V5.0.17 乘移与 ALU 写回复用

基线为 `fazy-v5.0.16`，本版标签为 `fazy-v5.0.17`。保持默认 `SocDsp=0`、`DspOutputReg=1` 和 27 MHz 板上时钟。

## 资源与跑分

|版本与写回模式|CPU LUT / FF / ALU|整机 LUT / FF / ALU|CLS|Fmax MHz|CoreMark/MHz|CoreMark @ Fmax|CoreMark @ 27 MHz|DMIPS/MHz|
|---|---:|---:|---:|---:|---:|---:|---:|---:|
|V5.0.16 DSP|385 / 66 / 45|725 / 196 / 50|460|32.588|2.898064|94.44|78.25|1.190296|
|V5.0.17 DSP|312 / 66 / 45|651 / 196 / 50|437|32.647|2.898064|94.61|78.25|1.190296|
|V5.0.16 外部|401 / 97 / 45|746 / 227 / 50|478|32.818|2.898064|95.11|78.25|1.190296|
|V5.0.17 外部|401 / 97 / 45|746 / 227 / 50|477|32.231|2.898064|93.41|78.25|1.190296|

默认模式 CPU 少 73 LUT（18.96%），整机少 74 LUT（10.21%），CLS 少 23（5.00%）。FF 和 ALU 均不变。四组配置均用 2 个 DSP、8 块 BSRAM。外部写回保留原数据路径，本次布线少 1 CLS，Fmax 下降 0.587 MHz。

CPU 取综合报告的 system_cpu 子树，整机和 CLS 取布线报告。器件为 GW1NSR-LV4CQN48PC6/I5，工具为 Gowin V1.9.11.03 Education，布局选项 2、布线选项 1。全局 Fmax 是一次布线的静态时序结果。默认模式的 0.059 MHz 增幅很小，不足以说明稳定提速。27 MHz 下默认和外部模式的最差 Setup / Hold 裕量分别为 6.407 / 0.441 ns 和 6.011 / 0.708 ns，均无违例，TNS 均为 0。默认模式最差建立路径由 EX 操作码寄存器到指令 RAM 地址端。

两种模式沿用基线固件。CoreMark 为 345058 周期、250881 条退休指令和 62563 拍 RAW 暂停。Dhrystone 100 次为 47816 周期、36213 条退休指令和 6501 拍 RAW 暂停。两项均与基线一致。总分根据 RTL 仿真周期和频率折算，未进行实板测量。

## 改动和面积来源

- EX 使每位加减结果和按位逻辑结果通过 Gowin 的 MUX2_LUT5 进入乘法器 A 端。SLT、SLTU 及其立即数形式将比较结果置于 A[32]，更高位清零，B 为 1，取积的高 32 位。低 32 位无需为比较单独清零。
- MEM 在原乘积高低字选择 LUT4 中加入扩展控制。窄加载时，位 31 至 8 可直接输出符号位或 0，低字节仍提供地址低位。用专用选择器接入总线数据，分别按字节、半字和字选择有效部分。高低字选择位和 DSP 仍使用同一暂停使能。
- 综合报告中，乘移子模块从 74 降到 42 LUT，CPU 其余逻辑从 311 降到 270 LUT。按布线网表层级计数，CPU 的 LUT2 / LUT3 / LUT4 从 20 / 69 / 295 变为 25 / 48 / 238，专用 MUX2_LUT5 从 15 增到 79。新增的 64 个专用选择器在 EX 和 MEM 各占 32 个。布线层级 LUT 合计在两版中都比综合子树少 1。专用选择器有配对和布线限制，实际 CLS 的降幅小于 LUT 降幅。

## 方案筛选

下表为默认模式的独立试布线，均使用相同器件、约束和工具选项。仅最后一行作为正式结果。各项节省量不能直接相加。

|试验|CPU LUT|整机 LUT|CLS|Fmax MHz|
|---|---:|---:|---:|---:|
|仅更改 ALU 合并与比较结果|357|693|472|32.649|
|仅合并 MEM 高 24 位与乘积选择|361|697|445|29.219|
|Scala 合并 ALU 和 MEM 高 24 位|328|663|448|28.372|
|再把低字节改为专用选择器，试验网表|312|651|437|32.340|
|上述试验另加移位量前缀异或|315|652|443|32.188|
|上述低字节试验另加独立符号译码|319|662|447|33.007|
|V5.0.17 正式 Scala 构建|312|651|437|32.647|

仅改 ALU 时 CLS 反而增加 12，最终采用整条写回路径合并的方案。保留原移位因子生成逻辑。试验产物位于工作树外的 `experiments/fazy-v5017`，未对所有试验变体进行功能回归。早期试验中出现未驱动的选择信号，相应数据已排除。

## 修复、验证与限制

- 旧测试台只驱动 DSP 前进或强制覆盖 MEM 操作数，会绕过新的扩展逻辑。现统一推进 MEM 和 DSP，并用 EX 的 ADDI 生成普通结果。独立 DSP 测试在首拍前给厂商 mux2 仿真原语提供选择位跳变。修正后重跑通过，新增四种比较指令断言。
- [独立回归报告](fazy_reports/v5017_regression.md)和[机读数据](fazy_reports/v5017.json)记录两种模式的测试、耗时、跑分和镜像哈希。两种模式均从最终 Scala 重新生成 RTL，SHA-256 与正式构建一致。
- 默认模式额外通过 6912 次布线后网表功能检查，覆盖加减、位逻辑、比较、四种乘法、三种移位的所有移位量、各对齐加载和停顿保持。测试注入指令 RAM、寄存器读口和数据 RAM 输出，控制流水线使能，在寄存器堆写入端取样。未回标 SDF，时序以静态报告为准。
- 专用选择器依赖当前器件和总线读数据的 LUT 映射。更换 FPGA、总线数据源或工具版本后需重做布局布线。网表测试引用本版默认实现的内部名称。未采集代码覆盖率，未测试本版可选的 SocDsp=1、3。

## 复现

在对应标签的工作树中使用空构建目录。网表测试需要将 Icarus Verilog 加入 PATH。

```powershell
./script/release_fazy/build.ps1 -Version 5.0.17
./script/release_fazy/build.ps1 -Version 5.0.17 -DspOutputReg 0
python -B script/release_fazy/test_dsp.py
python -B script/release_fazy/test_dsp.py --dsp-output-reg 0
python -B script/release_fazy/benchmark.py build/v5017_socdsp0_soc
python -B script/release_fazy/benchmark.py build/v5017_ext_socdsp0_soc
$d = "build/v5017_socdsp0_soc"
$prim = "$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v"
iverilog -g2012 -DSYNTHESIS -s routed_tb -o "$d/routed.vvp" "$d/impl/pnr/MuraxV4.vo" $prim tests/fazy/v5017_routed_tb.v "$d/gw_jtag.v"
vvp "$d/routed.vvp"
```
