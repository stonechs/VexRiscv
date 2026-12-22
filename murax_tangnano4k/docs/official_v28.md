# V2.8 配置与验证

V2.8 保留三级流水、独立 I/D RAM、ALU 和写回缓冲旁路、Load 格式化结果末级直连、静态分支预测及 RV32I_Zmmul。移位改为 EX/MEM 两拍连续流水，EX 按移位量高两位移 0/8/16/24 位，MEM 按低三位移 0～7 位。两个阶段独立推断移位，Shift 结果旁路关闭。

## 构建与验证

```powershell
./script/release_v28/build.ps1 -OriginalV28 -OutputName v28_soc
./script/harvard/test_v28.ps1 -Boot
./script/harvard/test_v28_pipeline.ps1
./script/release_v28/build_coremark.ps1
python -B script/harvard/run_coremark_stalls.py --rtl build/v28_soc/generated --image build/v28_coremark/lanes --out build/v28_coremark_trace
./script/release_v28/package_v28.ps1 -SkipBuild
```

GW1NSR-4C，Gowin 1.9.11.03，27 MHz 约束。布线结果为 1989 LUT、1230 FF、339 ALU、8 BSRAM、2 DSP，Fmax 23.308 MHz，未满足 27 MHz。最差路径从数据 RAM 到指令 RAM 地址，数据延迟 42.860 ns。尚未上板。

CoreMark 单次 RTL 校验通过，322140 拍，3.1042 CoreMark/MHz，短测未达到官方 10 秒要求。Dhrystone 100 次为 41122 拍。定向移位、384 组移位、连续独立移位重叠、Zmmul、访存边界、JTAG、启动及主机测试通过。

V2.7 交付件及构建脚本保留。V2.8 的构建目录为 `build/v28_soc`，交付目录为 `dist/V2.8`。

## 主线时序优化

主线构建默认启用 cmd.ready 简化及全部 Load 格式化快速旁路。RS1 地址匹配采用当拍计算。使用 `-LwOnlyFast` 可仅保留 LW 快速旁路，使用 `-EarlyRs1` 可启用提前匹配。

完整构建同时输出明文布局布线后 Verilog 网表，位于构建目录的 `netlist/murax_jtag_post_pnr.v`。原始 Gowin 仿真网表保留在 `impl/pnr/murax_jtag.vo`。Gowin 的 `impl/gwsynthesis/murax_jtag.vg` 仍由工具以加密格式生成。仅生成 RTL 的构建不会产生布局布线网表。

```powershell
./script/release_v28/build.ps1
```

27 MHz 约束下，恢复版布线为 2048 LUT、1230 FF、339 ALU、24.950 MHz，未满足 27 MHz。全量启动、流水、CoreMark CRC 及全 Load 旁路定向 RTL 验证通过。CoreMark 单次 322140 拍，3.1042 CoreMark/MHz。原 V2.8 交付件保持不变。
