# V4.8.14 在 EX 恢复控制信号并拆分取指进位

基于 V4.8.13。按整机 CLS 和逻辑资源选择 full+csr+sys+word。保留旁路、异常与 CSR 行为、可编程定时器、JTAG 和原流水级数。默认取指宽度 13 位，覆盖 8 KiB 指令 RAM。分支对齐检查仍默认关闭，软件跳转目标需要按 4 字节对齐。

|指标|V4.8.13|V4.8.14|变化|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|726 / 203 / 45|712 / 181 / 43|−14 / −22 / −2|
|整机 LUT / FF / ALU|1186 / 441 / 89|1170 / 419 / 87|−16 / −22 / −2|
|整机 CLS|790|780|−10|
|整机 BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax（MHz）|24.431|24.562|+0.131|

使用 Gowin Education 1.9.11.03、GW1NSR-LV4CQN48PC6/I5，布局与布线选项均为 2。CPU 取综合报告 system_cpu 子树，整机取布线报告。sys_clk 低于 27 MHz 目标，最差 setup 裕量 −4.713 ns，路径从数据 RAM DO[1] 到指令 RAM AD[9]。Hold 无违规。Fmax 来自本次布线，未上板。

## 资源变化

- EX 复用随流水停顿保持的指令，按原指令掩码恢复选源、ALU、移位、乘法、分支类型、访存、读写使能、前递类别和 CSR 控制。Decode 继续处理预测和同步寄存器堆读地址。EX 仍保留预测是否发生的标志。
- 布线网表对比显示，原来 29 个控制 FF 被移除。指令寄存器原先只保留 [31:7]，现在也保留 [6:0]，净省 22 FF。WB 的 32 位数据缓冲及两个命中位保留，MEM 前递仍有优先权。
- 13 位共享取指加法器的 [1:0] 先生成进位，再交给 [12:2] 的 11 位加法链。JALR 的未对齐基址和立即数仍参与低位计算。32 个整数加减 ALU 保留，取指 ALU 从 13 个降至 11 个。其他取指位宽沿用旧路径，本轮仅测试 13 位。
- 共比较 26 组布线。另一组合再共享 CSR 地址公共位和 I、B、J 偏移中段，CPU 为 703 LUT、181 FF、43 ALU，整机 1172 LUT、419 FF、87 ALU、782 CLS，24.454 MHz。当前版本整机少 2 LUT、2 CLS。

## RTL 仿真

|基准|周期|每 MHz 分数|按 24.562 MHz 估算|
|---|---:|---:|---:|
|CoreMark 单次|269323|3.7130 CoreMark/MHz|91.20 CoreMark|
|Dhrystone 2.1 50000 次|19850016|1.4336 DMIPS/MHz|35.21 DMIPS|
|Dhrystone 100 次|39616|短回归|—|

周期与 V4.8.13 一致。CoreMark 使用 2 KiB 数据集和一次迭代，仅用于内部对比。最后一列使用未舍入的每 MHz 分数估算，未经板级测量。

正式构建回归包含存储与比较、乘移、移位穷举、JTAG、表中基准和约 3 秒的旁路流水线冒烟测试。用例覆盖 RS1、RS2、双源 WB、MEM 优先、连续写冲突、Load/MUL/移位/JAL 消费、分支及 JALR。测试源码位于 tests/bypass_pipeline.py，每次更新版本后应使用当前 RTL 运行。相同 RTL 的实验构建还与 V4.8.13 做四组随机依赖和总线等待逐周期对照，共 5587 条退休指令，另测分支、JAL、JALR、定时器中断及 MRET。局部 SAT 检查覆盖 25 组控制表达式和取指结果，未做全核形式证明。实验与正式位流仅生成时间注释不同。

## 构建

使用仓库定版 Verilog 和固件，未同步修改 Scala 生成器。在 area 仓库根目录运行以下命令。旧版仍可用 ./build.ps1 -V4813 构建。

~~~powershell
./build.ps1 -V4814
python -B script/release_v4814/test.py
python -B script/record_area.py V4.8.14=build/v4814_soc
python -B script/release_v4814/package.py
~~~

独立交付包包含 MuraxV4.8.14.gprj、MuraxV4.8.14.fs、固件、报告和硬件脚本。历版数据见包内 reports/area_performance.csv。

## 低 CPU LUT 方案

[Compact 独立报告](official_v4814_compact.md)

运行 `./build.ps1 -V4814Compact` 构建备选 RTL，输出到 `build/v4814_compact_soc`。该方案使用 703 CPU LUT、181 FF、43 ALU，整机 1172 LUT、419 FF、87 ALU、782 CLS，Fmax 24.454 MHz。

备选方案共享 CSR 地址公共位，并在取指加法前合并 I、B、J 偏移的 [10:5]。两种配置各自保留定版 RTL，便于比较综合网表。
