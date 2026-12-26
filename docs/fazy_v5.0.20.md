# V5.0.20 可选地址越界检查

基线为 [V5.0.19](fazy_v5.0.19.md)（0d60aeb5），标签为 `fazy-v5.0.20`。默认 `BoundsCheck=0`、`SocDsp=0`、`DspOutputReg=1`。本版增加编译选项，未修改指令集、流水线或存储容量。测试台改为观察外设实际 PSEL 端口，避免依赖被综合前端消去的中间信号。

## 开关与风险

使用 `script/release_fazy/build.ps1 -Version 5.0.20 -BoundsCheck 1` 恢复上版地址检查。省略参数即关闭。脚本同步设置 SpinalHDL 的 boundsCheck 和板级 Verilog 的 BOUNDS_CHECK，后者继续传给 JTAG 同步模块和 RAM 控制器。开关在构建时确定，切换时需整套重建。不要只修改 top.v，也不要混用两种配置的 RTL。

|路径|默认关闭|开启|
|---|---|---|
|JTAG SET_ADDR 和连续传输|取字地址低 12 位，递增自然回绕|校验位宽和协议范围，拒绝超过最后一个协议字或回绕后的请求|
|板级与 SoC 加载器|位 13 选指令或数据 RAM，存储器只接实际地址位|地址必须小于 0x3000。0x3000 在 JTAG 协议范围内，由板级返回总线错误|
|取指|取指 RAM 按物理地址位寻址|PC 宽度大于 13 时恢复原有 0x80002000 掩码检查。默认 13 位无额外判断|
|CPU 数据总线|地址位 31 为 0 时访问数据 RAM，为 1 时访问 APB|保留上版 RAM 掩码 0x80003000 与 D/E/F 高半字节窗口|
|APB|保留设备选择和外设自身寄存器译码，移除额外索引范围和未映射错误|恢复 GPIO 寄存器 0 至 2、Timer 寄存器 0 和 6 的筛选及未映射错误|

**关闭后越界写可能覆盖有效内容。** JTAG 从 0x2FFC 继续写会将 0x3000 映射到数据 RAM 的 0x2000，0x4000 映射到指令 RAM 的 0。CPU 低半地址空间按 4 KiB 数据 RAM 镜像，GPIO 偏移 0x14 可别名到 0x04。启用检查恢复上版的掩码译码，原本忽略的地址位仍会形成镜像。

字对齐、HOLD 总线所有权、忙时丢帧及 OVERFLOW 状态、真实总线错误应答保持有效。生成阶段仍检查固件镜像长度。以上条件独立于运行时地址范围。

## 资源与性能

|版本与写回|BoundsCheck|CPU LUT / FF / ALU|整机 LUT / FF / ALU|Logic|CLS|Fmax MHz|CoreMark/MHz|CoreMark @ Fmax|CoreMark @ 27 MHz|DMIPS/MHz|
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|V5.0.19 DSP|原有|331 / 66 / 45|561 / 196 / 83|644|425|28.584|2.898064|82.84|78.25|1.190296|
|V5.0.20 DSP|0|335 / 66 / 45|548 / 196 / 83|631|419|31.072|2.898064|90.05|78.25|1.190296|
|V5.0.20 DSP|1|331 / 66 / 45|561 / 196 / 83|644|425|28.584|2.898064|82.84|78.25|1.190296|
|V5.0.19 外部|原有|405 / 97 / 45|630 / 227 / 83|713|442|30.823|2.898064|89.33|78.25|1.190296|
|V5.0.20 外部|0|405 / 97 / 45|618 / 227 / 83|701|443|30.069|2.898064|87.14|78.25|1.190296|
|V5.0.20 外部|1|405 / 97 / 45|630 / 227 / 83|713|442|30.823|2.898064|89.33|78.25|1.190296|

所有配置使用 2 DSP、8 BSRAM。CPU 取综合报告 system_cpu 子树，整机取布线报告。器件 GW1NSR-LV4CQN48PC6/I5，Gowin Education V1.9.11.03，布局和布线选项均为 2。Fmax 取单次布线的全局静态时序结果。跑分取 RTL 仿真，总分按频率折算，未做实板验证。

