# Murax Tang Nano 4K V4.8.3

area 基于 V4.8.2 合入 token+kr。同步指令 RAM 一拍返回且停读保持时，复用取指 PC 有效位，移除重复的指令数据缓冲。RS1、RS2 增加综合保留属性。独立 VexRiscv 默认保留通用 FIFO，MuraxJtag 启用 HELD_IRAM。

## 实验结果

|指标|V4.8.2|V4.8.3|
|---|---:|---:|
|CPU LUT|916|889|
|CPU FF|336|300|
|CPU ALU|108|108|
|整机 LUT|1363|1340|
|整机 FF|575|538|
|整机 ALU|162|162|
|整机 CLS|995|978|
|Fmax MHz|24.732|25.400|

以上为同配置实验布线结果。整机均为 8 BSRAM、2 DSP。全局未满足 27 MHz，尚未上板。独立总线若有可变延迟或停读不保持，须关闭 HELD_IRAM。加载器须在 HOLD 复位期间使用 RAM。

CoreMark 269323 拍，3.7130 CoreMark/MHz。Dhrystone 50000 次 19850016 拍，1.4336 DMIPS/MHz。CoreMark 退休 250881，IPC 0.931525。Dhrystone 50000 次退休 18150013，IPC 0.914358。

运行 ./build.ps1 或 ./build.ps1 -V483。标准回归使用 python -B script/release_v483/test.py。实验和归纳检查见 experiments/v482_ex。Scala 生成器尚未同步。
