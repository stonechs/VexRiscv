# V4.8.18 资源优化

基于 V4.8.16，采用 `fwd+lane+mode+pred+bank+flat+pc3` 组合。相比 V4.8.16，CPU LUT 减少 17、整机 LUT 减少 16、CLS 减少 3；FF 不变，ALU 增加 2。Fmax 为 22.474 MHz，低于 27 MHz 全局约束。本轮以面积为优先。

|指标|V4.8.16|V4.8.18|变化|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|732 / 172 / 38|715 / 172 / 40|−17 / 0 / +2|
|整机 LUT / FF / ALU|1189 / 410 / 82|1173 / 410 / 84|−16 / 0 / +2|
|整机 CLS|778|775|−3|
|BSRAM / DSP|8 / 2|8 / 2|不变|
|Fmax MHz|19.885|22.474|+2.589|

相对 V4.8.17，减少 21 CPU LUT、23 整机 LUT、19 CLS 和 3 ALU，FF 不变；Fmax 下降 0.227 MHz。

## RTL 实现

保留 MEM 类别打包、旁路与预测重建。取指 PC 加法器低 3 位采用 LUT 实现。移除 `simple` 前递条件化简，回到已验证的通用前递条件。综合布局对整体实现有影响：与 V4.8.16 相比，此组合以 2 个 ALU 换取更少 LUT 和 CLS。

本轮还测了两种执行级位运算改写：共享 A&B 中间项的版本为 CPU 749 LUT、整机 799 CLS；最终输出改成 case 选择器为 CPU 741 LUT、整机 782 CLS。二者均劣于 V4.8.16，未合入。

## 回归

|项目|周期数|结果|
|---|---:|---|
|CoreMark 单次|269323|通过，3.7130 CoreMark/MHz|
|Dhrystone 2.1，100 次|39616|通过|
|Dhrystone 2.1，50000 次|19850016|通过，1.4336 DMIPS/MHz|
|旁路流水冒烟|932|通过，退休 664 条|
|存储与比较、乘移、穷举移位、JTAG|—|全部通过|

旁路冒烟与 V4.8.16 逐拍对照，包括加载后立即使用、分支跳转、等待和旁路冲突。另有四组随机等待/跳转逐拍对照、定时器 IRQ/MRET 和局部 SAT 结果沿用候选验证。全核形式证明未做，未上板。CoreMark 为仿真分数，未满足官方 10 秒运行要求。

Gowin Education 1.9.11.03，GW1NSR-LV4CQN48PC6/I5，布局布线选项 2/2。CPU 资源取综合层级 `system_cpu`，整机资源与 Fmax 取布线报告。27 MHz setup 仍有违规，Hold 违规为 0。

从 area 工程根目录构建和回归：

~~~powershell
./build.ps1 -V4818
python -B script/release_v4818/test.py
python -B script/record_area.py V4.8.18=build/v4818_soc
python -B script/release_v4818/package.py
~~~
