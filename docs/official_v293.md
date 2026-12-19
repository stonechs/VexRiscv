# V2.9.3 配置与验证

在 V2.9.2 基础上恢复 `cmd.ready` 原始逻辑。原逻辑在命中设备就绪或地址未命中时置位。Load MEM→EX 快速旁路继续关闭，ALU 和写回缓冲旁路、两拍移位均保留。

## 布线对比

| 指标 | V2.9.2 | V2.9.3 |
|---|---:|---:|
| LUT | 1876 | 1810 |
| FF | 1199 | 1199 |
| ALU | 309 | 309 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |
| Fmax | 26.596 MHz | 27.063 MHz |
| 27 MHz Setup 裕量 | -0.562 ns | +0.087 ns |

GW1NSR-4C，Gowin 1.9.11.03，27 MHz 约束。此次减少 66 LUT，Fmax 增加 0.467 MHz。每版布线一次，余量很小。尚未上板。

全量 Boot 和流水回归通过。生成 RTL 确认 ready 原始逻辑和 Load 快速旁路关闭，9 次定向 Load 依赖均正确停顿。

Dhrystone 100 次为 44020 拍。CoreMark 单次 CRC 通过，369106 拍，2.7092 CoreMark/MHz。使用 RV32I_Zmmul、`-O2 -flto`、链接松弛和 2 KiB 数据集，短测未达到官方 10 秒要求。

## 复现

```powershell
./build.ps1
./tools/release_v293/test.ps1 -Boot
./tools/harvard/test_v28_pipeline.ps1 -Generated build/v293_soc/generated
./tools/release_v293/test_coremark.ps1
./tools/release_v293/package_v293.ps1 -SkipBuild
```

V2.9.2 可用 `./build.ps1 -V292` 重建。明文布线网表位于 `build/v293_soc/netlist`，交付件见 [dist/V2.9.3](../dist/V2.9.3/README.md)。
