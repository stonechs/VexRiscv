# V4.8.34 JTAG 一级采样

## 变更
- 将 TCK、TDI、Capture/Shift、Update、USER1、USER2 的系统时钟采样由两级改为一级。
- 保留 TCK 历史寄存器用于边沿检测，CPU 与 RAM 控制器保持原样。

## 修复
- 无独立功能修复。

## 资源与时序

|指标|V4.8.33|V4.8.34|变化|
|---|---:|---:|---:|
|JTAG 综合 LUT / FF|151 / 80|151 / 74|0 / −6|
|整机布线 LUT / FF / ALU|993 / 274 / 43|993 / 268 / 43|0 / −6 / 0|
|CLS|627|628|+1|
|BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax MHz|22.867|21.939|−0.928|

Gowin 1.9.11.03 完成综合、布局布线和位流生成。27 MHz 全局约束未满足，Setup TNS −376.237 ns，54 个失败端点，Hold 违规 0。

## 验证与已知问题

正式 RTL 回归已通过，用时 332.68 秒。单拍输入与边沿专项 15/15 项通过。CoreMark 260113 拍，3.8445 CoreMark/MHz。Dhrystone 100 次为 38215 拍，50000 次为 19150015 拍，1.4860 DMIPS/MHz。CPU RTL 与 V4.8.33 一致。

一级采样降低亚稳态隔离能力。RTL 仿真和静态时序分析无法证明异步采样可靠性，尚需上板验证 TCK 速率及采样裕量。

## 构建与交付

```powershell
./build.ps1 -V4834
python -B script/release_v4834/test.py
python -B script/release_v4834/package.py
```

交付件位于 [dist/V4.8.34](../dist/V4.8.34/README.md)。打包脚本拒绝覆盖已有目录，可用 `--output` 指定新目录。位流 SHA-256 为 `331A572E436BDC2A2B246B6725C1AE38470F2BB0CCBD1BE9C2068B22735CDCB0`。
