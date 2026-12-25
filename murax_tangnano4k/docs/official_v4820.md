# V4.8.20 由 SpinalHDL 生成完整三段流水 CPU

以 [V4.8.19](official_v4819.md) 为对照。正式构建从 Scala 生成包含 VexRiscv 和外设的 `MuraxJtag.v` 及指令 RAM 初始化文件。生成过程不读取历史 CPU Verilog，不调用 `integrate.py` 或其他 RTL 补丁脚本。开发时修改 [src/area/scala](../src/area/scala) 后重新构建即可。

## 资源与性能

|Gowin 指标|V4.8.19|V4.8.20|变化|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|760 / 172 / 40|769 / 172 / 40|+9 / 0 / 0|
|整机 LUT / FF / ALU|1224 / 410 / 84|1229 / 410 / 84|+5 / 0 / 0|
|CLS|797|804|+7|
|BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax MHz|22.637|20.611|−2.026|

Gowin Education 1.9.11.03，GW1NSR-LV4CQN48PC6/I5，布局和布线选项均为 2。CPU 取综合报告 `system_cpu` 子树，含乘移单元 138 LUT。整机取布线后报告。27 MHz 下 sys_clk 有 75 个 setup 违规端点、0 个 hold 违规端点。生成了位流，未上板。

|RTL 仿真|两版周期数|两版退休指令数|RAW 等待|分数|
|---|---:|---:|---:|---:|
|CoreMark 单次|261142|250881|0|3.8293 CoreMark/MHz|
|Dhrystone 100 次|39416|36213|0|短回归|
|Dhrystone 50000 次|19750016|18150013|0|1.4409 DMIPS/MHz|

复用原固件，分别检查固件读数与独立监视器计数。CoreMark 单次运行用于版本比较，未达到官方 10 秒要求。见[历版对比](area_performance.md)。

## 代码位置与约束

|源码|实现|
|---|---|
|[GenerateArea.scala](../src/area/scala/GenerateArea.scala)|组装上游 VexRiscv 插件和本版插件，配置同步寄存器堆、EX 读口、三段流水和静态预测。|
|[AreaDatapath.scala](../src/area/scala/AreaDatapath.scala)|AreaHazard 用同步读地址预判两路 WB 命中，保存 2 位命中标志和一份 32 位数据。EX 与 MEM 比较采用分组 LUT4。MEM 优先，未就绪时阻塞，Load 等待 MEM 实际完成。AreaDBus 共用旁路与写回数据，处理子字扩展和 Store 数据复制。|
|[AreaDatapath.scala](../src/area/scala/AreaDatapath.scala) 与 [ExMulShift.scala](../src/area/scala/ExMulShift.scala)|AreaSrc 和 AreaAlu 共用 32 位加减链、减法判等和比较进位。AreaMul 用 8×4 行列译码生成移位因子，在 EX 用同一个 33×33 有符号乘法器处理 MUL 系列与移位。右移零位取低字。Gowin LUT4、ALU 使用原语接口。|
|[AreaPipeline.scala](../src/area/scala/AreaPipeline.scala)|在 VexRiscv 流水级的默认驱动处重建 EX 控制。EX 保存指令高 30 位，低两位还原为 11。MEM 复用 32 位数据低两位保存字节位置，类别和子类型共 3 位。CSR 地址在 EX 译码，MRET 复用子类型。|
|[AreaFetch.scala](../src/area/scala/AreaFetch.scala)|同步指令 RAM 保持响应。顺序、预测、纠错、JALR 共用加法器，保留 JALR 低位进位，位 2 至 4 使用 LUT。异常入口和返回也受 PC 位宽限制。板级未连接的旧调试注入端口固定不就绪。|
|[AreaSoC.scala](../src/area/scala/AreaSoC.scala) 与 [MuraxCompactTimer.scala](../src/area/scala/MuraxCompactTimer.scala)|保留 8 KiB 指令 RAM、4 KiB 数据 RAM、加载器互锁和 APB 映射。取指有效位仅在接受读命令时更新。预分频器使用倒计数，写入当拍重载。|

