# V4.8.40 Murax 顶层互连优化

从 [V4.8.39](official_v4839.md) 升级。顶层自身减少 12 LUT（9.30%），含子模块的 Murax 减少 4 LUT，整机布线后减少 5 LUT（0.51%）、1 FF 和 10 CLS。没有独立功能修复。时钟仍为 27 MHz，静态时序未通过，未上板。

## 设计

[AreaSoC.scala](../src/area/scala/AreaSoC.scala) 用单个 readPending 标记跟踪 CPU 已接受的读命令。RAM 和未映射读在接受后下一拍响应。APB 在 setup 阶段等待，到 access 阶段握手后才开始计算这一拍。只要外设的响应延迟可变，或允许乱序返回，就需要重新设计这个标记。

定时器读标签仅比较设备号 6 和寄存器号 6，由已寄存的 APB 响应有效信号限定。读回位 31 至 1 使用 31 个 0xf444 LUT4，在查找表内部对 APB 有效信号取反。位 0 保留 GPIO 读回逻辑。JTAG HOLD 期间禁止 CPU 新命令握手。HOLD 与一笔刚接受的 RAM 读相邻时，新实现允许该读完成，旧实现曾用当前 HOLD 屏蔽 RAM 响应。加载器仍由板级逻辑持有 CPU 复位，RAM 写权限和地址范围不变。

## 资源核对

|指标|V4.8.39|V4.8.40|
|---|---:|---:|
|Murax 自身 LUT|129|117|
|CPU 含乘移单元 LUT / FF / ALU|610 / 137 / 49|616 / 137 / 49|
|数据 RAM / 指令 RAM 接口 LUT|1 / 14|0 / 14|
|APB 桥 / GPIO / 定时器 LUT|3 / 5 / 55|3 / 6 / 57|
|Murax 含子模块 LUT|817|813|
|加载器含 RAM 控制器 LUT|150|150|
|板级顶层自身 LUT|7|6|
|整机综合 LUT|974|969|
|整机布线 LUT / FF / ALU|975 / 268 / 56|970 / 267 / 56|
|CLS / BSRAM / DSP|615 / 8 / 2|605 / 8 / 2|
|全局 Fmax MHz|23.717|24.093|
|Setup / Hold 违规端点|99 / 0|127 / 0|

层级数取自 Gowin 的 impl/gwsynthesis/MuraxV4_syn_rsc.xml，Lut 为自身，T_Lut 含子模块。顶层减少的 12 LUT 中有一部分体现为其他层级映射变化。逐模块对比生成的 Verilog，VexRiscv、ExMulShift、两类 RAM 和定时器模块文本均相同。整机按 impl/pnr/MuraxV4.rpt.txt 统计。

下表按两版 impl/pnr/MuraxV4.vo 中 murax 直属 LUT 实例名分组。综合会跨层级合并逻辑，名称仅用于核对网表，不能把每个单元都归因于同名 RTL 语句。

|实例名或用途|V4.8.39|V4.8.40|
|---|---:|---:|
|RAM 写数据，含字节复制和加载器选择|56|56|
|CPU 读回显式 gowinLut|31|31|
|RAM 地址选择|10|10|
|RAM 字节掩码|6|6|
|system_ramBus_cmd_valid|10|2|
|system_ramBus_cmd_payload_write|2|1|
|复位控制|3|3|
|cycles、gpio、tickRead、ramRead|5|3|
|自动命名的其他 LUT|6|5|
|合计|129|117|

两版网表中同时连接指令 RAM 和数据 RAM 读出位的 32 个选择 LUT 均归在 loader。它们已计入上表外的加载器 150 LUT。

## 实验与时序

[实验表](experiments_v4840.csv) 包含基线和 27 个组合，共 28 次综合，16 组有布线数据。空白表示只做综合。原始工作区为 D:/CodexWork/Vex/experiments/area4840/。选用 fire+inv+tick，正式生成时将标记命名为 readPending。两版均使用 Gowin Education 1.9.11.03、GW1NSR-LV4CQN48PC6/I5，布局 2、布线 1，使用相同 [SDC](../src/v4839/rtl/murax_tangnano4k_jtag.sdc)。

- fire 合并全部读响应，rsp 仅合并 RAM 与未映射读。
- inv 将选择信号取反并入 LUT4。tick 独立译码计时寄存器，reg 和 hit 分别从 APB 访问阶段和命令握手生成计数器读使能。
- ce 改写 RAM 使能，mask 单独生成四路字节掩码，dec 显式映射 APB 地址判断，gpio 精简 GPIO 采样条件，bit 单独映射读回最低位。
- rsp+tick 为频率备选，顶层 119 LUT，整机 973 LUT、267 FF、612 CLS，26.219 MHz。相比采用方案多 3 个整机 LUT、7 个 CLS，未做版本回归。

最差定向路径从数据 RAM DO[7] 到指令 RAM AD[13]，延迟 41.462 ns，余量 −7.005 ns。全局 Fmax 提升 0.376 MHz，仍未达到板级时钟。JTAG 维持单级采样，亚稳态裕量需上板确认。

## 性能与验证

|项目|V4.8.39|V4.8.40|
|---|---:|---:|
|CoreMark 周期 / 退休|260113 / 250881|260113 / 250881|
|CoreMark/MHz|3.8445|3.8445|
|CoreMark 总分按 Fmax 折算|91.18|92.63|
|Dhrystone 100 次周期 / 退休|38215 / 36213|38215 / 36213|
|DMIPS/MHz|1.4893|1.4893|

CoreMark 使用相同的 LLVM 23 固件，2 KiB 单次 RTL 仿真，未满足正式 10 秒计分要求。两版均不报告 27 MHz 实测分数。Dhrystone 仅跑 100 次。

回归用时约 114 秒。单元 11/11、集成 11/11、构建 1/1、静态检查 1/1，共 24/24 组通过，失败 0、跳过 0。未采集代码覆盖率。时序结果单列。原始报告位于 D:/CodexWork/Vex/experiments/area4840/regression/report.md。

新增[互连冒烟测试](../tests/interconnect/read_response_tb.v)，332 拍检查连续读写、未映射读、GPIO、Timer、APB 等待和 JTAG 接管。另用相同的 8192 次随机请求及空闲组合分别仿真两版，比较有效响应数据，逐项一致。随机检查在实验目录 diff.py 中执行，未包含运行中复位。完整回归还包含旁路、异常返回、乘移、分支、RAS、JTAG 和两项基准。

## 复建

~~~powershell
./build.ps1 -V4840
python -B script/release_v4840/test.py
python -B script/record_area.py V4.8.40=build/v4840_soc
python -B script/release_v4840/package.py
~~~

打包目录存在时另选 --output。[交付件](../dist/V4.8.40/README.md) · [历版对比](area_performance.md)

- 标签 V4.8.40
- RTL SHA-256 b5f0c4c8ffe4ce08f8e358a690f3e82a9db6fcbf32772b52c0dab0712e5adca1
- 位流 SHA-256 32bfac435c273fa579bd642cf202e0dbb64162176acc16d5fb58a29ca9b19c06
