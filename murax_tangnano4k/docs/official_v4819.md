# V4.8.19 乘法和移位移至 EX

本版用额外 45 个 CPU LUT 消除 CoreMark 中的 8181 拍乘移数据等待。固件、计时窗口、指令数与 V4.8.18 一致。CoreMark/MHz 提高 3.13%，DMIPS/MHz 提高 0.51%。若希望减少 LUT 和 CLS，可继续使用 V4.8.18。

|RTL 仿真|V4.8.18 周期|V4.8.19 周期|V4.8.19 退休指令|V4.8.19 分数|
|---|---:|---:|---:|---:|
|CoreMark 单次|269323|261142|250881|3.8293 CoreMark/MHz|
|Dhrystone 100 次|39616|39416|36213|短回归|
|Dhrystone 50000 次|19850016|19750016|18150013|1.4409 DMIPS/MHz|

CoreMark 的 IPC 从 0.931525 提升至 0.960707。空洞从 18442 拍降至 10261 拍。基线 MUL、SRLI、SLLI 分别有 2988、3173、2020 拍数据等待。新版本计时窗口的乘移冒险信号计数为零。CoreMark 单轮仿真用于版本比较，未达到官方 10 秒运行要求。

|Gowin 指标|V4.8.18|V4.8.19|变化|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|715 / 172 / 40|760 / 172 / 40|+45 / 0 / 0|
|整机 LUT / FF / ALU|1173 / 410 / 84|1224 / 410 / 84|+51 / 0 / 0|
|整机 CLS|775|797|+22|
|BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax (MHz)|22.474|22.637|+0.163|

Gowin Education 1.9.11.03，GW1NSR-LV4CQN48PC6/I5，布局布线选项 2/2。CPU 统计包含 system_cpu 下的 ex_mul_shift 子模块。整机资源取布线报告。27 MHz 下 sys_clk 有 58 个 setup 违规端点，hold 违规为零。未上板。

## 实现

[ExMulShift.scala](../script/release_v4819/spinal/src/main/scala/ExMulShift.scala) 在 EX 完成 33×33 有符号乘法和高低字选择。共享移位沿用 V4.8.18 的移位因子译码，右移零位取低字。结果与普通整数运算共用 EX→MEM 的 32 位寄存器。MEM 停顿时数据与可旁路标志一起保持。下一条指令从现有 MEM→EX 通路取数，Load 仍需等响应。

删除了原先分别保存两个 33 位输入的寄存器和 MEM 乘积选择逻辑。两版布线网表中 MULT36X36 的 AREG、BREG 从 1 变为 0，PIPE_REG 和 OUT0_REG 均为 0。原输入寄存器占用 DSP 内部寄存器，因此通用 FF 数没有减少。另一种三路掩码选择实现使用 757 CPU LUT、1214 整机 LUT、799 CLS，Fmax 21.861 MHz。正式版使用两层选择，CLS 更少，频率更高。

## 复现与验证

用 SpinalHDL 1.13.0 生成乘移单元，由 [集成脚本](../script/release_v4819/integrate.py) 接入固定的 V4.8.18 CPU。其余 SoC 使用版本 RTL。重新生成需要 Java 17、sbt 1.6.0 launcher 和 Python，可通过 -Java 和 -Launcher 指定路径。构建可直接使用已提交的 RTL。

~~~powershell
./script/release_v4819/regenerate.ps1
./build.ps1 -V4819
python -B script/release_v4819/test.py
python -B script/record_area.py V4.8.19=build/v4819_soc
python -B script/release_v4819/package.py
~~~

回归覆盖原版固件、存储与比较、乘移定向、移位穷举、JTAG 回读及旁路冒烟。两版的停顿位置不同，冒烟按执行顺序比较退休 PC、指令、寄存器写回和存储事件。计入结束状态写出同拍的退休指令，共 665 条退休记录和 5 次存储。旧版输出的 664 是该拍计数器递增前的值。
