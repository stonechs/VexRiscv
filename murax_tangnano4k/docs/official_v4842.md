# V4.8.42 取指偏移译码与高位基址选择

相对 [V4.8.41](official_v4841.md)，CPU 减少 **27 LUT（4.45%）和 4 ALU（8.16%）**，FF 不变。整机布线少 15 LUT 和 6 ALU，多 1 CLS。全局 Fmax 达到 25.088 MHz，板级 27 MHz 时序仍未收敛。无独立功能修复，未上板。

## 资源和时序

|指标|V4.8.41|V4.8.42|
|---|---:|---:|
|CPU 综合 LUT / FF / ALU|607 / 137 / 49|580 / 137 / 45|
|其中 EX 乘移模块 LUT|71|72|
|Murax 自身 / 含子模块 LUT|120 / 804|118 / 787|
|整机综合 LUT|961|946|
|整机布线 LUT / FF / ALU|962 / 267 / 56|947 / 267 / 50|
|CLS / BSRAM / DSP|604 / 8 / 2|605 / 8 / 2|
|CPU 网表 MUX2_LUT5|0|10|
|全局 Fmax MHz|24.925|25.088|
|27 MHz Setup / Hold 违规端点|55 / 0|49 / 0|

CPU 取 impl/gwsynthesis/MuraxV4_syn_rsc.xml 的 system_cpu 子树，整机取 impl/pnr/MuraxV4.rpt.txt。Gowin Education 1.9.11.03，GW1NSR-LV4CQN48PC6/I5。CPU LUT 节省没有全部反映在整机上。综合后 Murax 自身少 2 LUT，指令 RAM 接口、GPIO、定时器和加载器分别多 1、3、8、2 LUT。外设、乘移和板级源码未改动，这些数字包含自动映射变化。专用选择器对两侧 LUT 的布局有要求，实际占用的 CLS 未减少。

布局保持 2，布线从 1 改为 2，沿用相同的 [SDC](../src/v4839/rtl/murax_tangnano4k_jtag.sdc)。两版都用布线 1 时全局 Fmax 从 24.925 降至 24.293 MHz。两版都用布线 2 时从 24.524 升至 25.088 MHz。不能将正式版的频率变化全部归于 RTL。新版本 Setup TNS 为 −186.610 ns，Hold TNS 为 0。最差定向路径从数据 RAM DO[15] 到指令 RAM AD[11]，延迟 39.816 ns，余量 −5.359 ns。JTAG 保留单级采样，板上裕量尚未验证。

## 取指逻辑

改动在 [AreaFetch.scala](../src/area/scala/AreaFetch.scala) 和 [AreaDatapath.scala](../src/area/scala/AreaDatapath.scala)。SpinalHDL 直接生成最终 RTL，未改写生成文件。

- Decode 先选 J 或 B 偏移，共用预测使能。预测返回时基址取 RAS，增量为零。顺序取指按原使能加 4。
- EX 的 B、J、JALR 共同使用指令位 30 至 25 作为偏移位 10 至 5。J 和 JALR 的位 4 至 1 相同。静态预测跳转需要纠错时选择 PC+4，RAS 预测错误仍按 JALR 的实际目标纠错。
- 默认 13 位 PC 的低 3 位分别相加，保留 JALR 低两位相加产生的进位，最终地址再做字对齐。高 10 位每位用两个 LUT4 分别选择 Decode PC 或 RAS，以及 EX PC 或 RS1，再用 MUX2_LUT5 随纠错信号选择。偏移和进位跟随同一路选择。PC 位宽仍支持 6 至 32 位。
- 布线网表中整数加减保持 32 个 ALU。原先预测低段、纠错低段、共享高段分别用 4、6、7 个 ALU。现在分别为 0、3、10，预测低段由组合逻辑处理。因此 CPU 的取指 ALU 从 17 降至 13。流水级、RF 下降沿写入、旁路、异常和 RAS 深度均未改变。

## 方案比较

