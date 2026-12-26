# V5.0.18 RAM 写入、操作数选择和计时器优化

基线为 [V5.0.17](fazy_v5.0.17.md)，本版标签为 `fazy-v5.0.18`。默认 `SocDsp=0`、`DspOutputReg=1`。以整机面积为优先，保留 ISA、时钟和现有流水线。没有新增指令功能修复。

## 资源与性能

|版本及写回|CPU LUT / FF / ALU|整机 LUT / FF / ALU|CLS|DSP|Fmax MHz|CoreMark/MHz|CoreMark @ Fmax|CoreMark @ 27 MHz|DMIPS/MHz|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|V5.0.17 DSP|312 / 66 / 45|651 / 196 / 50|437|2|32.647|2.898064|94.61|78.25|1.190296|
|V5.0.18 DSP|337 / 66 / 45|613 / 196 / 50|430|2|31.078|2.898064|90.07|78.25|1.190296|
|V5.0.18 另加乘加器试验|337 / 66 / 13|616 / 196 / 16|435|3|31.232|2.898064|90.51|78.25|1.190296|
|V5.0.17 外部|401 / 97 / 45|746 / 227 / 50|477|2|32.231|2.898064|93.41|78.25|1.190296|
|V5.0.18 外部|411 / 97 / 45|687 / 227 / 50|466|2|29.377|2.898064|85.14|78.25|1.190296|

CPU 取综合报告的 system_cpu 子树，整机取布线报告。均使用 8 块 BSRAM。器件为 GW1NSR-LV4CQN48PC6/I5，Gowin V1.9.11.03 Education，布局选项 2、布线选项 1。Fmax 为单次布线的全局静态时序结果，跑分用 RTL 仿真和频率折算，未上板。

默认版整机少 38 LUT（5.84%）、7 CLS（1.60%），FF 和 ALU 持平。Fmax 降低 1.569 MHz（4.81%）。27 MHz 下默认和外部模式的最差 Setup / Hold 余量分别为 2.864 / 0.560 ns 和 2.998 / 0.708 ns，违例和 TNS 均为零。默认模式最紧的半周期路径从数据 RAM 经加载扩展和写回选择到寄存器堆写口。

本版两种模式和乘加试验均跑完 CoreMark（345058 周期、250881 条退休指令、62563 拍 RAW 暂停）及 Dhrystone 100 次（47816 周期、36213 条退休指令、6501 拍 RAW 暂停）。周期与基线一致。

## 面积变化

|默认模式综合层级，独占 LUT|V5.0.17|V5.0.18|变化|
|---|---:|---:|---:|
|CPU 含乘移|312|337|+25|
|SoC 总线与控制|135|77|-58|
|Timer|58|51|-7|
|JTAG 加载器含 RAM 控制|117|118|+1|
|指令 RAM 接口|14|13|-1|
|顶层、APB、GPIO|14|16|+2|
|综合合计|650|612|-38|

- RAM 写数据的高 24 位用 MUX2_LUT5 在 SB/SH 复制结果和 JTAG 扫描寄存器之间选择。低 8 位来自寄存器堆 BSRAM，保留普通选择。旧版 24 个复制 LUT 归在总线层。新网表在 CPU 层可数出 24 个写数据 LUT 和 1 个大小译码 LUT，其他逻辑也有重映射。CPU 与总线相加从 447 降至 414 LUT。整机专用 MUX2_LUT5 从 79 增至 109，配对约束使 CLS 收益小于 LUT 收益。
- SRC2 位 10 到 5 先合并 RS2 和立即数，再通过专用选择器接入 PC。第二读口分别计算 Decode 和暂停 EX 的寄存器地址，再选择重读地址。JALR 仍由第二口读 rs1。
- 计数器使用同一时钟域的同步复位，与 APB 启动清零共享复位条件。计数寄存器在有效时钟沿清零，板级复位控制器会保持复位多个周期。运行标志保持原有复位方式。若移植到只有异步窄复位脉冲的系统，需重新检查。
- 两版布线 LUT 均比综合合计多 1。另试过用独立 RAM 端口连接 CPU 与加载器，目标器件拒绝 DPB 原语（RP0011），该试验不计入资源比较。

## 加法利用乘法器

当前 MULT36X36 只有乘法数据输入，普通运算在 EX 算完，乘 1 后暂存于其输出寄存器。该原语没有独立加数端口。为了保留完整的 32×32 乘法及高字指令，另试了一个组合 MULTALU36X18。将 SRC1 零扩展到 C，SRC2 零扩展到 B，18 位有符号 A 取 +1 或 -1。结果为 SRC1 ± SRC2，输出位 32 与减法控制位异或后得到原进位链的进位或无借位信号。具体连接见[原语测试](../tests/fazy/v5018_mac_tb.v)。

以本版默认 RTL 为对照，仅替换 EX 的 32 位加减进位链。试验通过 8204 项加减和进位检查以及两项跑分。CPU 少 32 个 ALU，整机少 34 个 ALU，另外两个来自工具映射差异。整机多 1 DSP、3 LUT、5 CLS，未采用。该路径未执行完整版本回归。详细数据和哈希见[统计文件](fazy_reports/v5018.json)。

## 验证与交付

- [独立回归](fazy_reports/v5018_regression.md)两种模式合计 100/100，含 JTAG、定向程序和计时器回绕复位。未采集代码覆盖率，未测试本版可选的 SocDsp=1、3。
- 默认版[布线后网表测试](../tests/fazy/v5017_routed_tb.v)通过 8192 项，包含原 6912 项、AUIPC、暂停保持、SB/SH/SW、加载器写选择及 JALR 重读。测试注入 RAM / RF 输出和控制信号，检查物理写口数据及读地址。没有回标 SDF。旧版网表按原选项重跑 6912 项通过。
- 本地交付目录 `dist/V5.0.18` 含正式默认位流、RTL、约束、工程、固件和 JTAG 工具。独立复制工程并以相同选项重建，配置 .bin 逐字节相同，.fs 仅生成时间注释不同。默认位流 SHA-256 为 `15d30d0679edd6adce6237b4fe46f5cce6a771be77193e4d82bfd013b3b975cc`。

## 复现

使用对应标签和空构建目录。Icarus 仿真需将 OSS CAD Suite 的 bin 与 lib 加入 PATH。

```powershell
./script/release_fazy/build.ps1 -Version 5.0.18
./script/release_fazy/build.ps1 -Version 5.0.18 -DspOutputReg 0
python -B script/release_fazy/test_dsp.py
python -B script/release_fazy/test_dsp.py --dsp-output-reg 0
python -B script/release_fazy/benchmark.py build/v5018_socdsp0_soc
python -B script/release_fazy/benchmark.py build/v5018_ext_socdsp0_soc
$d = "build/v5018_socdsp0_soc"
$prim = "$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v"
iverilog -g2012 -DSYNTHESIS -DFAZY_5018 -s routed_tb -o "$d/routed.vvp" "$d/impl/pnr/MuraxV4.vo" $prim tests/fazy/v5017_routed_tb.v "$d/gw_jtag.v"
vvp "$d/routed.vvp"
iverilog -g2012 -DSYNTHESIS -s mac_tb -o "$d/mac.vvp" $prim tests/fazy/v5018_mac_tb.v
vvp "$d/mac.vvp"
foreach ($dir in $d, "build/v5018_ext_socdsp0_soc") {
    iverilog -g2012 -DSYNTHESIS -s timer_rollover_tb -o "$dir/timer.vvp" "$dir/MuraxJtag.v" $prim tests/fazy/v5018_timer_rollover_tb.v
    vvp "$dir/timer.vvp"
}
```
