# V4.8.32 分组计数与总线读回

[历版对比](area_performance.md) · [CoreMark 编译口径](coremark_control.md) · [Dhrystone 编译口径](dhrystone_control.md)

## 面积与频率

以 V4.8.31 为基线，优先比较布局布线后的整机 CLS。Gowin Education 1.9.11.03，GW1NSR-LV4CQN48PC6/I5，布局、布线选项均为 2。正式构建复现了入选方案的资源和频率。

|指标|V4.8.31|V4.8.32|变化|
|---|---:|---:|---:|
|整机 CLS|637|623|−14（−2.20%）|
|整机 LUT|1014|999|−15（−1.48%）|
|整机 FF / ALU|276 / 43|276 / 43|0 / 0|
|BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|CPU 综合 LUT / FF / ALU|664 / 137 / 40|640 / 137 / 40|−24 / 0 / 0|
|定时器综合 LUT / FF / ALU|58 / 33 / 0|55 / 33 / 0|−3 / 0 / 0|
|全局 Fmax（MHz）|20.442|22.925|+2.483|

两版生成的 14 个 Verilog 模块中，只有 MuraxJtag 和 MuraxCompactTimer 有差异。VexRiscv 和 ExMulShift 的模块内容逐字节相同。CPU 子树的 24 LUT 降幅受综合映射和跨层级优化影响，不能算成独立的 CPU 改造收益。综合 XML 中 Murax 直属 LUT 增加 15 个，加载器子树减少 3 个。整机净变化以布线报告为准。

27 MHz 全局时序仍未收敛，setup 违规端点从 63 降至 58，TNS 从 −511.014 ns 改善到 −289.179 ns，hold 违规为 0。未上板。

## 改动

- [MuraxCompactTimer.scala](../src/area/scala/MuraxCompactTimer.scala) 将 32 位加一运算分成 8 组，每组 4 位。低组运行时递增，高组在低位全为 1 时同步递增。所有组在同一边沿更新，清零优先。写 0xE0000000 清零并启动，读 0xE0000018 获取 32 位计数。复位、回绕和采样时刻保持不变。
- [AreaSoC.scala](../src/area/scala/AreaSoC.scala) 对数据总线位 31 至 1 使用 LUT4 合并 RAM 和计数器的选择。GPIO 只有 1 位，位 0 保留完整选择。未映射 APB 读返回零。
- 版本固件使用 [tests 下的基准源码](../tests/benchmarks/sources/README.md)。CoreMark 默认使用 Clang 23.1.5，回归核验单命令镜像 SHA-256。Dhrystone 复用 V4.8.31 的 GCC 15.2.0 镜像。三份重新编译的固件均与入库文件一致。旧版生成入口固定到提交 2df34e18，已重新生成并核对 V4.8.31 的 Verilog 及两个 RAM 初始化镜像。

## 实验记录

在 D:/CodexWork/Vex/experiments/area4832/ 下保存 19 组综合（含对照）、9 组实验布线、正式构建与测试日志。以下仅列完成布线的候选。除入选组合外，其余候选未做完整回归。

|候选|CLS|整机 LUT|Fmax（MHz）|
|---|---:|---:|---:|
|4 位分组并合并读回，采用|623|999|22.925|
|8 位分组|624|998|23.348|
|只合并读回|624|1009|23.309|
|5 位分组|626|1004|23.053|
|8 位分组及 JALR 低位进位 LUT|628|1001|22.632|
|3 位分组并合并读回|629|996|22.694|
|取指基址独热选择|632|1002|22.620|
|8 位分组及取指基址独热选择|633|1001|23.111|
|3 位分组|640|1008|20.889|

## 基准与验证

|RTL 仿真|周期|退休指令|IPC|分数|
|---|---:|---:|---:|---|
|CoreMark 单次|260113|250881|0.9645|3.8445 CoreMark/MHz|
|Dhrystone 100 次|38215|36213|0.9476|短测|
|Dhrystone 50000 次|19150015|18150013|0.9478|1.4860 DMIPS/MHz|

三项周期与退休指令数均与 V4.8.31 的受控结果相同。CoreMark 单次迭代只用于版本比较。按 Fmax 折算约 88.13 CoreMark/s、34.07 DMIPS，均为估算。

独立构建耗时约 135 秒，含位流生成。功能回归约 318 秒，12 组全部通过，失败和跳过均为 0。包含 3 组基准、3 组定向运算及存储、2 组 JTAG、旁路流水、异常返回、定时器与 APB 读回。旁路及异常返回分别匹配 688、157 项退休与存储事件，停顿和事件周期一致。静态检查 10/10 通过。未采集代码覆盖率。

[定时器等价检查](../tests/timer/group_equivalence.py) 用 Yosys 的时序归纳证明复位后对任意 APB 输入，两版计数值、运行状态和总线输出一致。独立读回测试还核对了 8192 组选择和数据输入。正式位流 SHA-256 为 `31a3fdb38d1c4898e221269210da4901bb7f3e530767f4501b4ebd8a1d17e289`。

## 构建与复现

```powershell
./build.ps1 -V4832
./script/release_v4832/build_firmware.ps1
python -B script/release_v4832/test.py
python -B script/record_area.py V4.8.32=build/v4832_soc
./build.ps1 -V4831 -GenerateOnly
python -B tests/timer/group_equivalence.py build/v4831_soc/MuraxJtag.v build/v4832_soc/MuraxJtag.v
```
