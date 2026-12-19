# 指令 RAM 读写地址拆分实验

## 基线与目标

基线 `8e484b2`，无取指范围检查且使用串行总线命中。尝试将 CPU 取指地址和 Loader 地址分离。

## 实现与限制

完全独立的 CPU 读口和 Loader 读写口推断为 DPB，GW1NSR-4C 布线报 PA2085，器件无 DPB 资源。改为 SDPB 推断，Loader 写地址独立，CPU 取指与 Loader 读回仍共享读地址选择。保留原有字节写使能和 Loader 保护。

## 验证

| 命令 | 结果 |
|---|---|
| `./tools/experiment_separate_iram/build.ps1` | 综合布线通过，指令 RAM 使用 4 块 SDPB，27 MHz 时序未满足 |
| `./tools/experiment_separate_iram/test_ports.ps1` | Loader 写入、字节掩码、读回与 CPU 取指通过 |
| `./tools/release_v31/test_coremark.ps1` | CRC 通过，269334 拍 |
| `./tools/test_bus_loader_guard.ps1` | Loader 和 JTAG 回归通过 |

## 结果

| 指标 | 基线 | 拆分读写地址 |
|---|---:|---:|
| Fmax | 24.247 MHz | 23.397 MHz |
| 27 MHz WNS | -4.205 ns | -5.703 ns |
| LUT / FF / ALU | 2052 / 1211 / 339 | 2018 / 1211 / 338 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |

Fmax 按 Setup 裕量换算。最差路径变为 Loader hold 经 CPU 和总线相关逻辑到指令 RAM 读地址。单次布线无法分离布局贡献。

## 结论

节省 34 LUT，频率下降 0.850 MHz。完整独立读口需要当前器件不支持的 DPB，或额外存储资源。建议保留基线。未上板。

## 归档

分支 `exp/v31-separate-iram-ports-20261219`，输出保留在本工作树 `build/`。
