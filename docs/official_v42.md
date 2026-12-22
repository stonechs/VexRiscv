# V4.2

V4.2 在 V4 基线上启用 PC 加法复用与加减比较共享进位。保留三级流水、完整 Load 旁路和两拍移位。独热旁路、分支条件合并、Loader 局部化实验均关闭。基线同时采用独立指令 RAM 写口、扁平 PC 选择及串行总线命中判断。

## 构建

`./build.ps1` 或 `./build.ps1 -V42` 构建 V4.2，输出位于 `build/v42_soc`。仅生成 RTL 使用 `-GenerateOnly`。V3.1 可用 `./build.ps1 -V31` 构建。

`./script/release_v42/test_coremark.ps1` 运行 CoreMark CRC 回归。

## 实验对比

| 配置 | LUT | FF | ALU | Fmax MHz | CoreMark/MHz |
|---|---:|---:|---:|---:|---:|
| V4 同树基线 | 2046 | 1211 | 370 | 23.334 | 3.7129 |
| V4.2 两项组合 | 1971 | 1181 | 341 | 23.670 | 3.7129 |

使用 Gowin 1.9.11.03，GW1NSR-4C，27 MHz 约束。Fmax 按布线 Setup WNS 换算。两项组合尚未满足 27 MHz 约束，未进行单板验证。
