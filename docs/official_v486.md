# V4.8.6 资源优化

基于 V4.8.5，调整 Load 数据字节选择。地址为 2 时同时选择高半字，其余地址保留原高字节。低字节按地址选择对应的四个字节。符号扩展与写回流程保持原样。

|指标|V4.8.5|V4.8.6|
|---|---:|---:|
|CPU LUT / FF / ALU|823 / 284 / 108|823 / 284 / 108|
|整机 LUT / FF / ALU|1286 / 522 / 162|1286 / 522 / 162|
|CLS|897|887|
|BSRAM / DSP|8 / 2|8 / 2|
|Fmax MHz|23.286|24.621|

以整机 CLS 减少 10 为合入依据。CPU 综合层级资源未下降。全局 Fmax 未满足 27 MHz。未上板。布局结果为单次测量。

CoreMark 269323 拍，3.7130 CoreMark/MHz。Dhrystone 50000 次 19850016 拍，1.4336 DMIPS/MHz。

运行 `./build.ps1` 或 `./build.ps1 -V486` 构建。运行 `python -B script/release_v486/test.py` 回归。Scala 生成器尚未同步。实验见 experiments/v485_area/README.md。
