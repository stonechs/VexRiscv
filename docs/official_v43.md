# V4.3

基于 V4.2.3，将 APB Router 的 PRDATA 选择改为原选择信号加掩码 OR。沿用寄存的 selIndex，将 GPIO、Timer A、Mailbox 的读数据分别掩码后按位 OR。PREADY、PSLVERROR 和原默认选择行为保持不变。CPU 和外设功能配置保持不变。

## 实测

|版本|CPU LUT/FF/ALU|整机 LUT/FF/ALU|Fmax MHz|27 MHz WNS ns|CoreMark/MHz|
|---|---:|---:|---:|---:|---:|
|V4.2.3|1334/409/176|1874/1079/306|24.709|-3.434|3.7129|
|V4.3|1332/409/176|1876/1079/306|27.028|+0.039|3.7129|

CPU 使用综合层级 XML，整机使用布线报告。Router 两版均为 80 LUT、2 FF。每版单次布局布线，频率变化包含布局影响；27 MHz 的建立时间裕量仅 0.039 ns。

APB 定向仿真 20000 拍通过，覆盖 8 种 PSEL 编码及随机数据，比较全部输出。CoreMark CRC 通过，269334 拍。未上板。

## 复现

```powershell
./build.ps1 -V423 -GenerateOnly
./build.ps1 -V43
./tests/v43_apb/test.ps1
./script/release_v43/test_coremark.ps1
```

默认构建为 V4.3。工程、位流和非加密布线网表位于 `build/v43_soc/`。构建在生成 RTL 后通过 `script/release_v43/patch_apb_prdata.py` 修改 Router 的 PRDATA 逻辑。Gowin 版本为 1.9.11.03 Education。
