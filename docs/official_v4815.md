# V4.8.15 EX 指令寄存器去掉固定低两位

基于 V4.8.14。Decode→EX 指令寄存器仅保存 instruction[31:2]，EX 输出将最低两位固定补为 2'b11。当前配置只支持 32 位指令，测试覆盖旁路、分支、跳转、ALU、Load、乘移及 JTAG。

|指标|V4.8.14|V4.8.15|变化|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|712 / 181 / 43|714 / 179 / 43|+2 / −2 / 0|
|整机 LUT / FF / ALU|1170 / 419 / 87|1174 / 417 / 87|+4 / −2 / 0|
|CLS|780|798|+18|
|BSRAM / DSP|8 / 2|8 / 2|不变|
|Fmax MHz|24.562|23.991|−0.571|

Gowin Education 1.9.11.03、GW1NSR-LV4CQN48PC6/I5，布局与布线选项 2。CPU 取综合报告 system_cpu，整机取布线报告。全局 27 MHz 约束未满足，最差 setup 裕量 −5.682 ns，关键路径从数据 RAM DO[0] 到指令 RAM AD[13]。Hold 无违规。尚未上板。

低两位可补固定值的依据是 RV32I/M 当前仅接受 32 位指令，合法指令的 [1:0] 必为 2'b11。保存位从 32 减到 30，节省 2 个 FF。实验布线整机多 4 LUT、18 CLS，Fmax 低 0.571 MHz。该配置按要求作为默认版本交付，综合占用略有增加。

|RTL 仿真项目|周期 / 结果|
|---|---:|
|CoreMark 单次|269323|
|Dhrystone 50000 次|19850016|
|Dhrystone 100 次|39616|
|存储比较|通过|
|乘移和穷举移位|通过|
|JTAG|通过|
|旁路流水冒烟|通过，609 条退休指令|

基准周期与 V4.8.14 一致。旁路测试覆盖 RS1/RS2/双源 WB、MEM 优先、连续写冲突、Load/MUL/移位/JAL 消费、分支、JALR 和总线等待。详见 [旁路测试源码](../tests/bypass_pipeline.py) 和[用例记录](../tests/bypass_pipeline/README.md)。

使用定版 Verilog 和固件。在 area 仓库根目录运行以下命令。

~~~powershell
./build.ps1 -V4815
python -B script/release_v4815/test.py
python -B script/record_area.py V4.8.15=build/v4815_soc
python -B script/release_v4815/package.py
~~~

实验差异保存在 D:/CodexWork/Vex/experiments/v4814_lowbits/change.diff。
