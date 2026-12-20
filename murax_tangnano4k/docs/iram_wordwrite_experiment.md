# I RAM 整字写实验

基线 67f40e0（V4.4.5 单数组推断），实验分支 exp/iram-wordwrite-20261220。

删除 I RAM 的 loaderMask 接口，使用无掩码的 readWriteSync。CPU 取指和 USER1 下载均为完整 32 位字。数据 RAM 保持字节写。

| 指标 | 基线字节掩码 | 整字写 |
|---|---:|---:|
| 指令 RAM | 4 × SP8 | 4 × SP8 |
| LUT | 1835 | 1835 |
| FF | 713 | 713 |
| ALU | 272 | 272 |
| BSRAM | 8 | 8 |
| Fmax | 24.154 MHz | 24.154 MHz |
| CoreMark | 269334 拍 | 269334 拍 |

Gowin 1.9.11.03 Education，布局 2、布线 1，系统约束 49.382 ns。整字写 RTL、综合、布线成功。生成 RTL 通过 2048 字初始化、10000 次整字写、24100 次读及保持测试。Verilator CoreMark CRC 通过。CoreMark 测试平台须按生成的单数组 ram 加载镜像，旧的四字节数组层次路径不适用。

本次没有减少 BSRAM、LUT 或改善 Fmax。未上板，未验证 JTAG 物理读写。按版本决策将整字写合入 V4.4.5。
