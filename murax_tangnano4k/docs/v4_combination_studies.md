# V4 优化组合实验

## 配置

基于实验提交 `a1aade5`，V4 基线标签仍指向 `4706f43`。后四项启用加减与比较共享进位、分支条件合并、Loader 地址局部化、PC 加法复用。全开再加入 RS1/RS2 独热掩码 OR。保持原有流水级、27 MHz 约束和 CoreMark 固件配置。

## 布线与性能

| 方案 | LUT | FF | ALU | BSRAM / DSP | Fmax MHz | Setup WNS ns | CoreMark/MHz | 周期 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| V4 同树基线 | 2046 | 1211 | 370 | 8 / 2 | 23.334 | −5.818 | 3.7129 | 269334 |
| 后四项 | 2005 | 1181 | 341 | 8 / 2 | 24.128 | −4.408 | 3.7129 | 269334 |
| 五项全开 | 1998 | 1181 | 341 | 8 / 2 | 23.220 | −6.029 | 3.7129 | 269334 |

后四项比基线少 41 LUT、30 FF、29 ALU，Fmax 增加 0.794 MHz。加入独热旁路再少 7 LUT，Fmax 降低 0.908 MHz。优先采用后四项，仍未满足 27 MHz 约束。各单项资源变化不能直接相加，综合映射和布局会相互影响。

Fmax 根据布线 Setup WNS 换算，公式为 1000 / (1000 / 27 − WNS_ns)。两组 CoreMark CRC、分支比较、PC 选择、指令 RAM 端口及加载保持/JTAG 回归通过。未上板。

## 复现

`./script/experiment_v4/build.ps1 -Study four -CoreMark`

`./script/experiment_v4/build.ps1 -Study all -CoreMark`

构建共用工作树内的 `build/v31_soc`。本次日志和报告保存在 `build/studies/four` 与 `build/studies/all`。
