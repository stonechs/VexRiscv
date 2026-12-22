# V2.7 配置与验证

V2.7 采用三级流水、独立 I/D RAM、ALU 和写回缓冲旁路，增加 Load 格式化结果末级直连。两级桶形移位采用粗四选一和细八选一，Shift 旁路关闭。保留静态分支预测、单条硬件乘法通路和软件除法。

## 构建

```powershell
./script/release_v27/build.ps1
./script/harvard/test_v27.ps1 -Boot
./script/release_v27/build_coremark.ps1
./script/release_v27/package_v27.ps1 -SkipBuild
```

CoreMark 主源码默认位于 `D:/2026work/Vex/coremark-rv32i`。可用 `-CoreMarkRoot` 指定其他路径。Dhrystone 使用 `tests/dhrystone/build.ps1 -V26` 固定编译预设。

## 结果

2026-12-18，GW1NSR-4C，Gowin 1.9.11.03，27 MHz 约束。布线 Fmax 25.055 MHz，未满足 27 MHz。资源为 2164 LUT、1191 FF、339 ALU、8 BSRAM、2 DSP。

CoreMark 单次 Verilator 校验通过，322140 拍，3.1042 CoreMark/MHz。短测未满足官方 10 秒要求。Dhrystone 100 次 RTL 自检通过，41122 拍。Load/Shift 依赖、Zmmul、访存边界、JTAG、短启动 LED 和主机测试通过。尚未进行单板验证。