- 默认版较上版少 13 LUT（2.32%）和 6 CLS（1.41%），Fmax 提高 2.488 MHz。JTAG 加载器从 114 降至 105 LUT，其中 RAM 控制器从 44 降至 35。SoC 总线与控制从 81 降至 73。CPU 层级重映射增加 4 LUT。外部寄存器模式少 12 LUT，但多占 1 CLS，Fmax 降低 0.754 MHz。
- 27 MHz 下默认 DSP 关闭和开启检查的最差 Setup / Hold 余量分别为 4.854 / 0.708 ns、1.205 / 0.558 ns。外部寄存器模式分别为 3.780 / 0.568 ns、4.594 / 0.568 ns。四组均无违例。
- 四组 CoreMark 都用 345058 周期，退休 250881 条，RAW 暂停 62563 拍。Dhrystone 100 次都用 47816 周期，退休 36213 条，RAW 暂停 6501 拍。两种写回开启检查的位流与 V5.0.19 对应位流均仅生成时间注释不同。

## 验证和交付

[独立回归报告](fazy_reports/v5020_regression.md) 和 [机器可读统计](fazy_reports/v5020.json)。主代理另执行以下检查。

- 四种板级 RTL 配置注入同步后的 USER1 令牌，核对地址错误、总线 ACK 和错误、实际 RAM 使能、回绕、未对齐和未持有总线场景。四种配置另各通过 192 项 CPU 总线和 APB 译码组合。
- 用 14 位 PC 单独生成两份 RTL，检查从 0 到 0x2000 再到 0 的取指响应。默认版布线后数据通路和保持测试通过 8192 项，未引入 SDF。
- 本地 `dist/V5.0.20` 为默认配置，子目录 `bounds` 为开启检查的 DSP 写回配置。两套工程各包含 25 个已校验文件、7 个有效工程引用。分别复制到独立目录并执行 `gw_sh build_gowin.tcl`，复建资源和 Fmax 一致，位流仅生成时间注释有差异。与历史版本一致，交付目录未纳入 Git。
- 未测非默认 SocDsp=1、3，未做代码覆盖率插桩。

## 复现

使用本版标签和空构建目录，将 OSS CAD Suite 的 bin、lib 加入 PATH。

```powershell
$prim = "$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v"
foreach ($reg in 1,0) {
    foreach ($bc in 0,1) {
        ./script/release_fazy/build.ps1 -Version 5.0.20 -DspOutputReg $reg -BoundsCheck $bc
        python -B script/release_fazy/test_dsp.py --dsp-output-reg $reg --bounds-check $bc
        $ext = if ($reg) { "" } else { "_ext" }
        $suffix = if ($bc) { "_bounds" } else { "" }
        $d = "build/v5020${ext}_socdsp0${suffix}_soc"
        python -B script/release_fazy/benchmark.py $d
        $rtl = (Get-ChildItem "$d/rtl/*.v").FullName
        foreach ($kind in 'board','decode') {
            $tb = "bounds_${kind}_tb"
            iverilog -g2012 -DSYNTHESIS -s $tb "-P$tb.CHECKED=$bc" -o "$d/$kind.vvp" "$d/MuraxJtag.v" "$d/gw_jtag.v" $prim $rtl "tests/fazy/v5020_$tb.v"
            Push-Location $d
            try { vvp "$kind.vvp" } finally { Pop-Location }
        }
    }
}
foreach ($bc in 0,1) {
    $d = (New-Item -Type Directory -Force "../experiments/fazy-v5020/pc14_$bc").FullName
    ./script/release_v4844/generate.ps1 -PcWidth 14 -BoundsCheck $bc -OutputDirectory $d
    iverilog -g2012 -DSYNTHESIS -s bounds_fetch_tb "-Pbounds_fetch_tb.CHECKED=$bc" -o "$d/fetch.vvp" "$d/MuraxJtag.v" $prim tests/fazy/v5020_bounds_fetch_tb.v
    Push-Location $d
    try { vvp fetch.vvp } finally { Pop-Location }
}
$d = "build/v5020_socdsp0_soc"
iverilog -g2012 -DSYNTHESIS -DFAZY_5018 -s routed_tb -o "$d/routed.vvp" "$d/impl/pnr/MuraxV4.vo" $prim tests/fazy/v5017_routed_tb.v "$d/gw_jtag.v"
vvp "$d/routed.vvp"
```