默认配置限定 8 KiB 代码空间、32 位定长指令、RV32I 加乘法子集、机器模式、无独立 WB 级。增加压缩指令、除法或其他特权级时，需要重新审核 `AreaPipeline` 的掩码和 MEM 分类。固定时延的保持型指令 RAM 接口不可直接替换为可变延迟总线。板级顶层、USER1/USER2 加载器、约束和固件继续沿用 `src/v4819`。仅对照测试读取旧版 CPU RTL。

## 构建与回归

在仓库根目录使用 PowerShell 7。生成器使用 Java 17、sbt launcher 1.6.0、SpinalHDL 1.13.0。默认从同级 `../upstream` 的 [SpinalHDL/VexRiscv](https://github.com/SpinalHDL/VexRiscv/tree/baf7dc82f855eddaf5b0a20a6802c526f127e38a) 提取提交 `baf7dc82f855eddaf5b0a20a6802c526f127e38a` 的源码和构建配置，不修改该工作区。编译清单见 [area.sbt](../script/release_v4820/area.sbt)。首次运行需有 Maven 缓存或网络连接。工具路径可通过 [generate.ps1](../script/release_v4820/generate.ps1) 的 `-Java`、`-Launcher`、`-Upstream` 参数指定。

```powershell
# 生成 RTL 和工程文件
./build.ps1 -V4820 -GenerateOnly
# 重新生成并执行 Gowin 综合、布局布线和位流生成
./build.ps1
# 运行仿真及对照测试
python -B script/release_v4820/test.py
python -B script/record_area.py V4.8.20=build/v4820_soc
```

输出位于 `build/v4820_soc/`。回归使用 RISC-V GCC、Verilator、Icarus Verilog、MSYS2 和 Gowin 仿真库，工具路径见 [test.py](../script/release_v4820/test.py)。默认配置两次独立生成的 RTL 与初始化文件逐字节一致。RTL SHA-256 为 `6558767a6203bad1a088a511478942373be399d1c4a9fe5b3f688a159946981a`。

可单独生成参数化配置。以下 14 位配置已验证能生成并启用分支对齐调试逻辑，未进行完整回归。修改 PC 位宽不会扩大板载 RAM。

```powershell
./script/release_v4820/generate.ps1 -PcWidth 14 -DebugBranchAlignment -OutputDirectory ../experiments/v4820_migration/pc14_debug
```

## 验证与实验记录

- [旁路冒烟](../tests/bypass_pipeline.py) 在取指反压和数据总线随机等待下对照退休 PC、指令、寄存器写回及存储事件。两版均为 932 拍、665 次退休、5 次存储。两路 WB 命中 97 / 72 次，同时命中 16 次，MEM 覆盖较旧 WB 命中 44 次。
- [中断与返回](../tests/area_trap.S) 检查 MTIP、mcause、MRET、恢复地址、跨 8 KiB 的 JALR 低位进位与链接地址。两版均为 200 拍、156 次退休、1 次存储。测试曾暴露启动阶段预测符号扩展的未知值，现直接读取指令位 31。
- Store 字节通道与有符号、无符号比较，乘移定向和穷举用例，以及 USER1 加载、HOLD 后结果读回均纳入回归。测试覆盖指定程序和输入，未做全指令形式等价证明。

|迁移阶段|CPU LUT / FF / ALU|整机 CLS|Fmax MHz|结论|
|---|---:|---:|---:|---|
|异常地址保留全宽、旧注入状态机存在|873 / 235 / 40|877|21.901|PC、mepc 和调试 PC 多保留 60 FF，注入状态多 3 FF。|
|限制全部 PC 来源并关闭旧注入，乘移平铺|828 / 172 / 40|834|21.199|已恢复寄存器规模。|
|乘移独立组件并清理被覆盖的默认驱动|798 / 172 / 40|827|21.964|中断测试暴露预测未知值。|
|Decode 和 EX 共用直接按位判断的预测函数|769 / 172 / 40|804|20.611|正式配置。|

本机实验记录位于 `D:/CodexWork/Vex/experiments/v4820_migration/`。网表确认 EX 指令 30 FF、WB 数据 32 FF、WB 命中 2 FF、EX→MEM 数据 32 FF，取指、EX、MEM、mepc 各使用 11 个有效字地址位。LUT 与布局结果仍有差异。
