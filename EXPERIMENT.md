# 三级流水组合路径优化

基于 `563f390`，在 `exp/three-stage-fast-address` 分支恢复三级组合优化版。保持同步寄存器堆、双 RAM、选择性 MEM 旁路和快速取指，不增加数据通路拍数。

## 修改

- 地址版将 LOAD/STORE 的地址生成改为 `RS1 + 符号扩展偏移`，绕过通用 ALU 操作数选择和加减控制。
- 操作数版在 Decode 将 SRC1/SRC2 选择译成独热信号，EX 用掩码选择后合并。
- 组合版同时启用两项修改。

## 布线与仿真结果

| 指标 | 基线 | 地址版 | 操作数版 | 组合版 |
|---|---:|---:|---:|---:|
| Fmax MHz | 27.021 | 27.023 | 27.080 | 27.114 |
| 27 MHz setup 余量 ns | +0.030 | +0.031 | +0.109 | +0.156 |
| LUT | 1,679 | 1,600 | 1,660 | 1,639 |
| ALU | 278 | 311 | 278 | 311 |
| FF | 1,110 | 1,110 | 1,113 | 1,113 |
| BSRAM | 10 | 10 | 10 | 10 |
| Dhrystone 100 次周期 | 73,116 | 73,116 | 73,116 | 73,116 |

Fmax 由 Gowin 布线后的 27 MHz 约束和最差 setup 余量折算。组合版频率提升约 0.34%，余量仍很小。总逻辑资源（LUT+ALU）由 1,957 降至 1,950。PR1014 时钟布线警告仍存在，未上板。

组合版最差路径仍经过指令寄存器、ALU 进位链和取指地址相关逻辑，终点为取指 PC 寄存器。下一步应检查 PC 更新和总线控制的组合依赖。

三个版本的 Dhrystone、JTAG RTL 和主机测试均通过。地址版和组合版另通过 32,768 组 I/S 型偏移与基址组合测试。

## 复现

```powershell
.\tools\jtag_port\build.ps1 -Harvard -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable -FastAddress -FastOperands
.\tools\harvard\test_fast_paths.ps1 -Variant Both
```

仅地址或操作数版分别使用 `-FastAddress` 或 `-FastOperands`。仿真脚本的 `-Variant` 可选 `Address`、`Operands`、`Both`，加 `-Generate` 可先生成 RTL。报告和日志在 `build/` 下。
