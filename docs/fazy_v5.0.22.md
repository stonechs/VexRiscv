# fazy V5.0.22 精简 EX 写回判决

基于 [V5.0.21](fazy_v5.0.21.md)（4a635705），本地标签为 `fazy-v5.0.22`。默认 `SocDsp=0`、`DspOutputReg=1`、`BoundsCheck=0`。本版仅简化 CPU 的寄存器写回判决，无单独功能缺陷修复。流水级、独立 PC 进位链、暂停、存储容量、JTAG 协议、定时器和固件均保持原样。

## 资源与性能

CPU 取 Gowin 综合报告的 system_cpu 子树，整机取布线结果。两列均为 LUT / FF / ALU。Logic 为整机 LUT 加 ALU。CLS 表示实际占用的逻辑簇。所有组合均用 8 BSRAM 和 2 DSP，器件为 GW1NSR-LV4CQN48PC6/I5，Gowin Education V1.9.11.03，布局与布线选项均为 2。CM 表示 CoreMark，DM 表示 DMIPS。

|版本及写回|越界检查|CPU|整机|Logic|CLS|Fmax MHz|CM/MHz|CM @27|CM @Fmax|DM/MHz|DM @27|DM @Fmax|Setup / Hold ns|
|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|V5.0.21 DSP|0|315/66/43|520/196/79|599|400|30.990|2.898064|78.25|89.81|1.190296|32.14|36.89|4.769 / 0.709|
|V5.0.22 DSP|0|312/66/43|513/196/79|592|399|30.966|2.898064|78.25|89.74|1.190296|32.14|36.86|4.744 / 0.709|
|V5.0.22 DSP|1|312/66/43|528/196/79|607|410|30.830|2.898064|78.25|89.35|1.190296|32.14|36.70|4.602 / 0.558|
|V5.0.22 外部|0|396/97/43|607/227/79|686|439|31.285|2.898064|78.25|90.67|1.190296|32.14|37.24|5.073 / 0.411|
|V5.0.22 外部|1|396/97/43|622/227/79|701|443|28.986|2.898064|78.25|84.00|1.190296|32.14|34.50|2.538 / 0.565|

默认配置的 CPU 少 3 LUT（0.95%），整机少 7 LUT（1.35%）、1 CLS（0.25%）。FF、ALU 不变。全局 Fmax 下降 0.024 MHz（0.08%）。整机还包含综合工具跨层次映射的变化。在综合报告中，CPU、SoC 自身、APB 桥和板级分别少 3、3、2、1 LUT，loader 和定时器各多 1 LUT。

按相同配置与上版比较，开启检查的 DSP 版整机少 4 LUT，外部写回关闭检查时少 11 LUT。外部写回开启检查时，CPU 多 5 LUT，整机从 620 增到 622 LUT，CLS 仍为 443，Fmax 从 30.888 降到 28.986 MHz。四组均满足 27 MHz。频率取单次布线静态时序，分数按仿真每 MHz 得分折算。CoreMark 单次短测未达到正式 10 秒计分要求。

## 实现与取舍

[AreaPipeline.scala](../src/area/scala/AreaPipeline.scala) 在 EX 使用重编码后的操作码。对支持的指令，位 6 为 1 时由位 2、3 区分跳转和条件分支，位 6 为 0 时由位 4 识别整数和 U 型结果，LOAD 复用访存使能与读写方向。删除了写回判决中对 funct3 和完整 SYSTEM 操作码的重复判断。EX 和物理 RF 端的 x0 保护均保留。修改指令集或主操作码编码时需重新核对该判决。

实验在 D:/CodexWork/Vex/experiments/fazy-v5022/ 中隔离进行。下表为生成 RTL 的筛选数据，仅选定方案进入正式 Scala 构建及四组验证。

