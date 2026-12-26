# V5.0.19 计时器进位链、SRC2 和 JTAG 地址优化

基线为 [V5.0.18](fazy_v5.0.18.md)（4f13e60c），本版标签为 `fazy-v5.0.19`。默认 `SocDsp=0`、`DspOutputReg=1`，保留外部寄存器模式。ISA、流水线、存储容量与板级时钟不变。本轮没有功能缺陷修复。

## 资源与性能

|版本及写回|CPU LUT / FF / ALU|整机 LUT / FF / ALU|整机 Logic|CLS|DSP|Fmax MHz|CoreMark/MHz|CoreMark @ Fmax|CoreMark @ 27 MHz|DMIPS/MHz|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|V5.0.18 DSP|337 / 66 / 45|613 / 196 / 50|663|430|2|31.078|2.898064|90.07|78.25|1.190296|
|V5.0.19 DSP|331 / 66 / 45|561 / 196 / 83|644|425|2|28.584|2.898064|82.84|78.25|1.190296|
|V5.0.18 外部|411 / 97 / 45|687 / 227 / 50|737|466|2|29.377|2.898064|85.14|78.25|1.190296|
|V5.0.19 外部|405 / 97 / 45|630 / 227 / 83|713|442|2|30.823|2.898064|89.33|78.25|1.190296|

CPU 取 Gowin 综合报告的 system_cpu 子树，整机取布线报告。四组均占 8 BSRAM。Logic 为 LUT、ALU、ROM16 之和，ROM16 均为 0。CLS 反映布局后的实际占用。器件 GW1NSR-LV4CQN48PC6/I5，Gowin V1.9.11.03 Education。Fmax 取单次布线的全局静态时序结果。跑分取 RTL 仿真，频率对应的总分为折算值，未上板。

- 默认模式少 52 LUT（8.48%），多 33 ALU，少 19 Logic（2.87%）和 5 CLS（1.16%）。FF、DSP 和 BSRAM 持平。Fmax 降低 2.494 MHz（8.02%），27 MHz 下的吞吐量不变。
- 外部寄存器模式少 57 LUT、多 33 ALU、少 24 Logic 和 24 CLS，Fmax 提升 1.446 MHz。相较本版默认模式，外部寄存器多用 69 LUT、31 FF 和 17 CLS。
- 两种模式 CoreMark 都用 345058 周期，退休 250881 条，RAW 暂停 62563 拍。Dhrystone 100 次都用 47816 周期，退休 36213 条，RAW 暂停 6501 拍。与上版一致。

## 面积分布和方案选择

|默认模式综合层级，独占 LUT|V5.0.18|V5.0.19|变化|
|---|---:|---:|---:|
|CPU 含乘移|337|331|−6|
|SoC 总线与控制|77|81|+4|
|Timer|51|5|−46|
|JTAG 加载器含 RAM 控制|118|114|−4|
|指令 RAM 接口|13|13|0|
|顶层、APB、GPIO|16|16|0|
|综合合计|612|560|−52|

1. Timer 保留同步清零和启动优先级，使用 32 位 Gowin CUP 进位链（ALU_MODE=6）取代分组计数和前缀使能。Timer 综合新增 32 ALU，整机布线新增 33 ALU。整机 LUT 减少主要来自此处。
2. SRC2 位 4 到 2 和位 10 到 5 共用同一选择方式，先合并 RS2 和立即数，再通过专用 MUX2_LUT5 选择 PC。位 1 到 0 依赖现有 PC 四字节对齐约束。默认网表中 MUX2_LUT5 从 109 增至 112。若以后加入压缩指令，需重新检查 PC 位 1。
3. JTAG 加载器在写应答、立即读应答或延迟读 Capture 时登记递增后地址的有效性。最后一个可请求字由协议范围和地址寄存器位宽共同限制。0x3000 仍送给总线判定，不能提前当作加载器地址错误。SET_ADDR 保留原有对齐及范围检查。
4. 保持布局选项 2。相同默认设计下，原布线选项 1 的 Fmax 为 27.046 MHz，最差 Setup 余量仅 0.064 ns。改用选项 2 后 CLS 不变，Fmax 提高至 28.584 MHz。另试过调整 JTAG 扫描寄存器使能，配合布线选项 1 达到 31.026 MHz，但占用 429 CLS，按面积优先保留 425 CLS 的方案。

27 MHz 下默认模式 Setup / Hold 最差余量为 1.205 / 0.558 ns，外部模式为 4.594 / 0.568 ns，两者均无时序违例。默认版最紧的半周期路径经过计时器读选择和写回通路，到寄存器堆写口。

## 验证与交付

- [独立回归报告](fazy_reports/v5019_regression.md) 和 [双模式统计](fazy_reports/v5019.json)。本轮未回归非默认 SocDsp=1、3，未做代码覆盖率插桩。
- 新增 JTAG 边界测试，覆盖板级延迟读、立即读、满地址空间和窄地址寄存器，V5.0.18 和 V5.0.19 均通过。另用四组参数对两版加载器进行随机对照，每组 100000 周期，所有输出一致。
- 默认版布线后数据通路和保持测试通过 8192 项。两种布线后网表各通过 96 项计时器进位、暂停和清零检查。网表测试注入内部信号，无 SDF，时序另由静态报告核查。
- 本地交付目录 `dist/V5.0.19` 含工程、位流、固件、工具、布线脚本和校验清单。25 个文件校验通过，工程 7 项引用有效。复制到独立目录执行 `gw_sh build_gowin.tcl` 后资源和 Fmax 一致，位流仅生成时间注释有差异。交付件与历史目录保持未跟踪。

## 复现

使用本版标签和空构建目录，将 OSS CAD Suite 的 bin、lib 加入 PATH。

```powershell
./script/release_fazy/build.ps1 -Version 5.0.19
./script/release_fazy/build.ps1 -Version 5.0.19 -DspOutputReg 0
python -B script/release_fazy/test_dsp.py
python -B script/release_fazy/test_dsp.py --dsp-output-reg 0
$d = "build/v5019_socdsp0_soc"
$prim = "$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v"
iverilog -g2012 -DSYNTHESIS -DFAZY_5018 -s routed_tb -o "$d/routed.vvp" "$d/impl/pnr/MuraxV4.vo" $prim tests/fazy/v5017_routed_tb.v "$d/gw_jtag.v"
vvp "$d/routed.vvp"
foreach ($dir in $d, "build/v5019_ext_socdsp0_soc") {
    python -B script/release_fazy/benchmark.py $dir
    iverilog -g2012 -s loader_boundary_tb -o "$dir/boundary.vvp" "$dir/rtl/jtag_user1_word_loader_ram.v" tests/fazy/v5019_loader_boundary_tb.v
    vvp "$dir/boundary.vvp"
    iverilog -g2012 -DSYNTHESIS -s timer_rollover_tb -o "$dir/timer.vvp" "$dir/MuraxJtag.v" $prim tests/fazy/v5018_timer_rollover_tb.v
    vvp "$dir/timer.vvp"
    iverilog -g2012 -DSYNTHESIS -s timer_routed_tb -o "$dir/timer_routed.vvp" "$dir/impl/pnr/MuraxV4.vo" $prim tests/fazy/v5019_timer_routed_tb.v "$dir/gw_jtag.v"
    vvp "$dir/timer_routed.vvp"
}
```
