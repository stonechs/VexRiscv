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
