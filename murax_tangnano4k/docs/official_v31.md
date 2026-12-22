# V3.1 总线地址与加载控制优化

2026-12-19，基于 V3.0.2。保留三级流水、静态分支预测、完整 Load MEM→EX 旁路和两拍移位。总线 RAM 与 APB 命中判断并行计算低位加法进位和高位地址匹配。JTAG 加载保持期间阻止新的从设备命令，并暂停请求推进。CPU 在加载期间保持复位。没有增加流水级或添加时序例外。

| 指标 | V3.0.2 | V3.1 |
|---|---:|---:|
| 布线 Fmax | 25.039 MHz | 27.262 MHz |
| 27 MHz Setup WNS | −2.900 ns | +0.356 ns |
| LUT / FF / ALU | 2028 / 1230 / 339 | 2033 / 1230 / 353 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |
| CoreMark 单轮周期 | 269334 | 269334 |
| CoreMark/MHz | 3.7129 | 3.7129 |

使用 Gowin 1.9.11.03，器件 GW1NSR-4C，约束 27 MHz。时序余量较小。尚未进行 V3.1 单板验证。

## 构建与验证

```powershell
./build.ps1
./script/release_v31/test_coremark.ps1
./script/test_fast_bus_hits.ps1
./script/test_fast_bus_monitor.ps1
./script/test_bus_loader_guard.ps1
```

输出位于 `build/v31_soc`，包含生成 RTL、Gowin 工程、位流和非加密布线网表。使用 `./build.ps1 -V302` 可重建上一版。

CoreMark CRC、总线命中 149152 组、加载保持 96 组及 JTAG、分支比较 40016 组和取指有效性 10007 组 RTL 测试通过。总线监视回归的 CoreMark 周期数与基线一致。V3.0.2 RTL 生成也已通过。