|实验|CPU LUT|整机 LUT|CLS|Fmax MHz|取舍|
|---|---:|---:|---:|---:|---|
|l，LOAD 先选半字再选字节|311|520|407|30.431|整机 LUT 不变，CLS 增加|
|n_x_c_j，简化写回和逻辑译码，JTAG 字地址使用专用选择器|311|506|409|31.663|比正式版多 10 CLS，且移除第二处 x0 保护，未采用|
|n_x_j_ack，复用加载器请求状态产生 ACK|302|507|406|30.448|少 1 FF，但 CLS 增加且涉及板级握手|
|oa，写回复用访存译码|312|513|399|30.966|采用，保留原板级接口和两处 x0 保护|

直接将 RAM 地址接到 MUX2_LUT5 缺少必要的 LUT 输入，Gowin 报 CK3001。LOAD 末级直接改接 MUX2_LUT6 时输入类型不符，报 CK2068。两类均未生成可用位流。JTAG 和 PC 加法器共用仍保留为备选。

## 验证与交付

[独立回归](fazy_reports/v5022_regression.md) 共 111 项通过，含 42 个正式子测试、4 次写回复测和 44 项构建证据检查。四组 lint 非致命警告各类数量与 V5.0.21 相同。[四组结果及哈希](fazy_reports/v5022.json) 另收录以下验证。

- 新增 [写回判决测试](../tests/fazy/v5022_write_valid_tb.v)，遍历 32 个主操作码输入、8 个 funct3 和 32 个 rd。每组验证 8192 个组合，核对 EX、MEM、暂停及物理写使能。另用独立真值表与 V5.0.21 比较。
- 四组固件 SHA-256、周期、退休指令和暂停数均与基线相同。CoreMark 345058 周期、250881 条退休、62563 拍 RAW，其中 DSP 占 8181 拍。Dhrystone 100 次为 47816 周期、36213 条退休、6501 拍 RAW，其中 DSP 占 200 拍。
- 四组通过 USER1 串行加载和执行后回读。RAM 和 APB 交替读响应测试在关闭检查时每组 334 项，开启时每组 332 项。另在 14 位 PC 下验证两种检查配置的越界取指和每组 24576 项偏移。
- 默认布线后功能仿真通过 8192 项数据通路与暂停检查和 49152 项取指地址检查。早期测试只注入跳转判决，遗漏新网表独立使用的 EX 使能，导致 JALR 进位用例相差 4 字节。最终从 EX 有效信号和 RF 输出施加激励，跳转判决、低位进位和 PC 结果均由网表计算。测试使用本版层次名。
- 本地 dist/V5.0.22 和 bounds 子目录提供两组 DSP 写回工程。每组校验 25 个文件和 7 个工程引用，独立复建位流仅创建时间注释不同。交付目录沿用原有方式，不纳入 Git。
- 未上板，未做 SDF 回标、多种子统计、代码覆盖率插桩或 SocDsp=1、3 的完整回归。默认关闭越界检查时仍有地址镜像，连续写过 0x2FFC 可能覆盖数据 RAM 起始位置。需要检查时使用 bounds 工程。

## 复现

在本版标签的工作树根目录执行，使用空输出目录和项目原工具链。生成器使用固定的上游提交。

```powershell
foreach ($reg in 1,0) {
    foreach ($bc in 0,1) {
        ./script/release_fazy/build.ps1 -Version 5.0.22 -DspOutputReg $reg -BoundsCheck $bc
        python -B script/release_fazy/test_dsp.py --version 5.0.22 --dsp-output-reg $reg --bounds-check $bc
        $ext = if ($reg) { "" } else { "_ext" }
        $suffix = if ($bc) { "_bounds" } else { "" }
        python -B script/release_fazy/benchmark.py "build/v5022${ext}_socdsp0${suffix}_soc"
    }
}
$prim = "$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v"
$d = "build/v5022_socdsp0_soc"
foreach ($top in 'routed_tb','routed_pc') {
    $tb = if ($top -eq 'routed_pc') { 'v5021_routed_pc.v' } else { 'v5017_routed_tb.v' }
    iverilog -g2012 -DSYNTHESIS -DFAZY_5018 -DFAZY_5022 -s $top -o "$d/$top.vvp" "$d/impl/pnr/MuraxV4.vo" $prim "tests/fazy/$tb" "$d/gw_jtag.v"
    vvp "$d/$top.vvp"
}
```
