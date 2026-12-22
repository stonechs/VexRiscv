# V2.9 配置与验证

2026-12-18。采用 V2.6 基线的三级流水、独立 8 KiB 指令 RAM 和 4 KiB SP 数据 RAM，保留 V2.8 的 EX/MEM 两拍粗细移位。支持 RV32I_Zmmul，除法使用软件实现。关闭静态分支预测、RAS 和 Shift 结果旁路。

本版保留 ALU、写回缓冲旁路，开启 LB、LBU、LH、LHU、LW 格式化结果的 MEM→EX 旁路。采用原始 RS1 选择结构，未采用显式末级 RS1 MUX 实验。未增加数据通路流水级。

## 构建结果

| 指标 | 两拍移位基线 | V2.9 |
|---|---:|---:|
| LUT | 1810 | 1977 |
| FF | 1199 | 1199 |
| ALU | 309 | 309 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |
| 布线 Fmax | 27.063 MHz | 26.021 MHz |
| CoreMark/MHz | 2.7092 | 2.8686 |
| CoreMark 周期 | 369106 | 348597 |

基线数据来自 [两拍移位版报告](shift_v26.md)。V2.9 使用 Gowin 1.9.11.03、GW1NSR-4C 和 27 MHz 约束，Setup 裕量 -1.393 ns，未满足 27 MHz。以上为一次布线结果，未进行单板验证。

## 验证与复现

```powershell
./build.ps1
./script/release_v29/test.ps1 -Boot
./script/harvard/test_v28_pipeline.ps1 -Generated build/v29_soc/generated
./script/release_v29/test_coremark.ps1
```

RTL 回归通过，Dhrystone 100 次为 42920 拍。访存、Zmmul、加载器、JTAG、启动和移位依赖测试通过。逐拍检查 Load→RS1 704 次、Load→RS2 404 次，数据匹配，预测请求为 0。

CoreMark 使用 RV32I_Zmmul、`-O2 -flto`、链接松弛和 2 KiB 数据集，单次迭代 CRC 通过。此短测用于配置对比，未达到官方 10 秒运行要求。

构建输出位于 `build/v29_soc`，明文网表位于其 `netlist` 子目录。交付件见 [dist/V2.9](../dist/V2.9/README.md)。历史版本和实验工作树保留。
