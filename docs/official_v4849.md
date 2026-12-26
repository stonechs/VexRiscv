# V4.8.49 异常和地址检查配置

基于 V4.8.48，CSR 配置使用 `CsrPluginConfig.smallest(...).noException`。该方法关闭 ECALL、EBREAK 和非法 CSR 访问异常生成。非法指令捕获此前已经关闭。保留机器中断、异常返回、CSR、RAS 和数据旁路。

## 生成参数

|参数|默认状态|作用|
|---|---|---|
| `-CheckBounds` | 关闭 | 启用 SoC 加载地址上限、JTAG 地址范围和回绕检查，以及宽 PC 的取指范围检查 |
| `-SkipLoaderAlignmentCheck` | 关闭 | 跳过 JTAG 字地址对齐检查，默认仍检查对齐 |
| `DebugBranchAlignment` | 关闭 | 生成调试用分支目标对齐判决，生成脚本提供此参数 |

```powershell
./build.ps1 -V4849
./build.ps1 -V4849 -CheckBounds
./build.ps1 -V4849 -SkipLoaderAlignmentCheck
```

默认关闭范围检查时，JTAG 地址超出物理 RAM 范围可能发生别名或回绕。跳过对齐检查时，字地址低两位被丢弃。仅对可信加载镜像使用此配置。对应板级参数分别为 `CHECK_BOUNDS` 和 `CHECK_ALIGNMENT`，构建脚本会同步设置板级 RTL 和 SoC 生成参数。

默认 PC 宽度为 13 位，取指目标已截断到该宽度。即使开启范围检查，也无法识别截断前的越界目标。更宽 PC 可生成现有取指范围检查。CPU 数据总线保留 RAM/APB 设备选择译码，未映射访问沿用原有行为。当前数据总线错误输入固定为零，没有独立的数据访问异常范围比较器。整数运算按位宽回绕，没有额外的数值范围异常检查。

## 保留的检查

分支对齐调试开关仅影响纠错判决，默认关闭。它不会生成对齐异常。数据总线未映射地址的设备选择仍然存在。禁用同步异常会改变 ECALL、EBREAK 和非法 CSR 访问的行为，软件不能依赖这些指令进入异常处理程序。机器中断和异常返回仍保留。

## 资源和时序

|指标|V4.8.48|V4.8.49|变化|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|552 / 108 / 42|538 / 108 / 42|−14 / 0 / 0|
|整机 LUT / FF / ALU|863 / 238 / 45|827 / 238 / 45|−36 / 0 / 0|
|CLS|575|561|−14|
|BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax MHz|28.843|27.023|−1.820|

整机 LUT 减少 4.17%。布局 2、布线 2，RAM 定向约束为 42 ns。27 MHz 下全局 Setup 和 Hold 失败端点均为 0，频率余量仅 0.023 MHz。布线对定向约束敏感，实板工作频率仍需验证。CPU 资源取综合子树，整机取布线报告。

## 性能和验证

|基准|周期|退休指令|每 MHz 分数|27 MHz 估算|Fmax 估算|
|---|---:|---:|---:|---:|---:|
|CoreMark 单次|260113|250881|3.8445|103.80|103.89|
|Dhrystone 100 次|38215|36213|1.4893 DMIPS|40.21 DMIPS|40.25 DMIPS|

CoreMark 单次仿真用于版本比较，未满足正式 10 秒计分要求。Dhrystone 仅运行 100 次。性能与 V4.8.48 的相同固件一致。

[回归记录](regression_v4849.json) 共 25/25 通过，耗时 91.688 秒。单元 15/15、集成 5/5、形式检查 3/3、静态检查 1/1、构建检查 1/1。失败与跳过均为 0。范围与对齐组合测试覆盖 8 种配置、408 个断言。另验证了 16 位 PC 的范围检查生成。未启用 RTL 覆盖率插桩，尚未上板验证。

```powershell
./build.ps1 -V4849
python -B script/release_v4849/test.py
python -B script/record_area.py V4.8.49=build/v4849_soc
python -B script/release_v4849/package.py
```

[历版资源与性能](area_performance.md) · [交付件](../dist/V4.8.49/README.md)

[布线试验记录](experiments_v4849_routes.csv) 记录已完成并提取结果的组合。d 为 RAM 定向约束纳秒数。
