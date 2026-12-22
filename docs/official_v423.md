# V4.2.3

基于 V4.2.2，GPIO 裁剪到 1 位，保留原 16 位预分频与 Timer A，删除 Timer B。GPIO bit 0 连接 LED。GPIO 其余位不再有配置或输出寄存器，APB 读回高位为零。Timer A 保留原地址及控制方式，Timer B 地址读零、写入无效，IRQ 仅保留 bit 0。

## 验证结果

|版本|CPU LUT/FF/ALU|整机 LUT/FF/ALU|Fmax MHz|27 MHz WNS ns|CoreMark/MHz|
|---|---:|---:|---:|---:|---:|
|V4.2.2|1282/409/176|1925/1179/341|24.500|-3.778|3.7129|
|V4.2.3|1334/409/176|1874/1079/306|24.709|-3.434|3.7129|

CPU 数据取综合层级 XML，整机数据取布线报告。CoreMark CRC 通过，269334 拍。定向回归覆盖预分频、计数、限值、清零、中断及 Timer B 地址。27 MHz 约束尚未满足，未上板。

## GPIO 裁剪与映射

GPIO 综合层级由 5 LUT/64 FF 变为 6 LUT/2 FF。GPIO 单项实验整机 LUT 从 1925 变为 1928。两版生成的 VexRiscv 模块逐字相同，综合映射发生变化。该实验中 CPU 层级 LUT 从 1282 变为 1322，APB Router 从 178 变为 99，指令 RAM 层级从 63 变为 94。层级计数受映射与跨层优化影响。一次综合无法将全局 LUT 差额归因于 GPIO 逻辑。

## 乘移共享实验

实验确实将 RTL 中的 PARTIAL 和 MUL_A 低 32 位合为 DATA。原版 DSP 的 A 端接 EX 的 RS1，带 CLK 和 CE，Gowin 将原乘法输入流水映射进 DSP。共享后 DSP 的 A 端接外部 DATA 寄存器，移位仍需要 32 个外部 FF。原有 DSP 内部寄存器不会计入逻辑 FF，因此 CPU FF 仍为 409，CPU LUT 从 1282 增至 1347。该方案未合入。

## 构建与回归

```powershell
./build.ps1 -V423
./script/release_v423/test_coremark.ps1
./tests/v423/test.ps1 -RtlDirectory build/v423_soc/generated
```

默认构建为 V4.2.3，使用 `-V422` 可重建旧版本。工程和位流在 `build/v423_soc/`。综合及布线使用 Gowin 1.9.11.03 Education。
