# V4.8.41 CPU 操作数选择优化

相对 [V4.8.40](official_v4840.md)，CPU 减少 9 LUT（1.46%），整机减少 8 LUT（0.82%）和 1 CLS。FF、ALU、BSRAM 和 DSP 用量不变。无独立功能修复。未达到板级 27 MHz 时序，未上板。

## 资源与时序

|指标|V4.8.40|V4.8.41|
|---|---:|---:|
|CPU 综合 LUT / FF / ALU|616 / 137 / 49|607 / 137 / 49|
|其中 EX 乘移子模块 LUT|71|71|
|Murax 自身 / 含子模块 LUT|117 / 813|120 / 804|
|整机综合 LUT|969|961|
|整机布线 LUT / FF / ALU|970 / 267 / 56|962 / 267 / 56|
|CLS / BSRAM / DSP|605 / 8 / 2|604 / 8 / 2|
|全局 Fmax MHz|24.093|24.925|
|Setup / Hold 违规端点|127 / 0|55 / 0|

CPU 取 Gowin 的 impl/gwsynthesis/MuraxV4_syn_rsc.xml 中 system_cpu 子树，整机取 impl/pnr/MuraxV4.rpt.txt。两版均用 Gowin Education 1.9.11.03、GW1NSR-LV4CQN48PC6/I5、布局 2、布线 1 和相同 [SDC](../src/v4839/rtl/murax_tangnano4k_jtag.sdc)。板级、互连和定时器源码没有修改。综合后 Murax 自身多 3 LUT，指令 RAM 接口少 1，GPIO 少 3，定时器多 1，板级顶层多 1。加载器子树仍为 150 LUT。

最差定向路径从数据 RAM DO[0] 到指令 RAM AD[11]，延迟 40.077 ns，余量 −5.620 ns。全局 Fmax 提高 0.832 MHz。27 MHz 下 Setup TNS 为 −187.184 ns，Hold TNS 为 0。JTAG 维持单级采样，板上采样裕量仍需实测。

## 设计与边界

[AreaDatapath.scala](../src/area/scala/AreaDatapath.scala) 使用 max(12, PC 位宽) 作为分界，默认是第 13 位。

- LUI、AUIPC 的高 19 位立即数改走加法器 B 端原来选择 PC 的位置。A 端的对应位清零。低位仍用原来的顺序，32 位加法进位连续传递。以 PC 为 0x1FFC、U 立即数为 0x1000 为例，AUIPC 得到 0x2FFC。
- RS1 高位旁路 LUT4 的第 4 个输入控制清零。选择寄存器时仍在 RF 和 MEM 之间取完整的 32 位，乘移不丢符号位。JALR 目标和 RAS 比较只消费配置范围内的位，链接值仍按 32 位计算 PC+4。PC 宽度为 32 时不做高位复用。
- B 端第 5 至 10 位先用 LUT4 合并互斥的 PC 和 I/S 立即数，再选入 RS2。位 0 至 4 仍与移位译码共享。
- [AreaPipeline.scala](../src/area/scala/AreaPipeline.scala) 简化 MEM 旁路就绪译码。原 OP 掩码已要求位 25 为零，无需再比较 funct7 是否为 1。乘法和移位仍由 AreaMul 单独给出就绪条件。

两版布线网表中，按名称归到 AreaSrc_a 的 LUT 从 35 个变为 15 个，位 13 至 31 独立选择消失。其他选择、控制和自动映射也有变化，最终以整个 CPU 净减少 9 LUT 为准。未增加流水级或额外停顿。

## 实验筛选

[实验表](experiments_v4841.csv) 含 67 份不同 RTL 的综合记录，其中 7 份有布线数据，含原版。空白表示未布线。全部原始实验在 D:/CodexWork/Vex/experiments/area4841/。仅采用方案执行完整版本回归。

|方案|CPU LUT|整机布线 LUT|CLS|Fmax MHz|
|---|---:|---:|---:|---:|
|V4.8.40|616|970|605|24.093|
|高位复用 upper|610|978|619|23.892|
|upper+gate|603|974|625|23.437|
|upper+inv+col+int|605|970|616|24.176|
|upper+split+ready+mid+named|614|967|622|24.473|
|upper+split+ready+mid+clean，采用|607|962|604|24.925|

CPU 最少的 upper+gate 比采用方案再少 4 LUT，但整机多 12 LUT、21 CLS，Fmax 低 1.488 MHz。named 把两个中间量提升为具名信号，改变了 Gowin 映射。正式源码限制这两个临时量的作用域，生成的 RTL 与 clean 逐字节一致。正式构建在新的输出目录重新综合和布线。

- base 为实验生成器的基线。upper 移动高位立即数，split 分段驱动 A，s14 至 s17 调整分界。one 使用互斥 RF/MEM 使能，gate 和 uop 直接按指令位产生门控或 U 型选择。
- mid 显式选择 B 的中段，src 显式选择 A 的高位。int 和 ready 分别保留或删除冗余 funct7 比较。inv 和 col 分别改写移位索引与列译码。
- pair、low、sign 分别调整 Load 高字节共享、低字节 LUT 和符号来源。clean 恢复原有 Load 信号声明顺序，named 单列正式试构建的映射差异。

## 性能与验证

|项目|V4.8.40|V4.8.41|
|---|---:|---:|
|CoreMark 周期 / 退休|260113 / 250881|260113 / 250881|
|CoreMark/MHz|3.8445|3.8445|
|CoreMark 总分按全局 Fmax 折算|92.63|95.82|
|Dhrystone 100 次周期 / 退休|38215 / 36213|38215 / 36213|
|DMIPS/MHz|1.4893|1.4893|

使用相同 LLVM 23 固件，CoreMark 为 2 KiB 单次 RTL 仿真，未达到正式 10 秒计分要求。总分变化来自全局 Fmax，只作折算。两版均未达到 27 MHz，未提供该频率下的实测成绩。

新增[操作数选择冒烟测试](../tests/area_datapath/upper_src_tb.v)，在旁路选择之前注入 RF 和 MEM 数据，覆盖 U 型进位、JAL/JALR、寄存器与立即数、CSR、乘移和比较。6、12、13、17、32 位 PC 各通过 14336 项检查。完整系统回归使用 13 位。另有 10496 组随机与定向 EX 运算和前版对照一致，旁路就绪译码的 131072 个 opcode、funct7、funct3 组合一致。对应脚本位于实验目录 diff.py 与 regression/ready_equivalence.py。

正式回归约 141 秒，单元 12/12、集成 11/11、构建 1/1、静态检查 1/1，共 25/25 组通过，失败 0、跳过 0。未采集代码覆盖率。时序和上板情况单列。回归报告和日志保存在 D:/CodexWork/Vex/experiments/area4841/regression/。已核对交付目录的 25 个文件校验值。

## 复建与交付

~~~powershell
./build.ps1 -V4841
python -B script/release_v4841/test.py
python -B script/record_area.py V4.8.41=build/v4841_soc
python -B script/release_v4841/package.py
~~~

打包目录已存在时另选 --output。[交付件](../dist/V4.8.41/README.md) · [历版对比](area_performance.md)

- 版本标签 V4.8.41
- RTL SHA-256 8e14b3951eb4cc55031029f8430390085cfef4c509d111dc1f96a8964ef4fcd1
- 位流 SHA-256 0b89d80091cd09515cdbce27a812eed71e1ca6f4ff914b399ea7e5b4d94ddf25
