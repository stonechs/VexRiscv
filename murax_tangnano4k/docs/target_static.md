# 目标地址预计算与静态后向预测

基于 ed19fbd，组合 Decode PC 相对目标和顺序地址预计算、上游 STATIC 预测。JALR 目标在 Execute 计算。其余配置与三级双总线基线一致。

| 方案 | Fmax MHz | DMIPS/MHz | Dhrystone 周期 |
|---|---:|---:|---:|
| 基线 | 27.114 | 0.7784 | 73,116 |
| 目标预计算 | 27.743 | 0.7784 | 73,116 |
| 静态预测 | 25.195 | 0.8331 | 68,318 |
| 组合 | 24.999 | 0.8331 | 68,318 |

组合版 27 MHz setup slack -2.965 ns，LUT 1702、ALU 372、FF 1175、BSRAM 10。Fmax 根据 setup slack 换算。Dhrystone、JTAG、地址向量和主机测试通过。尚未上板。

组合版未改善静态预测的布线频率。构建命令使用 -BranchStudy targetstatic，测试使用 -Variant Both -BranchStudy targetstatic。

## 合入取指 PC 独热选择

2026-12-17，在目标预计算与静态预测组合版中合入顺序 PC 和跳转 PC 的独热选择。仅修改私有 SBT 构建副本，保留原有跳转刷新逻辑。

| 版本 | Fmax MHz | LUT | ALU | FF | BSRAM | Dhrystone 周期 | DMIPS/MHz |
|---|---:|---:|---:|---:|---:|---:|---:|
| 合入前 | 24.999 | 1702 | 372 | 1175 | 10 | 68318 | 0.8331 |
| 合入后 | 27.020 | 1690 | 372 | 1175 | 10 | 68318 | 0.8331 |

27 MHz 约束下合入后 setup slack 为 +0.027 ns，余量很小。Fmax 由布线报告余量换算。Dhrystone 100 次、JTAG RTL、32768 组地址向量和主机测试通过。未上板。

旁路仍采用 `HarvardSelectiveBypass`。MEM 到 EX 的快速旁路仅允许普通 ALU 和 LUI/AUIPC 的已寄存结果，并受运行时结果可用标志控制。Load、移位和跳转链接等不走该快速通路，相关指令等待结果可用，随后可由写回缓冲旁路提供。具体影响取决于依赖距离和访存等待。

```powershell
.\script\jtag_port\build.ps1 -Harvard -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable -FastAddress -FastOperands -BranchStudy targetstatic
.\script\harvard\test_fast_paths.ps1 -Variant Both -BranchStudy targetstatic
```
