# Murax Tang Nano 4K

当前版本为 **V4.8.51**。[交付件](dist/V4.8.51/README.md) · [版本报告](docs/official_v4851.md) · [实验记录](docs/experiments_v4851.csv) · [回归记录](docs/regression_v4851.json) · [历版性能与资源](docs/area_performance.md)

本轮优化 CPU 的取指、RS1 和 Load 选择逻辑，共用 JTAG 与 CPU 的 RAM 读回路径，并将 32 位定时器改为进位链计数。相对 V4.8.50，整机 LUT 从 827 降至 734（−11.25%），CPU LUT 从 538 降至 530（−1.49%）。整机 ALU 从 45 增至 77，Logic 从 872 降至 811（−7.00%），CLS 从 561 降至 558。FF 238、BSRAM 8、DSP 2 均不变。

全局 Fmax 为 **27.042 MHz**，27 MHz 下最差 Setup 余量仅 0.058 ns。CoreMark 单次仿真为 3.8445/MHz，Dhrystone 100 次为 1.4893 DMIPS/MHz，按 27 MHz 折算为 103.80 分和 40.21 DMIPS。尚未上板验证。

~~~powershell
./build.ps1 -V4851
python -B script/release_v4851/test.py
~~~

上一版本 **V4.8.50**。[交付件](dist/V4.8.50/README.md) · [版本报告](docs/official_v4850.md) · [回归记录](docs/regression_v4850.json)

V4.8.50 增加数据总线固定目标模式和可选的有符号算术溢出诊断。默认保留 RAM、GPIO、定时器的地址译码，溢出诊断默认关闭。关闭译码后所有数据访问都路由到指定目标，地址可能产生别名。

```powershell
./build.ps1 -V4850
./build.ps1 -V4850 -DisableDataAddressDecode -FixedDataTarget RAM -OutputDirectory ../experiments/v4850_fixed_ram
./build.ps1 -V4850 -CheckArithmeticOverflow
python -B script/release_v4850/test.py
```

详见 [参数说明](docs/official_v4850.md)。

上一版本 **V4.8.49**。[交付件](dist/V4.8.49/README.md) · [版本报告](docs/official_v4849.md) · [回归记录](docs/regression_v4849.json)

上一版本 **V4.8.48**。[交付件](dist/V4.8.48/README.md) · [版本报告](docs/official_v4848.md) · [历版性能与资源](docs/area_performance.md) · [CSV](docs/area_performance.csv)

V4.8.49 关闭 CSR 同步异常生成，默认关闭加载范围检查并保留字地址对齐检查。整机为 827 LUT、238 FF、45 ALU、561 CLS、8 BSRAM、2 DSP，Fmax 为 **27.023 MHz**，27 MHz 时序余量很小。CoreMark 为 3.8445/MHz，Dhrystone 100 次为 1.4893 DMIPS/MHz。按 27 MHz 折算分别为 103.80 分和 40.21 DMIPS。尚未上板。

```powershell
./build.ps1 -V4849
./build.ps1 -V4849 -CheckBounds
./build.ps1 -V4849 -SkipLoaderAlignmentCheck
python -B script/release_v4849/test.py
```

关闭范围检查可能使越界加载地址别名或回绕。详见 [检查范围与限制](docs/official_v4849.md)。

