# V4.8.22 寄存器堆初始化、取指和低位选源优化

本版在 [V4.8.21](official_v4821.md) 上启用 RegFilePlugin 的 `zeroBoot` 并关闭 `x0Init`。两个同步读口仍各用一块 SDPB。写回数据直接送入寄存器堆，消除了复位后首拍写零所需的 32 位数据选择和 5 位地址选择。CPU 的 LUT 净减少量还受其他逻辑重新映射影响。

## 正式构建结果

|Gowin 指标|V4.8.21|V4.8.22|变化|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|756 / 172 / 40|723 / 171 / 40|−33 / −1 / 0|
|整机 LUT / FF / ALU|1220 / 410 / 84|1176 / 408 / 84|−44 / −2 / 0|
|CLS|802|782|−20|
|BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax MHz|21.532|22.477|+0.945|

Gowin Education 1.9.11.03，GW1NSR-LV4CQN48PC6/I5，布局与布线选项均为 2。CPU 取综合 XML 的 system_cpu 子树，整机取布线报告。27 MHz 的 sys_clk 有 57 个 setup 违规端点，hold 为 0。最差路径从数据 RAM 的 DO[15] 到指令 RAM 的 AD[13]。已生成位流，未上板。见[历版资源与性能](area_performance.md)。

正式版与 initLow 的 RTL SHA-256 均为 `31b6b5031c4012c2c8fea2085d32a6a7db603d4229def1d99cab2850b17e146c`。已用固定提交重新生成 V4.8.21，散列与原记录一致。

## RTL 仿真

|项目|周期|退休指令|RAW 等待|分数|
|---|---:|---:|---:|---:|
|CoreMark 单次|261142|250881|0|3.8293 CoreMark/MHz|
|Dhrystone 100 次|39416|36213|0|短回归|
|Dhrystone 50000 次|19750016|18150013|0|1.4409 DMIPS/MHz|

三项的周期和退休指令数与 V4.8.21 相同。CoreMark 为 2 KiB 单次迭代，供版本比较，未达到官方 10 秒运行要求。

- [旁路冒烟](../tests/bypass_pipeline/README.md) 与 V4.8.21 对照，932 拍、665 次退休、5 次存储。WB 命中 RS1 / RS2 分别为 97 / 72 次，双源同时命中 16 次，MEM 优先 44 次。另与 V4.8.19 对照通过。
- 中断、MRET 和 JALR 用例为 200 拍、156 次退休、1 次存储。两项逐拍对照的事件周期、退休、寄存器写回、存储及等待统计均一致。已从首个时钟开始检查 x0 恒为零且写口禁止写 x0。
- Store 字节通道、比较、四种乘法、立即数和寄存器移位、0 至 31 全部移位量及 JTAG USER1 加载与 HOLD 后读回通过。

## x0 与复位

[GenerateArea.scala](../src/area/scala/GenerateArea.scala) 配置 FPGA 加载位流时将寄存器堆初始化为零。[AreaPipeline.scala](../src/area/scala/AreaPipeline.scala) 在 EX 禁止 rd 为零的写回，RegFilePlugin 在写端口再次检查地址。热复位不会重新加载 BSRAM，x0 靠禁止写入保持为零，x1 至 x31 不保证在热复位后清零。MEM 旁路优先级、WB 缓冲和 EX 乘移保持不变。

生成目录中的 `MuraxJtag.v_toplevel_system_cpu_RegFilePlugin_regFile.bin` 是 32 行、每行 32 个零的文本文件。单独移植或仿真生成的 RTL 时，须将它和指令 RAM 初始化文件一起放到工具的运行目录。构建和回归脚本已处理这些文件。

## 取指和低位选源

- [AreaSoC.scala](../src/area/scala/AreaSoC.scala) 接收与取指插件相同的 PC 宽度。默认 13 位地址只覆盖 8 KiB 指令 RAM，直接向 CPU 传递同步 RAM 输出。取指请求、响应有效和停读保持沿用原协议。首笔有效响应前，总线上的无效数据不再强制清零。宽度大于 13 位时保留原有的 `0x80002000` 掩码和锁存检查。额外生成了 14 位 RTL 确认保留该检查，未对 14 位配置布线或仿真。
- [AreaDatapath.scala](../src/area/scala/AreaDatapath.scala) 将 SRC2 低 5 位分为两组。第一组用指令位 5 选择前递后的 RS2 或 I 型立即数，与移位量选择表达式相同。第二组用指令位 2 选择 PC 或 S 型立即数。最后用 SRC2_CTRL 的高位选组，仍保留强制清零。该写法依赖 [AreaPipeline.scala](../src/area/scala/AreaPipeline.scala) 的 SRC2_CTRL 编码。

## 实验对比

|组合|CPU LUT / FF / ALU|整机 LUT / FF / ALU|CLS|Fmax MHz|
|---|---:|---:|---:|---:|
|V4.8.21|756 / 172 / 40|1220 / 410 / 84|802|21.532|
|direct，13 位取指直连|739 / 172 / 40|1201 / 409 / 84|784|20.749|
|ready，direct 加前递就绪译码改写|755 / 172 / 40|1210 / 409 / 84|800|20.820|
|low，direct 加低位选源|770 / 172 / 40|1226 / 409 / 84|795|22.340|
|both，direct 加就绪译码和低位选源|757 / 172 / 40|1214 / 409 / 84|793|21.120|
|initOnly，单独初始化寄存器堆|726 / 171 / 40|1186 / 409 / 84|792|21.640|
|init，initOnly 加 direct|731 / 171 / 40|1190 / 408 / 84|801|19.479|
|**initLow，init 再加低位选源**|**723 / 171 / 40**|**1176 / 408 / 84**|**782**|**22.477**|

每组采用相同器件与布局布线选项，各布线一次。所有方案均用 8 块 BSRAM 和 2 个 DSP。组合会改变综合映射和布局，各单项收益不能相加。initOnly 和 initLow 两组完成完整回归，其他组仅作资源比较。实验目录为 `D:/CodexWork/Vex/experiments/v4821_area/`。

## 构建与回归

工具和板型见 [V4.8.20 构建说明](official_v4820.md#构建与回归)。使用 PowerShell 7 从仓库根目录执行以下命令。

```powershell
./build.ps1 -V4822
python -B script/release_v4822/test.py
python -B script/record_area.py V4.8.22=build/v4822_soc
```

默认 `./build.ps1` 构建 V4.8.22，输出到 `build/v4822_soc`。仅生成工程可加 `-GenerateOnly`。使用 `./build.ps1 -V4821` 时会从本地提交 `b5701c0b77e6b19b7ca1417a10790498d582da19` 提取旧版 Scala。回归脚本在缺少匹配的 V4.8.21 RTL 时也需要此提交。
