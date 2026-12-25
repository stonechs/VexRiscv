# V4.8.33 JTAG 同步桥优化

基于 V4.8.32，移植 GoWinJtagLoader v0.0.6（85a2ccb）的同步桥设计。保留 Vex 的 12 位字地址、8 位 USER2、系统时钟采样、USER1 协议及 RAM 控制器。Vex 的可选调试字段仍采用原有布局。

## 资源与时序

|指标|V4.8.32|V4.8.33|变化|
|---|---:|---:|---:|
|同步桥综合 LUT / FF|102 / 64|101 / 62|−1 / −2|
|RAM 控制器综合 LUT / FF|50 / 18|50 / 18|0 / 0|
|JTAG 合计综合 LUT / FF|152 / 82|151 / 80|−1 / −2|
|整机布线 LUT / FF / ALU|999 / 276 / 43|993 / 274 / 43|−6 / −2 / 0|
|整机 CLS|623|627|+4|
|BSRAM / DSP|8 / 2|8 / 2|0 / 0|
|全局 Fmax MHz|22.925|22.867|−0.058|

整机数值取 Gowin 1.9.11.03 布线报告，JTAG 取综合 XML。保留此方案以减少 JTAG 寄存器并加强等待 ACK 的保护。整机 CLS 增加 4 个，面积收益有限。27 MHz 全局时序仍未满足，setup TNS −301.484 ns，56 个失败端点，hold 违规为 0。未上板验证。

## 修改

- 在同步 Update 下降事件直接提交完整 token，移除独立提交寄存器和 BUSY 寄存器。
- BUSY 覆盖请求、总线等待与错误发布。忙时拒绝整帧，避免 Capture 覆盖待写数据，并报告 OVERFLOW。
- USER1 低 32 位移位和最高位采样分别更新。USER2 只读移位时填零。
- 保留输入两级同步。CPU、定时器和 RAM 控制器源码保持不变。

## 验证

功能回归 12/12 场景组通过，0 失败、0 跳过，约 318 秒。ACK 专项另行运行通过，覆盖 ACK 在丢弃帧期间到达、待写数据保持、地址边界和 USER2 状态。静态检查通过，未采集覆盖率。

CoreMark 为 260113 拍、250881 条退休指令，3.8445 CoreMark/MHz。Dhrystone 100 次为 38215 拍、36213 条退休；50000 次为 19150015 拍、18150013 条退休，1.4860 DMIPS/MHz。基准与 V4.8.32 一致。

## 构建与复现

```powershell
./build.ps1 -V4833
python -B script/release_v4833/test.py
python -B script/record_area.py V4.8.33=build/v4833_soc
```

源码位于 [板级 RTL](../src/v4833/rtl)。实验和回归日志保存在 `D:/CodexWork/Vex/experiments/jtag4833/`。位流 SHA-256 为 `A8EB045083AC7528B24960F4A434FAAEC228F77872B6963B716F114814D6495E`。
