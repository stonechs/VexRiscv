# 乘法与移位共用实验

基线为 V4.5.3，提交 `a6840132fabe8d1cdacaff335a27eeabdb6fdf86`。实验保留原有 EX/MEM 流水级和写回节拍。启用 `VEX_MUL_SHIFT=1` 后，移位指令将移位量转换成 32 位单热乘数，与乘法共用乘法器。左移取乘积低 32 位，右移非零量取高 32 位，右移零量取低 32 位。算术右移对被移位数做符号扩展。

## 综合资源

使用 Gowin 综合报告 `murax_jtag_syn_rsc.xml` 的层级总计。表中均为综合结果。

| 范围 | 项目 | 基线 | 实验 | 变化 |
|---|---|---:|---:|---:|
| CPU | LUT | 1289 | 1130 | -159 (-12.33%) |
| CPU | FF | 394 | 357 | -37 (-9.39%) |
| CPU | ALU | 176 | 176 | 0 |
| CPU | BSRAM / MULT36X36 | 2 / 1 | 2 / 1 | 0 |
| 整机 | LUT | 1775 | 1631 | -144 (-8.11%) |
| 整机 | FF | 701 | 664 | -37 (-5.28%) |
| 整机 | ALU | 251 | 251 | 0 |
| 整机 | BSRAM / MULT36X36 | 8 / 1 | 8 / 1 | 0 |

## 功能和性能

| RTL 仿真 | 基线周期 | 实验周期 |
|---|---:|---:|
| Dhrystone 100 次 | 40517 | 40517 |
| CoreMark 单次 | 269322 | 269322 |

`test_benchmarks.ps1` 的基准自检通过。`test_mulshift.ps1` 验证 8 种边界和典型数值的两两乘法组合、四种乘法指令，以及移位立即数与寄存器形式。另运行已有移位穷举程序，覆盖各移位量和正负操作数。

## 复现

在 PowerShell 中设置 `$env:VEX_MUL_SHIFT='1'`，运行 `./build.ps1 -V453 -GenerateOnly`。在 `build/v453_soc` 中运行 Gowin `gw_sh`，将 `run.tcl` 的 `run all` 改为 `run syn` 后得到综合报告。运行 `./tools/release_v453/test_benchmarks.ps1` 和 `./tools/release_v453/test_mulshift.ps1`。不设置该变量时仍使用原来的移位实现。

本实验未进行布线时序评估和单板验证。乘法器输入增加了移位因子选择，可能影响时序。CoreMark 和 Dhrystone 的周期数相同，所测性能范围限于这两个用例。
