# fazy V5.0.21 独立 PC 进位链与 STORE 数据复用

基于 [V5.0.20](fazy_v5.0.20.md)（1f392b42），本版标签为 `fazy-v5.0.21`。默认 `SocDsp=0`、`DspOutputReg=1`、`BoundsCheck=0`。选用方案 A 与后续实验方案①。未改 ISA、流水线级数、跳转周期、存储容量、固件或板级时钟。没有单独的功能缺陷修复。

## 资源与性能

CPU 取综合报告中的 system_cpu 子树，整机取布线报告。两列资源均为 LUT / FF / ALU。Logic 为 LUT 与 ALU 之和，CLS 为实际占用的逻辑簇。CM 表示 CoreMark，DM 表示 DMIPS。所有配置使用 8 BSRAM、2 DSP。器件为 GW1NSR-LV4CQN48PC6/I5，Gowin Education V1.9.11.03，布局与布线选项均为 2。

|版本及写回|越界检查|CPU|整机|Logic|CLS|Fmax MHz|CM/MHz|CM @27|CM @Fmax|DM/MHz|DM @27|DM @Fmax|Setup / Hold ns|
|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|V5.0.20 DSP|0|335/66/45|548/196/83|631|419|31.072|2.898064|78.25|90.05|1.190296|32.14|36.98|4.854 / 0.708|
|V5.0.21 DSP|0|315/66/43|520/196/79|599|400|30.990|2.898064|78.25|89.81|1.190296|32.14|36.89|4.769 / 0.709|
|V5.0.21 DSP|1|311/66/43|532/196/79|611|411|30.186|2.898064|78.25|87.48|1.190296|32.14|35.93|3.909 / 0.706|
|V5.0.21 外部|0|401/97/43|618/227/79|697|441|30.459|2.898064|78.25|88.27|1.190296|32.14|36.26|4.207 / 0.441|
|V5.0.21 外部|1|391/97/43|620/227/79|699|443|30.888|2.898064|78.25|89.52|1.190296|32.14|36.77|4.662 / 0.414|

默认配置相对上版减少 20 个 CPU LUT（5.97%）、28 个整机 LUT（5.11%）、4 个整机 ALU、19 个 CLS（4.53%），FF 不变。全局 Fmax 降低 0.082 MHz（0.26%）。正式 Scala 生成结果与实验方案①均为 520 LUT、400 CLS。实验单次布线为 30.253 MHz，正式版为 30.990 MHz。27 MHz 同频性能保持不变。总分按 RTL 仿真每 MHz 分数和频率折算，未实板测量。

## 实现与接口

- 默认 13 位 PC 使用一条独立的 11 位进位链计算保持、顺序和跳转地址。JALR 保留基址与立即数低两位产生的进位，再对齐到 4 字节。没有与 EX 主加法器或 JTAG 共用加法器。
- 访存和分支共享低位立即数选择。移位量取自寄存器和立即数选择之后、PC 选择之前。
- DSP 写回模式下，STORE 无需写回通用寄存器，乘法因子选择 LUT 在此期间透传 RS2 的低 8 位和高 16 位。位 15 至 8 沿用 SB 复制逻辑。LOAD 仍使用乘 1 保存地址。普通总线写数据在非写入周期不供消费者使用。
- CPU 新增 16 位 storeSource 输出，供 SoC 选择高半字。MUX2_LUT5 先选择 CPU 或加载器，MUX2_LUT6 仅在 CPU 窄写时复制低半字。JTAG 写入保留独立的 32 位数据和字节使能。默认整机网表含 120 个 MUX2_LUT5、16 个 MUX2_LUT6。外部寄存器模式保留原 RAM 写选择路径。
- CPU 与 SoC 需一起生成。关闭越界检查时继续沿用上版地址镜像行为，连续写过 0x2FFC 可能覆盖数据 RAM 起始位置。需要地址检查时使用 bounds 工程。

## 验证与交付

[回归报告](fazy_reports/v5021_regression.md) 和 [四组构建及跑分记录](fazy_reports/v5021.json) 包含本次结果。独立回归的 116 项检查均通过，其中含 38 项正式套件测试。主代理另执行以下验证。

- 四组固件哈希、计时周期、退休指令、RAW 及 DSP RAW 停顿数与 V5.0.20 默认版逐项核对。CoreMark 为 345058 周期、250881 条退休、62563 拍 RAW，其中 DSP 占 8181 拍。Dhrystone 100 次为 47816 周期、36213 条退休、6501 拍 RAW，其中 DSP 占 200 拍。
- 四组交替访问 RAM 和 APB，关闭越界检查各通过 334 项，开启各通过 332 项。另用 14 位 PC 对两种检查配置分别测试 0x2000 越界与恢复，以及 24576 项指令偏移。
- 四组配置均通过 USER1 串行加载仿真。测试通过 JTAG 写入指令，释放 CPU 执行三个 SW，再次 HOLD，逐字回读 0x80000000、123 和 0。
- 默认布线后网表通过 8192 项数据通路与暂停检查及 49152 项取指地址检查。后者注入指令、阶段输入和跳转判决条件，采样四片指令 RAM 的地址端口。层次引用适用于本版网表，重新布线后需核对。
- 本地 dist/V5.0.21 和其 bounds 子目录分别提供默认和开启检查的 DSP 写回工程。两套工程各校验 25 个文件和 7 个工程引用，在独立目录复建后位流仅创建时间注释不同。交付目录沿用原有方式，不纳入 Git。
- 未上板，未进行 SDF 回标、多种子时序统计、代码覆盖率插桩或 SocDsp=1、3 的完整回归。

## 复现

在本版标签的工作树根目录执行，使用空输出目录和项目原工具链。生成器使用固定的上游提交。

```powershell
foreach ($reg in 1,0) {
    foreach ($bc in 0,1) {
        ./script/release_fazy/build.ps1 -Version 5.0.21 -DspOutputReg $reg -BoundsCheck $bc
        python -B script/release_fazy/test_dsp.py --version 5.0.21 --dsp-output-reg $reg --bounds-check $bc
        $ext = if ($reg) { "" } else { "_ext" }
        $suffix = if ($bc) { "_bounds" } else { "" }
        python -B script/release_fazy/benchmark.py "build/v5021${ext}_socdsp0${suffix}_soc"
    }
}
$prim = "$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v"
$d = "build/v5021_socdsp0_soc"
foreach ($top in 'routed_tb','routed_pc') {
    $tb = if ($top -eq 'routed_pc') { 'v5021_routed_pc.v' } else { 'v5017_routed_tb.v' }
    iverilog -g2012 -DSYNTHESIS -DFAZY_5018 -s $top -o "$d/$top.vvp" "$d/impl/pnr/MuraxV4.vo" $prim "tests/fazy/$tb" "$d/gw_jtag.v"
    vvp "$d/$top.vvp"
}
```
