# V2.9.2 配置与验证

基于 V2.9.1 关闭 Load 的 MEM→EX 快速旁路，覆盖 LB、LBU、LH、LHU、LW。Load 依赖由现有冒险控制停顿并通过正常写回路径和写回缓冲获取。保留 ALU、写回缓冲旁路、`cmd.ready` 简化及 EX/MEM 两拍移位。静态预测和 RAS 继续关闭。

## 布线对比

| 指标 | V2.9.1 | V2.9.2 |
|---|---:|---:|
| LUT | 1936 | 1876 |
| FF | 1199 | 1199 |
| ALU | 309 | 309 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |
| Fmax | 25.190 MHz | 26.596 MHz |
| 27 MHz Setup 裕量 | -2.661 ns | -0.562 ns |

GW1NSR-4C，Gowin 1.9.11.03，27 MHz 约束。LUT 减少 60 个，Fmax 增加 1.406 MHz。每版布线一次，仍未满足 27 MHz。尚未上板。

全量 Boot 和流水测试通过。定向监视的 9 次 Load 依赖均停顿，预测请求为 0。生成 RTL 中 Load 快速直通选择不可达。

Dhrystone 100 次为 44020 拍。CoreMark 单次 CRC 通过，369106 拍，2.7092 CoreMark/MHz。使用 RV32I_Zmmul、`-O2 -flto`、链接松弛和 2 KiB 数据集，短测未达到官方 10 秒要求。

## 复现

```powershell
./build.ps1
./script/release_v292/test.ps1 -Boot
./script/harvard/test_v28_pipeline.ps1 -Generated build/v292_soc/generated
./script/release_v292/test_coremark.ps1
./script/release_v292/package_v292.ps1 -SkipBuild
```

V2.9.1 可用 `./build.ps1 -V291` 重建。明文布线网表位于 `build/v292_soc/netlist`，交付件见 [dist/V2.9.2](../dist/V2.9.2/README.md)。
