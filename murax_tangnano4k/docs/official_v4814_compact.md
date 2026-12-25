# V4.8.14 Compact

V4.8.13 基线上实现 EX 控制重译码、CSR 地址公共位共享、取指偏移中段共享和低两位进位分离。与 [V4.8.14 默认版](official_v4814.md) 同属一个版本。

|指标|V4.8.13|V4.8.14 Compact|
|---|---:|---:|
|CPU LUT / FF / ALU|726 / 203 / 45|703 / 181 / 43|
|整机 LUT / FF / ALU|1186 / 441 / 89|1172 / 419 / 87|
|CLS|790|782|
|BSRAM / DSP|8 / 2|8 / 2|
|Fmax MHz|24.431|24.454|

|基准|周期|分数|
|---|---:|---:|
|CoreMark 单次|269323|3.7130 CoreMark/MHz|
|Dhrystone 50000 次|19850016|1.4336 DMIPS/MHz|
|Dhrystone 100 次|39616|短回归|

全量综合、布线、随机逐周期对照、分支跳转、IRQ/MRET、定时器、JTAG 和基准回归通过。27 MHz 约束未满足，未上板。

运行 `./build.ps1 -V4814Compact` 构建。实验记录见 [实验目录](../../experiments/v4813_redecode/README.md)。
