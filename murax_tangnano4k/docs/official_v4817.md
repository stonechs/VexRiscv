# V4.8.17 回退取指加法器低位 LUT

基于 V4.8.16，只回退取指加法器低 5 位的 LUT 实现。取指地址计算恢复 Gowin ALU 进位链，其他 V4.8.16 的 MEM、旁路和预测标志优化保留。

|指标|V4.8.16|V4.8.17|变化|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|732 / 172 / 38|733 / 172 / 43|+1 / 0 / +5|
|整机 LUT / FF / ALU|1189 / 410 / 82|1196 / 410 / 87|+7 / 0 / +5|
|整机 CLS|778|794|+16|
|BSRAM / DSP|8 / 2|8 / 2|不变|
|Fmax MHz|19.885|22.701|+2.816|

Gowin Education 1.9.11.03，GW1NSR-LV4CQN48PC6/I5，布局与布线选项 2/2。CPU 取 system_cpu 综合结果，整机取布线报告。27 MHz 约束未满足。未上板。

## 回归

|项目|周期数|结果|
|---|---:|---|
|CoreMark 单次|269323|通过|
|Dhrystone 100 次|39616|通过|
|Dhrystone 50000 次|19850016|通过|
|旁路冒烟|932|664 条退休指令，通过|
|存储比较、乘移、穷举移位、JTAG|—|全部通过|

旁路测试逐拍对照 V4.8.16，含 12 组字节和半字加载后立即使用。局部 SAT、四组随机总线等待、分支跳转和中断对照通过。全局 Fmax 仍低于 27 MHz，CoreMark 为仿真分数。

从 area 工程根目录构建和回归。

~~~powershell
./build.ps1 -V4817
python -B script/release_v4817/test.py
python -B script/record_area.py V4.8.17=build/v4817_soc
python -B script/release_v4817/package.py
~~~
