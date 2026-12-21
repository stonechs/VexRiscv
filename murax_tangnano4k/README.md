# Murax Tang Nano 4K

基于 [VexRiscv 上游 baf7dc82](https://github.com/SpinalHDL/VexRiscv/commit/baf7dc82f855eddaf5b0a20a6802c526f127e38a) 的板级优化项目。当前交付版本为 V4.5.2。运行 `./build.ps1 -V452` 构建。

## V4.5.2 性能与资源

| 指标 | 结果 |
|---|---:|
| CoreMark/MHz | 3.7129 |
| Dhrystone DMIPS/MHz | 1.3848 |
| 布线 Fmax | 27.064 MHz |
| CPU LUT / FF / ALU | 1289 / 394 / 176 |
| CPU BSRAM / DSP | 2 / 1 |
| 整机 LUT / FF / ALU | 1775 / 705 / 272 |
| 整机 BSRAM / DSP | 8 / 1 |

资源来自 Gowin 综合层级和布线报告，CPU 包含指令响应 FIFO。采用 27 MHz 约束、布局 2、布线 1。板测使用标称 27 MHz PLL，实际引脚频率未独立测量。CoreMark 为单轮 CRC 短测，269333 周期，未达到官方 10 秒测试时长。Dhrystone 为 50000 次自检。

[资源与时序报告](tools/release_v452/resources.md) · [板测记录](docs/board_v452.md) · [V4.5.2 下载](https://github.com/stonechs/VexRiscv/releases/tag/V4.5.2)

## 相对上游的主要修改

- **CPU**：面向板卡采用三级流水配置、同步寄存器堆、选择性数据旁路和静态分支预测；优化操作数选择、加减与比较、两拍移位及乘法写回。V4.5.2 将乘法高低位选择合并到写回掩码 OR 网络，使用 FPGA 乘法资源。
- **存储与总线**：指令和数据 RAM 分离，配置 8 KiB 指令 RAM 和 4 KiB 数据 RAM。优化地址掩码、取指响应和总线选择，APB 使用直接访问与外设读数据掩码 OR。
- **板级系统**：面向 GW1NSR-4C 增加时钟、引脚和布局约束，裁剪 GPIO、定时器及 JTAG 调试逻辑。USER1 用于固件加载，USER2 用于调试状态读取。
- **验证与交付**：加入 CoreMark、Dhrystone 构建及回归脚本、定向仿真、Gowin 工程、位流和下载脚本。V4.5.2 已通过 SRAM 校验及板上基准测试。

[版本交付](https://github.com/stonechs/VexRiscv/releases)


## 历史版本

CoreMark 和 Dhrystone 源码及编译预设已纳入仓库。运行 `./tools/build_benchmarks.ps1` 构建，详见 [基准测试构建说明](docs/benchmarks.md)。

V2.9.3 使用 EX/MEM 两拍移位和原始 `cmd.ready` 逻辑，关闭 Load 快速旁路。运行 `./build.ps1 -V293` 构建。历史交付件保持不变。配置见 [V2.9.3 报告](docs/official_v293.md)。

## V2.5

V2.5 在 V2.4 三级流水基础上关闭静态分支预测和单项 RAS，保留目标预计算与数据旁路。运行 `./tools/release_v25/build.ps1` 构建，运行 `./tools/harvard/test_v25.ps1` 回归。交付件见 [dist/V2.5](dist/V2.5/README.md)，详情见 [V2.5 配置](docs/official_v25.md)。

## V2.3

V2.3 使用简单 ALU 和写回缓冲旁路，8 KiB 指令 RAM 与 4 KiB 单端口数据 RAM。运行 `./tools/jtag_port/build.ps1 -V23` 构建。交付件见 [dist/V2.3](dist/V2.3/README.md)，详情见 [V2.3 配置](docs/official_v23.md)。

V2.2 JTAG 构建采用[正式三级流水配置](docs/official_harvard.md)，包含独立 I/D RAM、完整数据旁路和单项 RAS。运行 `./tools/jtag_port/build.ps1 -V22` 构建。历史 V2.1 交付件保持原样。

V2.2 交付件见 [dist/V2.2](dist/V2.2/README.md)。使用 `./tools/release_v22/package_v22.ps1` 可重新构建和打包到不存在的输出目录。

## V2.1

V2.1 恢复数据旁路并优化组合加减法。27 MHz 约束下布线 Fmax 为 27.058 MHz，余量很小。交付件见 [dist/V2.1](dist/V2.1/README.md)，详情见 [V2.1 报告](docs/v2.1.md)。

## V2.0

V2.0 基于 V1.1 关闭数据旁路。交付件见 [dist/V2.0](dist/V2.0/README.md)，资源、性能和时序对比见 [V2.0 报告](docs/v2.0.md)。V2.0 尚未写入单板。

## V1.1

V1.1 在 V1.0.1 基础上移除 JTAG 版 UART。独立交付件位于 [dist/V1.1](dist/V1.1/README.md)，包含 Gowin 工程、位流、下载脚本和 Dhrystone 镜像。布线 Fmax 为 26.575 MHz，27 MHz 时序尚未满足。V1.1 尚未进行单板下载验证。详见 [V1.1 报告](docs/v1.1.md)。

## V1.0.1

默认 JTAG 构建使用 VexRiscv 两级流水、数据旁路、同步寄存器堆、关闭取指注入级、直接 D-Bus 和 RV32I 软件乘除法。 JTAG 版已移除 UART 控制器、APB 映射、中断连接和 UART 端口。GPIO、定时器、调试邮箱及 JTAG 保留。

在本目录运行 `./tools/jtag_port/build.ps1` 生成 RTL、Gowin 工程并综合布线。仅生成 RTL 使用 `-GenerateOnly`。输出位于 `build/jtag_two_stage_no_injector_sync/`。V1.0 配置可通过 `-TwoStageBypassDirect` 构建。

V1.0.1 已通过 RTL 访存、JTAG 和 Dhrystone 自检，FPGA SRAM 校验及板上 Dhrystone 50,000 次自检通过。板上按标称 27 MHz 折算约 17.50 DMIPS。布线 Fmax 为 26.367 MHz，27 MHz 约束未满足，仍需优化时序。未写 Flash。详见 [版本报告](docs/v1.0.1.md)。
## 历史默认板级演示工程

同步 JTAG 下载和 PC、软件邮箱调试版本见 [JTAG 移植说明](docs/jtag_port.md)。2026-12-16 单板完成 8 KiB RAM 回读和 USER2 调试验证，FPGA 配置 SRAM 回读校验失败的记录见说明。

2026-12-16 已完成 CPU 层级与六种配置的综合对比，结果见 [VexRiscv 资源细分](docs/cpu_resource_analysis.md)。变体尚未进行时序和板级验证。本次未提交，项目目录未纳入 Git 仓库。

该工程使用 VexRiscv 上游的 **Murax 默认 CPU 插件配置**，生成包含 8 KiB 片上 RAM、GPIO、UART、定时器和调试模块的 SoC，并连接到 Sipeed Tang Nano 4K（GW1NSR-4C）。本板级配置使用 27 MHz 主时钟，并将上游 Murax LED/UART 演示程序预载到 RAM。

CPU 插件配置保持 `MuraxConfig.default`。仅将 Murax 声明的主频改为开发板 27 MHz，并为演示设置 RAM 初始化文件。

## 构建

在 PowerShell 中运行：

```powershell
./build.ps1
```

脚本从 `upstream/` 编译 VexRiscv，并把生成 RTL 放在 `build/generated/`。工程根目录的 [`murax_tangnano4k.gprj`](murax_tangnano4k.gprj) 是可交付、可用 Gowin IDE 打开的工程文件，源文件路径均相对于该目录。RAM 初始化文件会复制到 Gowin 项目的工作目录，确保综合时将演示固件写入片上 RAM。首次运行如果找不到 SBT launcher，会从 Maven Central 下载 SBT 1.6.0 launcher 到本工程 `build/`。随后脚本创建 Gowin 工程并调用本机 Gowin EDA 执行综合、布局布线和位流生成。

需要本机 Java 17 和 Gowin EDA 1.9.11.03 Education。构建输出、临时工程和 launcher 均保存在 `build/`。

## 板级连接

约束沿用本机 Tang Nano 4K 项目记录的引脚：27 MHz 时钟 45、按键复位 15、UART TX/RX 44/46、用户 LED 10。复位按键低电平有效。LED 由预载的 Murax 演示程序经 GPIO 驱动。

当前顶层将 Murax JTAG 调试输入固定为低电平。板上 COM6 属于 BL701 调试芯片，无法用它验证 FPGA UART。LED 用于基本运行观察。

## 验证状态

2026-12-16：SBT 1.6.0 / SpinalHDL 1.13.0 成功生成 Murax RTL；Gowin EDA 1.9.11.03 完成 GW1NSR-4C 综合、布局布线和 `.fs` 位流生成。资源与时序详情见 [`docs/build_report.md`](docs/build_report.md)。

同日纯 GPIO 点灯固件已通过 SRAM Program 下载，用户确认板上 LED 周期亮灭。用 `./tools/led_test/build.ps1` 可从已有生成 RTL 重建，位流位于 `build/led_test/impl/pnr/led_test.fs`。
