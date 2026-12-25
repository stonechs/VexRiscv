# V4.8.26 旁路选择与定时器资源优化

以 [V4.8.24](official_v4824.md) 的整机布线报告为比较基线，目标为 801 CLS 减少至少 10%，即最多 720 CLS。area 分支保留 [V4.8.25](official_v4825.md) 的定时器读口调整。该调整贡献 20 CLS，本轮继续减少 62 CLS。

## 资源与频率

|指标|V4.8.24|V4.8.25|V4.8.26|相对 V4.8.24|
|---|---:|---:|---:|---:|
|整机 CLS|801|781|719|−10.24%|
|整机 Logic（LUT + ALU）|1293|1269|1151|−10.98%|
|整机 LUT|1209|1185|1102|−8.85%|
|整机 FF|383|383|319|−16.71%|
|整机 ALU|84|84|49|−41.67%|
|BSRAM|8|8|8|0|
|DSP|2|2|5|+3|
|CPU LUT / FF / ALU|790 / 175 / 40|805 / 175 / 40|749 / 143 / 40|−41 / −32 / 0|
|定时器 LUT / FF / ALU|127 / 70 / 32|93 / 70 / 32|63 / 38 / 0|−64 / −32 / −32|
|全局 Fmax MHz|20.601|20.871|21.821|+1.220|

GW1NSR-LV4CQN48PC6/I5，Gowin Education 1.9.11.03，布局和布线选项 2/2。整机取布线报告，CPU 和定时器取综合 XML 子树。CLS 与 Logic 是两种统计口径，不能相加。27 MHz 下有 86 个 setup 违规端点，hold 无违规。尚未上板。

## 实现与取舍

- [AreaDatapath.scala](../src/area/scala/AreaDatapath.scala) 将两个源端口各自的 RF/WB、MEM 选择固定为两级 LUT4。MEM 数据优先，未就绪时仍阻塞。WB 命中标记、寄存器堆上升沿读写、单项 RAS、EX 乘移和流水深度保持不变。
- [AreaAccumulator.scala](../src/area/scala/AreaAccumulator.scala) 封装 Gowin ALU54D。WB 缓冲关闭累加，每拍用 DSP 输出寄存器捕获 32 位写回值。布线后网表中共保留 3 个 ALU54D，原有 MULT36X36 占用另 2 个 DSP。芯片剩余 3 个 DSP 和 2 块 BSRAM。
- [MuraxCompactTimer.scala](../src/area/scala/MuraxCompactTimer.scala) 用两个 DSP 分别实现预分频倒计数和 Timer A 正计数。低 16 位加 0xffff 等价于减一，写入优先于重装。Timer A 的限值比较用 8 组两位相等判断，清零优先于计数。
- [AreaSoC.scala](../src/area/scala/AreaSoC.scala) 单独译码 APB 响应高半字。0xE0000018 读 32 位周期数，0xE0000014 读 Timer A 的 16 位计数。沿用 V4.8.25 的限制，定时器其他寄存器读零，仍支持写配置和中断。依赖原有控制和限值读回的软件需用 V4.8.24。

## 性能与验证

|RTL 仿真|V4.8.24 周期|V4.8.26 周期|每 MHz 分数|
|---|---:|---:|---:|
|CoreMark 单次|260113|260113|3.8445 CoreMark/MHz|
|Dhrystone 100 次|38215|38215|仅短测|
|Dhrystone 50000 次|19150015|19150015|1.4860 DMIPS/MHz|

CoreMark 为 2 KiB 单次迭代，供版本对比。构建和回归在仓库根目录执行。

~~~powershell
./build.ps1 -V4826
python -B script/release_v4826/test.py
~~~

回归包含 JTAG 读写及地址边界、乘移及穷举移位、存储和比较、旁路、异常返回、定时器和 APB。旁路与 V4.8.24 逐拍对照，961 拍、683 条退休，MEM 与 WB 同时命中 46 次。定时器独立对照覆盖一整个 65536 拍预分频周期、5000 拍随机访问和中断清除。CPU 交替读取周期数、Timer A、GPIO 和未映射设备，验证高半字不会残留。
