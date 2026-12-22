# V4 PC 加法复用与共享进位组合

仅启用 PC 加法复用和加减与比较共享进位。分支条件合并、Loader 局部化、独热旁路保持关闭。

| 方案 | LUT | FF | ALU | Fmax MHz | CoreMark/MHz |
|---|---:|---:|---:|---:|---:|
| V4 基线 | 2046 | 1211 | 370 | 23.334 | 3.7129 |
| 仅 PC 加法复用 | 1980 | 1181 | 340 | 21.436 | 3.7129 |
| PC 加法复用 + 共享进位 | 1971 | 1181 | 341 | 23.670 | 3.7129 |
| 后四项组合 | 2005 | 1181 | 341 | 24.128 | 3.7129 |

组合布线 Setup WNS −5.210 ns，BSRAM / DSP 为 8 / 2。CoreMark CRC 通过，269334 拍。分支比较 40016 组、PC 优先级 10000 组通过。未上板。

相对仅 PC 复用，减少 9 LUT，Fmax 增加 2.234 MHz。相对基线减少 75 LUT、30 FF、29 ALU。尚未满足 27 MHz 约束。

复现

`./script/experiment_v4/build.ps1 -Study pcaddcarry -CoreMark`

报告保存在 `build/studies/pcaddcarry`。Fmax 按 27 MHz 约束下的 Setup WNS 换算。
