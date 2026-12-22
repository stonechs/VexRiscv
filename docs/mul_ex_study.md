# 乘法与共享移位移至 EX 实验

基于 V4.6.1，在 `area` 分支通过 `VEX_MUL_EX=1` 启用。默认保持 MEM 计算。EX 计算乘积并选择高低 32 位，MEM 接收结果并沿用原写回通路。流水级数、旁路策略和软件保持不变。

## 实测结果

| 指标 | V4.6.1 | EX 计算 | 变化 |
|---|---:|---:|---:|
| 整机 LUT（布线） | 1632 | 1680 | +48 |
| 整机 FF（布线） | 596 | 627 | +31 |
| 整机 ALU（布线） | 232 | 232 | 0 |
| BSRAM / MULT36X36 | 8 / 1 | 8 / 1 | 0 |
| CPU LUT / FF / ALU（综合层级） | 1076 / 357 / 176 | 1129 / 388 / 176 | +53 / +31 / 0 |
| Fmax | 26.272 MHz | 26.080 MHz | −0.192 MHz |
| Dhrystone 100 次 | 39616 拍 | 39616 拍 | 0 |
| CoreMark 1 次 | 269323 拍 | 269323 拍 | 0 |

使用 Gowin 1.9.11.03、原布局布线参数和 27 MHz 时钟约束，保留原 36 ns 定向路径约束。两版均未满足 27 MHz。CPU 层级来自综合 XML，整机数据来自布线报告，统计阶段不同。CoreMark 和 Dhrystone 使用 V4.6.1 的 RAM 结果格式镜像。Verilator 基准、乘移定向及穷举测试通过。尚未上板。

EX 方案最差报告路径仍为数据 RAM → RS1 → 加法 → 取指控制 → 指令 RAM。将结果选择提前到 EX 后，寄存器和综合映射发生变化，整机资源增加，频率略降。建议保留默认 MEM 方案。

## 复现

运行 `script/release_v46/build_mul_ex.ps1`，输出至 `D:/2026work/Vex/experiments/v461-mul-ex/soc`。测试可用 `script/release_v46/test_benchmarks.ps1` 的 `-RtlDirectory`、`-FirmwareDirectory`、`-SimulationDirectory` 指定独立目录，再用 `test_mulshift.ps1` 的 `-RtlDirectory`、`-SimulationDirectory`、`-OutputDirectory` 运行乘移测试。注意使用 V4.6.1 RAM 结果格式的固件。
