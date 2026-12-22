# V4.4.3 APB 数据寄存器共享

基于 V4.4.2，将 APB Bridge 的写命令数据寄存器与有效读响应寄存器合并。读事务期间 PWDATA 无有效意义。响应有效信号和响应延迟保持不变。

使用 ./build.ps1 -V443 构建，输出 build/v443_soc。V4.4.2 入口保留。修改由 script/release_v443/patch_apb_shared.py 在生成 RTL 后应用。

| 指标 | V4.4.2 | V4.4.3 |
|---|---:|---:|
| LUT | 1776 | 1819 |
| FF | 745 | 713 |
| ALU | 306 | 306 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |
| Fmax MHz | 24.860 | 26.144 |
| CoreMark 周期 | 269334 | 269334 |

Gowin 1.9.11.03 Education，布局 2、布线 1，27 MHz 约束。V4.4.3 未满足 27 MHz。CoreMark CRC 通过，APB 对比回归 8992 笔事务通过，包含连续读写和等待。尚未上板。单次布局的频率变化需复测确认。

## 后续实验

在 A2 上将 RAM/APB 二选一读回改为掩码 OR，暂记 A5 子项。实验结果见 D:/2026work/Vex/experiments/v442-area-round1/build/a5。未合入。
