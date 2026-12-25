# V4.8.44 共享取指加法器提频

基于 V4.8.42 的共享加法结构，减少 V4.8.43 并行地址计算的资源开销。未改变流水级、旁路协议、单项 RAS 和 27 MHz 板级 PLL。无独立功能修复，尚未上板。

## 改动

- [AreaFetch.scala](../src/area/scala/AreaFetch.scala) 将异常地址与 RAS 共用基址选择。异常有效时屏蔽偏移和 EX 纠错，复用加法器。
- [AreaDatapath.scala](../src/area/scala/AreaDatapath.scala) 并行生成 Load 字节符号扩展控制，提前准备低五位非 RS2 操作数，将选择和清零合并至末级 LUT。
- Gowin 布局选项 2，布线选项 1。保留原 SDC。

## 资源与时序

|指标|V4.8.42|V4.8.43|V4.8.44|
|---|---:|---:|---:|
|CPU LUT / FF / ALU|580 / 137 / 45|613 / 137 / 56|599 / 137 / 45|
|整机 LUT / FF / ALU|947 / 267 / 50|981 / 267 / 60|963 / 267 / 50|
|CLS|605|620|605|
|BSRAM / DSP|8 / 2|8 / 2|8 / 2|
|全局 Fmax MHz|25.088|27.766|27.820|

CPU 取综合报告 system_cpu 子树，整机取布线报告。相对 V4.8.42，全局 Fmax 提升 10.89%，整机增加 16 LUT。相对 V4.8.43，减少 18 LUT、10 ALU、15 CLS。

相同候选 RTL 在布局 2、布线 2 下为 26.637 MHz，布局 0、布线 2 下为 27.195 MHz。27.820 MHz 使用布局 2、布线 1。全局时钟满足 27 MHz，原 SDC 的 34.5 ns RAM 定向约束仍有 42 个 Setup 违规端点，最差余量 −1.445 ns，Hold 违规为 0。该路径从数据 RAM DO[2] 到指令 RAM AD[13]。未放宽约束。

## 性能与验证

CoreMark 单次仿真 260113 拍、退休 250881 条，3.8445/MHz。按全局 Fmax 折算 106.95 分，按 27 MHz 折算 103.80 分。2 KiB 单次测试未达到正式 10 秒计分要求。

Dhrystone 100 次 38215 拍、退休 36213 条，1.4893 DMIPS/MHz。按 Fmax 折算 41.43 DMIPS。两项周期及退休数均与 V4.8.42 一致。

正式回归通过，覆盖分支比较、跳转异常优先级、取指偏移、PC 进位、RAS、乘移、Load 旁路、JTAG、定时器、APB 和旁路退休轨迹。新增 17408 项 Load 和普通写回检查通过。未采集代码覆盖率。额外模型检查见 experiments/area4844_regression，模型结果不构成 RTL 等价证明。

## 复建

```powershell
./build.ps1 -V4844
python -B script/release_v4844/test.py
python -B script/record_area.py V4.8.44=build/v4844_soc
python -B script/release_v4844/package.py
```

打包目录已存在时用 --output 指定新目录。[交付件](../dist/V4.8.44/README.md) · [历版对比](area_performance.md) · [实验记录](../../experiments/timing42alt/README.md)
