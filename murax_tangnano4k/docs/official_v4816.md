# V4.8.16 流水寄存器和取指加法器优化

基于 area V4.8.15（b2957b55）。CPU 减少 7 FF、5 ALU，整机减少 20 CLS。选用 26 组布线结果中 CPU 为 172 FF 且 ALU 不超过 38 的组合里 CLS 最少的一组。代价是 CPU 增加 18 LUT，全局 Fmax 下降 4.106 MHz。

|指标|V4.8.15|V4.8.16|变化|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|714 / 179 / 43|732 / 172 / 38|+18 / −7 / −5|
|整机 LUT / FF / ALU|1174 / 417 / 87|1189 / 410 / 82|+15 / −7 / −5|
|整机 CLS|798|778|−20|
|BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax MHz|23.991|19.885|−4.106|

Gowin Education 1.9.11.03，GW1NSR-LV4CQN48PC6/I5，布局与布线 2/2。CPU 取综合报告 system_cpu，整机取布线报告。27 MHz 全局约束未满足，最差 setup 裕量 -14.289 ns，路径从 murax/system_spRam/gowinSp16/DO[7] 到 murax/system_instructionRam/ram_ram_0_0_s/AD[13]。Hold 违规 0。单次固定选项布线，未上板。

## RTL 改动

|措施|FF 变化|实现|
|---|---:|---|
|MEM 类别及子类型|−3|访存、DSP 和异常返回互斥。原 6 位改为 2 位类别、1 位子类型，分别表示读写方向、乘积高低半部或机器模式返回。|
|MEM 字节位置|−2|访存时将地址低两位存入 EX→MEM 的普通运算结果低两位。Load 写回从总线取得，Store 不写通用寄存器。停顿时保存原值。|
|Load 旁路|−1|普通旁路与精确 Load 命中合用一个标志。Load 仍需 MEM 实际完成才能前递。|
|分支预测|−1|由 EX 已锁存指令重建静态预测，保留 JAL、负偏移分支及目标对齐条件。|

13 位取指 PC 仍保留 JALR 最低两位进位。位 2 至 6 由 LUT 计算，位 7 至 12 用 6 个 ALU。整数加减链保持 32 个 ALU。EX 指令仍只锁存 30 位，低两位补 11，WB 数据缓冲和 2 位命中标志保留。

## RTL 回归

|项目|周期数|分数或结果|
|---|---:|---|
|CoreMark 单次|269323|3.7130 CoreMark/MHz|
|Dhrystone 2.1，50000 次|19850016|1.4336 DMIPS/MHz|
|Dhrystone 100 次|39616|通过|
|旁路流水冒烟|932|通过，退休 664 条|
|存储与比较、乘移、穷举移位、JTAG|—|全部通过|

周期与 V4.8.15 相同。CoreMark 为单次仿真换算，供版本比较，未满足官方 10 秒要求。旁路冒烟用 V4.8.15 逐拍对照，新增 12 个有符号和无符号字节、半字加载后立即使用的用例。另通过四组随机总线等待、分支、JAL/JALR 逐拍对照，Timer、IRQ/MRET 仿真和局部组合逻辑 SAT 检查。未做全核形式证明或门级时序仿真。

本轮实验位于 D:/CodexWork/Vex/experiments/v4815_pack/，选用 fwd+lane+mode+pred+bank+flat+simple+pc5。同轮另有 174 FF、38 ALU、774 CLS 的组合，少占 4 CLS，多用 2 FF。另一个折中方案为 715 LUT、172 FF、40 ALU，整机 775 CLS、22.474 MHz。该方案通过逐拍和中断对照，未做完整版本回归。本轮优先压低 CPU FF 和 ALU。详见[历版对比](area_performance.md)。

~~~powershell
./build.ps1 -V4816
python -B script/release_v4816/test.py
python -B script/record_area.py V4.8.16=build/v4816_soc
python -B script/release_v4816/package.py
~~~