[实验表](experiments_v4842.csv) 含 70 行、65 份不同 RTL，16 行有布线结果，含基线及布局布线对照。空白为未布线。原始数据位于 D:/CodexWork/Vex/experiments/area4842/。仅采用方案完成版本回归。

|方案|CPU LUT / ALU|整机 LUT / ALU|CLS|Fmax MHz|
|---|---:|---:|---:|---:|
|V4.8.41|607 / 49|962 / 56|604|24.925|
|仅专用选择器 wide|589 / 49|952 / 56|608|24.336|
|合并偏移与专用选择器，高 7 位|580 / 49|945 / 56|605|23.643|
|再改 Load 字节选择，高 7 位|585 / 49|957 / 56|599|24.170|
|高 8 位|580 / 48|940 / 55|610|23.357|
|高 8 位与 Load 字节选择|579 / 48|946 / 55|609|23.778|
|高 10 位，布局 0 布线 1|580 / 45|947 / 50|600|23.877|
|高 10 位，布局 2 布线 2，采用|580 / 45|947 / 50|605|25.088|

高 8 位配合 Load 字节选择将 CPU 再省 1 LUT，但多用 3 个 CPU ALU 和 4 个整机 CLS。采用方案兼顾 CPU LUT、ALU 和 25 MHz 全局频率。布局 0 布线 1 可作为同一 RTL 节省 CLS 的备选。

实验名称中 delta、offset 分别为 Decode 和 EX 偏移改写，wide 为高位专用基址选择，h 为共享位数，省略时为 7。k 表示从共享段低端排除的专用选择位数，low+k 改从高端排除。byte 使用专用选择器读取 Load 字节。prefix、row、col 分别调整移位索引的条件取负和行列译码。p、r 表示布局、布线选项，默认 2 和 1。采用 delta+offset+wide+h10+p2r2。

## 性能与验证

|项目|V4.8.41|V4.8.42|
|---|---:|---:|
|CoreMark 周期 / 退休|260113 / 250881|260113 / 250881|
|CoreMark/MHz|3.8445|3.8445|
|CoreMark 总分按 Fmax 折算|95.82|96.45|
|Dhrystone 100 次周期 / 退休|38215 / 36213|38215 / 36213|
|DMIPS/MHz|1.4893|1.4893|

使用相同 LLVM 23 固件，CoreMark 为 2 KiB 单次 RTL 仿真，未达到正式 10 秒计分要求。两版均未达到 27 MHz，不列该频率下的分数。

新增 [取指偏移冒烟测试](../tests/area_fetch/fetch_offset_tb.v)，覆盖全部 B 和 JALR 立即数、4096 个随机 JAL 偏移，每组都检查预测与纠错。6、12、13、14、17、32 位 PC 各通过 24576 项，完整系统回归使用 13 位。另用实验脚本 pcdiff.py 对照两版 CPU，分别注入 Decode 与 EX 指令、PC、RS1、RAS 和流水控制信号，24576 组结果一致。

正式回归 25/25 组通过，含单元 13、集成 10、构建 1、静态检查 1，失败和跳过均为 0。测试脚本用时 180.91 秒，未采集代码覆盖率。原有 PC 进位、RAS、旁路、异常返回、乘移、定时器、APB 和 JTAG 测试均通过。日志及统计在 D:/CodexWork/Vex/experiments/area4842/regression/。已核对交付目录的 25 个文件校验值。

## 复建与交付

~~~powershell
./build.ps1 -V4842
python -B script/release_v4842/test.py
python -B script/record_area.py V4.8.42=build/v4842_soc
python -B script/release_v4842/package.py
~~~

打包目录已存在时另选 --output。[交付件](../dist/V4.8.42/README.md) · [历版对比](area_performance.md)

- 版本标签 V4.8.42
- RTL SHA-256 b3b862e600398b3155525533833b3dff9b85fbd16e516543e2f58bccd30789df
- 位流 SHA-256 ce44d950e344553b0ec5d88f6222cf71c26dac02adbc8267a14e6dcdfefb5dc3
