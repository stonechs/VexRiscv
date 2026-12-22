# V2.6 基线加两拍移位

2026-12-18，基于 V2.6 最终的 Zmmul 配置。保持三级流水、8 KiB 指令 RAM、4 KiB 数据 RAM、ALU 和写回缓冲旁路。静态分支预测、RAS 和 Load 快速旁路关闭。保留 FPGA 硬件乘法，除法由软件实现。

移植 V2.8 的移位器，EX 完成 0/8/16/24 位粗移，MEM 完成 0～7 位细移。连续独立移位可以重叠，Shift 结果旁路关闭。

## 构建与测试

```powershell
./build.ps1
./script/shift_v26/test.ps1 -Boot
./script/harvard/test_v28_pipeline.ps1 -Generated build/v26_shift2_soc/generated
./script/shift_v26/test_coremark.ps1
```

输出位于 `build/v26_shift2_soc`，明文布线网表位于其 `netlist` 子目录。历史 `dist` 交付件保持原样。`./build.ps1 -LegacyDemo` 保留原始上游点灯构建。

## 验证结果

| 指标 | V2.6 最终版 | 两拍移位版 |
|---|---:|---:|
| LUT | 1703 | 1810 |
| FF | 1166 | 1199 |
| ALU | 309 | 309 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |
| 布线 Fmax | 27.078 MHz | 27.063 MHz |
| CoreMark 周期 | 538032 | 369106 |
| CoreMark/MHz | 1.8586 | 2.7092 |
| Dhrystone 100 次周期 | 46420 | 44020 |

GW1NSR-4C，Gowin 1.9.11.03，27 MHz 约束，单次布线 Setup 裕量 +0.087 ns。余量很小。CoreMark 使用 RV32I_Zmmul、`-O2 -flto`、链接松弛、2K 数据集单次迭代，CRC 通过，未达到官方 10 秒运行要求。

表中 V2.6 的 Dhrystone 46420 拍使用 RV32I 固件，新版使用 RV32I_Zmmul 固件，周期差异包含编译目标变化。

RTL 的 Zmmul、访存、加载器、JTAG、短启动及移位依赖测试通过。384 组移位穷举及连续独立移位重叠测试通过。静态预测关闭已从生成 RTL 核实。未进行单板验证。
