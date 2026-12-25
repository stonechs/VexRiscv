# V4.8.13 共享取指加法器和压缩流水控制

基于 V4.8.12，合入 field+pc+ctrl。保留 WB 缓冲的 32 位数据与 2 位命中标志，未增加流水停顿。分支对齐调试开关仍默认关闭，要求软件跳转目标按 4 字节对齐。当前 13 位取指配置覆盖 8 KiB 指令 RAM。

|指标|V4.8.12|V4.8.13|变化|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|735 / 208 / 56|726 / 203 / 45|−9 / −5 / −11|
|整机 LUT / FF / ALU|1192 / 446 / 101|1186 / 441 / 89|−6 / −5 / −12|
|整机 CLS|798|790|−8|
|整机 BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax（MHz）|23.402|24.431|+1.029|

CPU 按综合层次 system_cpu 统计，整机按 GW1NSR-LV4CQN48PC6/I5 布线报告统计。Gowin Education 1.9.11.03，布局 2、布线 2。全局 Fmax 低于 27 MHz，最小 setup 裕量 −4.931 ns，未上板。

## 流水线改动

- EX→MEM 将指令 [29:28] 的机器态返回判断存为 1 位，供 mepc 选择和 mstatus 恢复。保留 rd 和访存格式。
- 13 位取指配置下，EX 纠错与 Decode 预测、顺序取指共用一条加法链。保留 JALR 的低位进位和 CSR 重定向优先级。其他位宽沿用原有路径，本轮仅测试 13 位。
- Decode→EX 两路选源控制由各 4 位独热码改为各 2 位编码，EX 恢复选择条件，保持原停顿使能。

## RTL 性能

|项目|周期数|每 MHz 分数|按 24.431 MHz 估算|
|---|---:|---:|---:|
|CoreMark 单次|269323|3.7130 CoreMark/MHz|90.71 CoreMark|
|Dhrystone 2.1 50000 次|19850016|1.4336 DMIPS/MHz|35.03 DMIPS|
|Dhrystone 100 次|39616|短回归|—|

三个周期数均与 V4.8.12 一致。分数按 RTL 仿真周期换算，CoreMark 使用 2 KiB 数据集、单次迭代，仅供内部比较。按 Fmax 估算的吞吐量未经板级测量。

正式版重新完成综合、布线、基准、存储比较、乘移、移位穷举和 JTAG 回归。相同 RTL 的实验版另通过四组随机总线等待逐周期对照、JAL/JALR、分支、定时器 IRQ/MRET 与局部 SAT 检查。未做全核形式证明。

## 构建和记录

仓库内使用定版 Verilog，未同步修改 Scala 生成器。以下命令在 area 仓库根目录运行。旧版本仍可用 ./build.ps1 -V4812 构建。

~~~powershell
./build.ps1 -V4813
python -B script/release_v4813/test.py
python -B script/record_area.py V4.8.13=build/v4813_soc
python -B script/release_v4813/package.py
~~~

独立交付包包含 MuraxV4.8.13.gprj、MuraxV4.8.13.fs、固件、报告和硬件脚本。历版数据见包内 reports/area_performance.csv。
