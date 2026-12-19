# SDPB 指令 RAM 与扁平独热 PC 选择

## 基线与修改

基线 `77e7210`，指令 RAM 使用 SDPB，Loader 写地址独立，读地址仍共享。合入跳转目标与顺序 PC 的扁平优先独热选择。其他配置保持不变。

## 结果

| 指标 | SDPB 基线 | 加扁平 PC |
|---|---:|---:|
| Fmax | 23.397 MHz | 24.155 MHz |
| 27 MHz WNS | -5.703 ns | -4.362 ns |
| LUT / FF / ALU | 2018 / 1211 / 338 | 1989 / 1211 / 339 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |
| CoreMark 周期 | 269334 | 269334 |

Fmax 按 Setup 裕量换算。最差路径为数据 RAM → RS1 → 加法 → PC 选择 → 指令 RAM ADB[6]。

## 验证

`./tools/experiment_flat_iram_pc/build.ps1` 综合布线通过。CoreMark CRC、端口读写与字节掩码、PC 优先级 10000 组、JALR 1000 组、分支比较 40016 组、Loader guard 96 组及 JTAG 回归通过。

## 结论

增加 0.758 MHz，节省 29 LUT。27 MHz 约束仍未满足，低于正式 V3.1 的 27.262 MHz。尚未上板。

## 归档

分支 `exp/v31-separate-iram-flat-pc-20261219`，输出保留在本工作树 `build/`。
