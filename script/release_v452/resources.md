# V4.5.2 资源与时序

Gowin 1.9.11.03，布局 2、布线 1，27 MHz 约束，使用相同 CST 和 SDC。

| 指标 | V4.5.1 | V4.5.2 | 变化 |
|---|---:|---:|---:|
| 整机 LUT | 1796 | 1775 | −21 |
| 整机 FF | 705 | 705 | 0 |
| 整机 ALU | 272 | 272 | 0 |
| CPU LUT | 1285 | 1289 | +4 |
| CPU FF | 394 | 394 | 0 |
| CPU ALU | 176 | 176 | 0 |
| CPU BSRAM / DSP | 2 / 1 | 2 / 1 | 0 |
| 整机 BSRAM / DSP | 8 / 1 | 8 / 1 | 0 |
| Fmax | 26.152 MHz | 27.064 MHz | +0.912 MHz |
| Setup WNS | −1.201 ns | +0.088 ns | +1.289 ns |

CPU 来自综合层级中 system_cpu 和其指令响应 FIFO 的合计。整机来自布线报告。指令 RAM 周边 LUT 映射由 34 变为 13，其他模块也有映射变化。单次布局的资源和频率变化不保证在其他布局复现。

CoreMark CRC 通过，269333 周期。APB 定向和 RV32M 四种乘法指令及依赖仿真通过。日志见 `build/v452_coremark_test.log`、`build/v452_apb_test.log` 和 `build/v452_directed_mul/simulation.log`。
