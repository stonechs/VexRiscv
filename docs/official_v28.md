# V2.8 配置与验证

V2.8 保留三级流水、独立 I/D RAM、ALU 和写回缓冲旁路、Load 格式化结果末级直连、静态分支预测及 RV32I_Zmmul。移位改为 EX/MEM 两拍连续流水，EX 按移位量高两位移 0/8/16/24 位，MEM 按低三位移 0～7 位。两个阶段独立推断移位，Shift 结果旁路关闭。

## 构建与验证

```powershell
./tools/release_v28/build.ps1 -OriginalV28 -OutputName v28_soc
./tools/harvard/test_v28.ps1 -Boot
./tools/harvard/test_v28_pipeline.ps1
./tools/release_v28/build_coremark.ps1
python -B tools/harvard/run_coremark_stalls.py --rtl build/v28_soc/generated --image build/v28_coremark/lanes --out build/v28_coremark_trace
./tools/release_v28/package_v28.ps1 -SkipBuild
```

GW1NSR-4C，Gowin 1.9.11.03，27 MHz 约束。布线结果为 1989 LUT、1230 FF、339 ALU、8 BSRAM、2 DSP，Fmax 23.308 MHz，未满足 27 MHz。最差路径从数据 RAM 到指令 RAM 地址，数据延迟 42.860 ns。尚未上板。

CoreMark 单次 RTL 校验通过，322140 拍，3.1042 CoreMark/MHz，短测未达到官方 10 秒要求。Dhrystone 100 次为 41122 拍。定向移位、384 组移位、连续独立移位重叠、Zmmul、访存边界、JTAG、启动及主机测试通过。

V2.7 交付件及构建脚本保留。V2.8 的构建目录为 `build/v28_soc`，交付目录为 `dist/V2.8`。

## 主线时序优化

主线构建默认启用 cmd.ready 简化和 RS1 提前匹配。匹配在 EX 停顿时继续更新，覆盖写回缓冲变化。独热数据选择实验未启用。

```powershell
./tools/release_v28/build.ps1 -OutputName v28_integrated_soc
```

27 MHz 约束下，主线集成布线为 2053 LUT、1232 FF、346 ALU、23.901 MHz。原 V2.8 交付件保持不变。
