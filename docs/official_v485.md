# Murax Tang Nano 4K V4.8.5

基于 V4.8.4，释放 CPU 逻辑分组与区域约束，保留 RAM 硬块位置、引脚和时钟约束。RTL 与 V4.8.4 完全一致。

|指标|V4.8.4|V4.8.5|
|---|---:|---:|
|CPU LUT / FF / ALU|823 / 284 / 108|823 / 284 / 108|
|整机 LUT / FF / ALU|1286 / 522 / 162|1286 / 522 / 162|
|CLS|920|897|
|BSRAM / DSP|8 / 2|8 / 2|
|Fmax MHz|21.943|23.286|
|Setup ns|−9.571|−6.944|

Fmax 增加 1.343 MHz。全局仍未满足 27 MHz。最差路径从数据 RAM DO[15] 经 RS1、RHS、ALU 和取指控制到指令 RAM AD[9]。路径延迟 43.144 ns。布局结果为单次布线测量，尚未上板。

CoreMark 269323 拍，3.7130 CoreMark/MHz。Dhrystone 50000 次 19850016 拍，1.4336 DMIPS/MHz。标准仿真和 JTAG 测试通过。

运行 `./build.ps1` 或 `./build.ps1 -V485` 构建，运行 `python -B script/release_v485/test.py` 回归。实验记录见 experiments/v484_timing/README.md。