从 [GenerateArea.scala](src/area/scala/GenerateArea.scala) 生成完整 MuraxJtag。CPU 和定时器逻辑均在 [Scala 源码](src/area/scala) 中维护。板级 JTAG 位于 [src/v4835/rtl](src/v4835/rtl)。工具链要求见 [V4.8.22 构建说明](docs/official_v4822.md#构建与回归)。

```powershell
./build.ps1 -GenerateOnly
./build.ps1 -V4848
python -B script/release_v4848/test.py
```

V4.8.48 复用 DSP 高低字选择、移位量和 Store 写数据选择逻辑，提前计算 Load 符号位。保留 CSR、RAS、MEM 旁路及地址检查。CPU 为 552 LUT、108 FF、42 ALU，整机为 863 LUT、238 FF、45 ALU、575 CLS、8 BSRAM、2 DSP。全局 Fmax 为 **28.843 MHz**。CoreMark 为 3.8445/MHz，Dhrystone 100 次为 1.4893 DMIPS/MHz。按 27 MHz 折算为 103.80 分和 40.21 DMIPS，按 Fmax 折算为 110.89 分和 42.96 DMIPS。尚未上板。[实验对比](docs/experiments_v4848.csv)

使用 `./build.ps1 -V4847` 复建 [V4.8.47](docs/official_v4847.md)。

V4.8.47 复用 DSP 输出寄存器保存写回结果，精简 MEM 状态并提前译码部分控制。CPU 为 603 LUT、108 FF、42 ALU，整机为 957 LUT、238 FF、45 ALU、598 CLS、8 BSRAM、2 DSP。全局 Fmax 为 **27.026 MHz**，板级 27 MHz 余量很小。CoreMark 为 3.8445/MHz，Dhrystone 100 次为 1.4893 DMIPS/MHz。按 27 MHz 折算分别为 103.80 分和 40.21 DMIPS。未上板。[实验对比](docs/experiments_v4847.csv)

使用 `./build.ps1 -V4846` 复建 [V4.8.46](docs/official_v4846.md)。

V4.8.46 用 3 个 LUT4 替换取指纠错地址低位的独立进位链。整机少用 5 ALU 和 6 CLS，增加 3 LUT，布线后为 958 LUT、267 FF、45 ALU、596 CLS、8 BSRAM、2 DSP。CPU 综合为 603 LUT、137 FF、42 ALU。全局 Fmax 为 **27.251 MHz**。CoreMark 为 3.8445/MHz，按 27 MHz 和 Fmax 分别折算 103.80 和 104.77 分。Dhrystone 100 次为 1.4893 DMIPS/MHz，按 Fmax 折算 40.59 DMIPS。未上板。[实验对比](docs/experiments_v4846.csv)

使用 `./build.ps1 -V4845` 复建 [V4.8.45](docs/official_v4845.md)。

V4.8.45 将 32 位定时器改为两位分组，在第 20 位并行计算进位。整机减少 8 LUT 和 3 CLS，现为 955 LUT、267 FF、50 ALU、602 CLS、8 BSRAM、2 DSP。CPU 为 600 LUT、137 FF、45 ALU。全局 Fmax 为 **27.034 MHz**，板级 27 MHz 余量较小，尚未上板。CoreMark 为 3.8445/MHz，按 27 MHz 折算 103.80 分，按 Fmax 折算 103.93 分。Dhrystone 100 次为 1.4893 DMIPS/MHz，按 Fmax 折算 40.26 DMIPS。[实验对比](docs/experiments_v4845.csv)

使用 `./build.ps1 -V4844` 复建 [V4.8.44](docs/official_v4844.md)。

V4.8.44 共享异常与 RAS 基址，优化 Load 扩展和 RS2 低位选择。CPU 为 599 LUT、137 FF、45 ALU，整机为 963 LUT、267 FF、50 ALU、605 CLS、8 BSRAM、2 DSP。全局 Fmax 为 27.820 MHz。CoreMark 为 3.8445/MHz，Dhrystone 100 次为 1.4893 DMIPS/MHz。未上板。

使用 `./build.ps1 -V4843` 复建 [V4.8.43](docs/official_v4843.md)。

V4.8.43 并行计算预测与纠错地址，缩短 Load 旁路到分支判决的路径。全局 Fmax 为 **27.766 MHz**，板级 PLL 仍为 27 MHz。CPU 为 613 LUT、137 FF、56 ALU，整机为 981 LUT、267 FF、60 ALU、620 CLS、8 BSRAM、2 DSP。CoreMark 为 3.8445/MHz，按 27 MHz 估算 103.80 分，按 Fmax 估算 106.75 分。Dhrystone 100 次为 1.4893 DMIPS/MHz。未上板。[版本报告](docs/official_v4843.md) · [实验对比](docs/experiments_v4843.csv)

使用 `./build.ps1 -V4842` 复建 [V4.8.42](docs/official_v4842.md)。

V4.8.42 合并取指偏移译码，预测与纠错共享高 10 位 PC 加法器。CPU 为 580 LUT、137 FF、45 ALU。整机为 947 LUT、267 FF、50 ALU、605 CLS、8 BSRAM、2 DSP。全局 Fmax 为 25.088 MHz，未满足板级 27 MHz。CoreMark 为 3.8445/MHz，按 Fmax 折算 96.45 分。Dhrystone 100 次为 1.4893 DMIPS/MHz。[版本报告](docs/official_v4842.md) · [实验对比](docs/experiments_v4842.csv)

使用 `./build.ps1 -V4841` 复建 [V4.8.41](docs/official_v4841.md)。

V4.8.41 复用整数加法器高位输入，将 RS1 高位清零并入旁路选择。CPU 为 607 LUT、137 FF、49 ALU。整机为 962 LUT、267 FF、56 ALU、604 CLS、8 BSRAM、2 DSP。全局 Fmax 为 24.925 MHz，未满足板级 27 MHz。[版本报告](docs/official_v4841.md) · [实验对比](docs/experiments_v4841.csv)

使用 `./build.ps1 -V4840` 复建 [V4.8.40](docs/official_v4840.md)。

V4.8.40 合并数据总线读响应，简化定时器读回。Murax 顶层互连由 129 降至 117 LUT。整机为 970 LUT、267 FF、56 ALU、605 CLS、8 BSRAM、2 DSP。全局 Fmax 为 24.093 MHz，仍未满足 27 MHz。详见[版本报告](docs/official_v4840.md)和[实验对比](docs/experiments_v4840.csv)。

使用 `./build.ps1 -V4839` 复建 [V4.8.39](docs/official_v4839.md)。

V4.8.39 将取指预测与 EX 纠错的高 7 位加法器合并，低 6 位各自计算并保留进位。CPU 为 610 LUT、137 FF、49 ALU。整机为 975 LUT、268 FF、56 ALU、615 CLS、8 BSRAM、2 DSP。全局 Fmax 为 23.717 MHz，未满足 27 MHz 板级时钟。[版本报告](docs/official_v4839.md) · [共享方案对比](docs/experiments_v4839.csv)

使用 `./build.ps1 -V4838` 复建 [V4.8.38](docs/official_v4838.md)。

V4.8.38 简化一项 RAS 的返回预测和纠错判决。CPU 为 608 LUT、137 FF、56 ALU，整机为 977 LUT、268 FF、60 ALU、622 CLS、8 BSRAM、2 DSP。全局 Fmax 为 23.511 MHz，未满足 27 MHz 板级时钟。详见[版本报告](docs/official_v4838.md)。

从 V4.8.38 起 Dhrystone 仅跑 100 次。V4.8.38 和 V4.8.39 均为 38215 拍、1.4893 DMIPS/MHz。旧版 50000 次成绩仅保留作历史记录。使用 `./build.ps1 -V4837` 复建 [V4.8.37](docs/official_v4837.md)。

V4.8.37 让 BEQ/BNE 复用整数 ALU 的异或结果，每个有效 PC 位用一个 LUT4 选择预测或纠错地址。CPU 为 620 LUT、137 FF、56 ALU。整机为 986 LUT、268 FF、60 ALU、632 CLS、8 BSRAM、2 DSP。全局 Fmax 为 27.256 MHz，板级时钟仍为 27 MHz。详见[版本报告](docs/official_v4837.md)。

|版本|CoreMark 周期|CoreMark/MHz|27 MHz 总分估算|Fmax 总分估算|
|---|---:|---:|---:|---:|
|V4.8.39|260113|3.8445|—|91.18|
|V4.8.38|260113|3.8445|—|90.39|
|V4.8.37|260113|3.8445|103.80|104.79|
|V4.8.36|260113|3.8445|103.80|108.40|

总分由相同固件的单次 RTL 仿真周期折算，供版本对比。使用 `./build.ps1 -V4836` 复建 [V4.8.36](docs/official_v4836.md)。

V4.8.36 并行计算预测 PC 和 EX 纠错地址，提前计算返回预测，分组判断分支操作数是否相等。全局 Fmax 从 21.628 提升至 **28.196 MHz**，超过 25 MHz 目标。板上 PLL 仍输出 27 MHz，布线后 Setup 和 Hold 均无违规。整机 1001 LUT、268 FF、60 ALU、633 CLS、8 BSRAM、2 DSP。沿用 V4.8.35 板级 RTL 和固件，时序约束见 [V4.8.36 SDC](src/v4836/rtl/murax_tangnano4k_jtag.sdc)。

V4.8.35 合入 dir+raw 乘移控制优化。整机 991 LUT、268 FF、43 ALU、619 CLS，Fmax 21.628 MHz。

V4.8.34 将 JTAG 六路输入改为一级系统时钟采样，保留 TCK 边沿历史。一级采样降低跨时钟域亚稳态隔离能力，需上板验证。整机为 993 LUT、268 FF、43 ALU、628 CLS，Fmax 为 21.939 MHz。

V4.8.33 精简 JTAG 同步桥并保护等待 ACK 的写数据。定时器按 4 位分组，RAM 和定时器共用读回选择。写 0xE0000000 清零并自动启动，读 0xE0000018 获取计数。27 MHz 下约 159.07 秒回绕一次。计数值不可写。

V4.8.33 整机使用 627 CLS、993 LUT、274 FF、43 ALU、8 BSRAM 和 2 DSP。全局 Fmax 为 22.867 MHz，27 MHz 约束未满足。

|RTL 仿真|周期数|分数|
|---|---:|---:|
|CoreMark 单次（受控复测）|260113|3.8445 CoreMark/MHz|
|Dhrystone 50000 次|19150015|1.4860 DMIPS/MHz|
|Dhrystone 100 次|38215|短回归|

使用 `./build.ps1 -V4835` 构建 [V4.8.35](docs/official_v4835.md)，使用 `-V4834` 构建 [V4.8.34](docs/official_v4834.md)，使用 `-V4833` 构建 [V4.8.33](docs/official_v4833.md)，使用 `-V4832` 构建 [V4.8.32](docs/official_v4832.md)，使用 `-V4831` 构建 [V4.8.31](docs/official_v4831.md)，使用 `-V4830` 构建 [V4.8.30](docs/official_v4830.md)，使用 `-V4829` 构建 [V4.8.29](docs/official_v4829.md)，使用 `-V4828` 构建 [V4.8.28](docs/official_v4828.md)，使用 `-V4827` 构建 [V4.8.27](docs/official_v4827.md)，使用 `./build.ps1 -V4826` 构建 [V4.8.26](docs/official_v4826.md)，使用 `-V4825` 构建 [V4.8.25](docs/official_v4825.md)，使用 `-V4824` 构建 [V4.8.24](docs/official_v4824.md)，使用 `-V4823` 构建 [V4.8.23](docs/official_v4823.md)。单独使用生成的 RTL 时，请同时保留指令 RAM 和寄存器堆的两份 `MuraxJtag.v_*.bin` 初始化文件。

V4.8.14 的低 CPU LUT 方案可用 `./build.ps1 -V4814Compact` 构建。V4.8.14 的默认构建使用整机 CLS 更少的配置。详见 [V4.8.14 报告](docs/official_v4814.md)。

历史 area 版本见 [V4.8.18](docs/official_v4818.md)、[V4.8.17](docs/official_v4817.md)、[V4.8.16](docs/official_v4816.md)、[V4.8.15](docs/official_v4815.md)、[V4.8.14](docs/official_v4814.md)、[V4.8.13](docs/official_v4813.md)、[V4.8.12](docs/official_v4812.md)、[V4.8.11](docs/official_v4811.md)、[V4.8.10](docs/official_v4810.md)、[V4.8.9](docs/official_v489.md)、[V4.8.8](docs/official_v488.md)、[V4.8.7](docs/official_v487.md)、[V4.8.6](docs/official_v486.md)、[V4.8.5](docs/official_v485.md)、[V4.8.4](docs/official_v484.md)、[V4.8.3](docs/official_v483.md) 和 [V4.8.2](docs/official_v482.md)。用对应版本开关构建，例如 `./build.ps1 -V486`。

历史版本 [V4.8.1](docs/official_v481.md) 和 [V4.8](docs/official_v48.md) 分别使用 ./build.ps1 -V481 和 ./build.ps1 -V48 构建。

历史主线为 **V4.7**。运行 `./build.ps1 -V47` 构建，运行 `python -B script/release_v47/test.py` 回归。使用仓库内的定版 Verilog 和固件。整机 1532 LUT、578 FF、196 ALU，Fmax 27.134 MHz。详见 [V4.7 报告](docs/official_v47.md)。

CoreMark 使用 LLVM 23.1.5 一致性复测。旧版 LLVM 21 重编结果不可直接比较，详见 [CoreMark 一致性报告](docs/coremark_control.md)。

Dhrystone 的原始镜像和定时器适配版也已核对，见 [Dhrystone 一致性复测](docs/dhrystone_control.md)。

## 频率优先版本

|版本|全局 Fmax|CLS|说明|
|---|---:|---:|---|
|[V4.8](docs/official_v48.md)|27.238 MHz|1056|满足 27 MHz 全局约束，保留 USER1/USER2|
|[V4.7](docs/official_v47.md)|27.134 MHz|1080|满足 27 MHz 全局约束，保留完整流水|

V4.8.36 的布线 Fmax 为 28.196 MHz，满足板级 27 MHz 时钟约束。

[下载 V4.8.36 发布件](https://github.com/stonechs/VexRiscv/releases/tag/V4.8.36) · [V4.8.13 历史发布件](https://github.com/stonechs/VexRiscv/releases/tag/V4.8.13)

## 历史版本

历史 area 版本为 **V4.6**。CPU LUT 减少 12.33%，Fmax 25.976 MHz，未满足 27 MHz。运行 ./build.ps1 -V46 构建。见 [V4.6](docs/official_v46.md)。

历史正式版本为 **V4.5.3**。CPU 保持三级流水，Dhrystone 和 CoreMark 固件启用 GP 松弛。布线 Fmax 27.064 MHz，整机 1775 LUT、705 FF、272 ALU。运行 ./build.ps1 -V453 构建，运行 ./script/release_v453/test_benchmarks.ps1 仿真。详见 [V4.5.3 报告](docs/official_v453.md)。

V4.2.2 配置说明，取指最大未完成请求数为 2，并合并 MEM 写回选择。运行 `./build.ps1 -V422` 构建，运行 `./script/release_v422/test_coremark.ps1` 测试 CoreMark。见 [V4.2.2 报告](docs/official_v422.md)。使用 `./build.ps1 -V421` 重建 V4.2.1。使用 `./build.ps1 -V42` 重建 V4.2。V3.1 可用 `./build.ps1 -V31` 重建。V3.0.2 可用 `./build.ps1 -V302` 重建，V3.0.1 可用 `./build.ps1 -V301` 重建，V3.0.0 可用 `./build.ps1 -V293` 重建。资源和时序见 [V3.1 报告](docs/official_v31.md)。

CoreMark 和 Dhrystone 源码及编译预设已纳入仓库。运行 `./tools/build_benchmarks.ps1` 构建，详见 [基准测试构建说明](docs/benchmarks.md)。

V2.9.3 使用 EX/MEM 两拍移位和原始 `cmd.ready` 逻辑，关闭 Load 快速旁路。运行 `./build.ps1 -V293` 构建。历史交付件保持不变。配置见 [V2.9.3 报告](docs/official_v293.md)。

## V2.5

V2.5 在 V2.4 三级流水基础上关闭静态分支预测和单项 RAS，保留目标预计算与数据旁路。运行 `./script/release_v25/build.ps1` 构建，运行 `./script/harvard/test_v25.ps1` 回归。交付件见 [dist/V2.5](dist/V2.5/README.md)，详情见 [V2.5 配置](docs/official_v25.md)。

## V2.3

V2.3 使用简单 ALU 和写回缓冲旁路，8 KiB 指令 RAM 与 4 KiB 单端口数据 RAM。运行 `./script/jtag_port/build.ps1 -V23` 构建。交付件见 [dist/V2.3](dist/V2.3/README.md)，详情见 [V2.3 配置](docs/official_v23.md)。

V2.2 JTAG 构建采用[正式三级流水配置](docs/official_harvard.md)，包含独立 I/D RAM、完整数据旁路和单项 RAS。运行 `./script/jtag_port/build.ps1 -V22` 构建。历史 V2.1 交付件保持原样。

V2.2 交付件见 [dist/V2.2](dist/V2.2/README.md)。使用 `./script/release_v22/package_v22.ps1` 可重新构建和打包到不存在的输出目录。

## V2.1

V2.1 恢复数据旁路并优化组合加减法。27 MHz 约束下布线 Fmax 为 27.058 MHz，余量很小。交付件见 [dist/V2.1](dist/V2.1/README.md)，详情见 [V2.1 报告](docs/v2.1.md)。

## V2.0

V2.0 基于 V1.1 关闭数据旁路。交付件见 [dist/V2.0](dist/V2.0/README.md)，资源、性能和时序对比见 [V2.0 报告](docs/v2.0.md)。V2.0 尚未写入单板。

## V1.1

V1.1 在 V1.0.1 基础上移除 JTAG 版 UART。独立交付件位于 [dist/V1.1](dist/V1.1/README.md)，包含 Gowin 工程、位流、下载脚本和 Dhrystone 镜像。布线 Fmax 为 26.575 MHz，27 MHz 时序尚未满足。V1.1 尚未进行单板下载验证。详见 [V1.1 报告](docs/v1.1.md)。

## V1.0.1

默认 JTAG 构建使用 VexRiscv 两级流水、数据旁路、同步寄存器堆、关闭取指注入级、直接 D-Bus 和 RV32I 软件乘除法。 JTAG 版已移除 UART 控制器、APB 映射、中断连接和 UART 端口。GPIO、定时器、调试邮箱及 JTAG 保留。

在本目录运行 `./script/jtag_port/build.ps1` 生成 RTL、Gowin 工程并综合布线。仅生成 RTL 使用 `-GenerateOnly`。输出位于 `build/jtag_two_stage_no_injector_sync/`。V1.0 配置可通过 `-TwoStageBypassDirect` 构建。

V1.0.1 已通过 RTL 访存、JTAG 和 Dhrystone 自检，FPGA SRAM 校验及板上 Dhrystone 50,000 次自检通过。板上按标称 27 MHz 折算约 17.50 DMIPS。布线 Fmax 为 26.367 MHz，27 MHz 约束未满足，仍需优化时序。未写 Flash。详见 [版本报告](docs/v1.0.1.md)。
## 历史默认板级演示工程

同步 JTAG 下载和 PC、软件邮箱调试版本见 [JTAG 移植说明](docs/jtag_port.md)。2026-12-16 单板完成 8 KiB RAM 回读和 USER2 调试验证，FPGA 配置 SRAM 回读校验失败的记录见说明。

2026-12-16 已完成 CPU 层级与六种配置的综合对比，结果见 [VexRiscv 资源细分](docs/cpu_resource_analysis.md)。变体尚未进行时序和板级验证。本次未提交，项目目录未纳入 Git 仓库。

该工程使用 VexRiscv 上游的 **Murax 默认 CPU 插件配置**，生成包含 8 KiB 片上 RAM、GPIO、UART、定时器和调试模块的 SoC，并连接到 Sipeed Tang Nano 4K（GW1NSR-4C）。本板级配置使用 27 MHz 主时钟，并将上游 Murax LED/UART 演示程序预载到 RAM。

CPU 插件配置保持 `MuraxConfig.default`。仅将 Murax 声明的主频改为开发板 27 MHz，并为演示设置 RAM 初始化文件。

## 构建

在 PowerShell 中运行：

```powershell
./build.ps1 -LegacyDemo
```

脚本从 `upstream/` 编译 VexRiscv，并把生成 RTL 放在 `build/generated/`。工程根目录的 [`murax_tangnano4k.gprj`](murax_tangnano4k.gprj) 是可交付、可用 Gowin IDE 打开的工程文件，源文件路径均相对于该目录。RAM 初始化文件会复制到 Gowin 项目的工作目录，确保综合时将演示固件写入片上 RAM。首次运行如果找不到 SBT launcher，会从 Maven Central 下载 SBT 1.6.0 launcher 到本工程 `build/`。随后脚本创建 Gowin 工程并调用本机 Gowin EDA 执行综合、布局布线和位流生成。

需要本机 Java 17 和 Gowin EDA 1.9.11.03 Education。构建输出、临时工程和 launcher 均保存在 `build/`。

## 板级连接

约束沿用本机 Tang Nano 4K 项目记录的引脚：27 MHz 时钟 45、按键复位 15、UART TX/RX 44/46、用户 LED 10。复位按键低电平有效。LED 由预载的 Murax 演示程序经 GPIO 驱动。

当前顶层将 Murax JTAG 调试输入固定为低电平。板上 COM6 属于 BL701 调试芯片，无法用它验证 FPGA UART。LED 用于基本运行观察。

## 验证状态

2026-12-16：SBT 1.6.0 / SpinalHDL 1.13.0 成功生成 Murax RTL；Gowin EDA 1.9.11.03 完成 GW1NSR-4C 综合、布局布线和 `.fs` 位流生成。资源与时序详情见 [`docs/build_report.md`](docs/build_report.md)。

同日纯 GPIO 点灯固件已通过 SRAM Program 下载，用户确认板上 LED 周期亮灭。用 `./script/led_test/build.ps1` 可从已有生成 RTL 重建，位流位于 `build/led_test/impl/pnr/led_test.fs`。
