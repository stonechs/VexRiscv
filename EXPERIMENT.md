# I-Bus / D-Bus 独立 RAM 实验

## 基线与目标

- 基线 V2.1，提交 `7e6ed33328baeb093154921a9197c680e2329e96`。
- 分支 `exp/harvard-split`，2026-12-16 开始。验证消除取指与数据访存对共享 RAM 的争用能提升多少吞吐。

## 实现

- 保留 V2.1 两级流水、数据旁路、同步寄存器堆、无取指注入级、直接 D-Bus、RV32I 和无 UART 配置。
- I-Bus 接独立同步 8 KiB RAM。D-Bus 接另一块 8 KiB RAM 和原 APB 外设。两侧 RAM 均映射到 `0x80000000` 起的相同地址范围。
- JTAG HOLD 期间下载写入两块 RAM，读回来自数据 RAM。CPU 的普通 store 仅修改数据 RAM，运行时修改代码不会同步到指令 RAM。

## 验证与测量

| 项目 | V2.1 共享 RAM | 独立 RAM |
|---|---:|---:|
| Dhrystone 100 次 RTL 自检 | 通过 | 通过 |
| 计时周期 | 87,720 | 82,718 |
| DMIPS/MHz（按 1757 折算） | 0.6488 | 0.6881 |
| 27 MHz 标称折算 DMIPS | 17.52 | 18.58 |
| LUT | 1,531 | 1,528 |
| ALU | 264 | 263 |
| FF | 1,010 | 1,015 |
| BSRAM | 6 | 10 |
| 布线 Fmax | 27.058 MHz | 27.119 MHz |

双 RAM 同周期 I/D RAM 请求 8,858 次。计时周期减少 5.70%，等频吞吐提高 6.05%。JTAG 同步下载与程序执行联合仿真通过。Gowin V1.9.11.03 完成综合、布线及位流生成，BSRAM 已满。未进行单板下载或实测。基线资源取自 [V2.1 报告](docs/v2.1.md)。

## 复现

在实验工作树运行 `./tools/harvard/test.ps1`，生成两种 RTL 并运行相同 RV32I 固件。已有 RTL 可用 `-SkipGenerate`。使用 `./tools/jtag_port/build.ps1 -Harvard` 生成 Gowin 工程与位流，输出在 `build/jtag_harvard_no_uart/`。构建沿用项目的本机工具链路径，SBT 使用工作树同级父目录下的 `upstream` 源码副本。

## 限制

结果为 RTL 仿真和工具布线报告。27 MHz 为标称频率，尚未实测板载时钟。双 RAM 无运行时指令/数据一致性机制。
