# V2.9.1 配置与验证

V2.9 基础上启用 `cmd.ready` 简化。原逻辑为任一命中设备就绪或地址未命中时就绪。新逻辑仅在命中设备未就绪时阻塞。地址映射互不重叠时两者等价。未改变 `pending` 阻塞、响应路由或流水级数。

保留三级流水、两拍移位、全部 Load MEM→EX 旁路、ALU 和写回缓冲旁路。RS1 仍使用当拍匹配，静态预测和 RAS 关闭。

## 布线对比

| 指标 | V2.9 | V2.9.1 |
|---|---:|---:|
| LUT | 1977 | 1936 |
| FF | 1199 | 1199 |
| ALU | 309 | 309 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |
| Fmax | 26.021 MHz | 25.190 MHz |
| 27 MHz Setup 裕量 | -1.393 ns | -2.661 ns |

GW1NSR-4C，Gowin 1.9.11.03，27 MHz 约束。此次 LUT 减少 41 个，Fmax 降低 0.831 MHz。每版布线一次，布局布线变化也会影响结果。两版均未满足 27 MHz。尚未上板验证。

## 仿真结果

全量 Boot、流水依赖及 384 组移位测试通过。Dhrystone 100 次为 42920 拍。CoreMark 单次 CRC 通过，348597 拍，2.8686 CoreMark/MHz，与 V2.9 相同。CoreMark 使用 RV32I_Zmmul、`-O2 -flto`、链接松弛和 2 KiB 数据集，短测未达到官方 10 秒要求。RTL 检查确认简化后的 ready 逻辑已启用，静态预测保持关闭。

## 复现

```powershell
./build.ps1
./script/release_v291/test.ps1 -Boot
./script/harvard/test_v28_pipeline.ps1 -Generated build/v291_soc/generated
./script/release_v291/test_coremark.ps1
./script/release_v291/package_v291.ps1 -SkipBuild
```

V2.9 可用 `./build.ps1 -V29` 重建。V2.9.1 布线明文网表位于 `build/v291_soc/netlist`，交付件位于 [dist/V2.9.1](../dist/V2.9.1/README.md)。
