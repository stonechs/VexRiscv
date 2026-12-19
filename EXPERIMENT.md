# V3.1 取指范围检查移除实验

## 目标与基线

基线为 V3.1，提交 `b9dfdfa`。测试去掉 CPU 取指地址高位范围检查能否改善时序与资源。

## 修改

实验构建仅保留取指字对齐判断。越界且对齐的 PC 按指令 RAM 低地址位映射，可能执行镜像指令。JTAG Loader 的范围和对齐保护保持不变。默认源码行为保持 V3.1，实验脚本启用修改。

## 构建与验证

| 命令 | 结果 |
|---|---|
| `./tools/experiment_no_fetch_bounds/build.ps1` | RTL 生成、综合、布线通过，27 MHz 约束未满足 |
| `./tools/experiment_no_fetch_bounds/test_fetch.ps1` | Verilator 10004 组别名及对齐测试通过 |
| `./tools/release_v31/test_coremark.ps1` | Verilator CRC 通过，269334 拍 |

## 测量

| 指标 | V3.1 | 实验 | 变化 |
|---|---:|---:|---:|
| 布线 Fmax | 27.262 MHz | 24.840 MHz | -8.88% |
| 27 MHz Setup WNS | +0.356 ns | -3.221 ns | -3.577 ns |
| LUT | 2033 | 2042 | +9 |
| FF | 1230 | 1211 | -19 |
| ALU | 353 | 353 | 0 |
| BSRAM / DSP | 8 / 2 | 8 / 2 | 0 |
| CoreMark 周期 | 269334 | 269334 | 0 |

Fmax 按单时钟 Setup 最差裕量换算，使用 Gowin 1.9.11.03。实验最差路径由数据 RAM 经 RS1、加法和取指地址选择到指令 RAM AD[9]。完整报告位于 `build/v31_soc/impl/pnr/`。

## 结论

范围检查移除后，最差端点转移至指令 RAM 地址输入。本次布线频率下降，建议保留 V3.1。单次布线不能分离逻辑变化与布局变化的贡献。尚未上板。

## 归档

实验分支 `exp/v31-no-fetch-bounds-20261219`。构建输出保留在本工作树的 `build/`。
