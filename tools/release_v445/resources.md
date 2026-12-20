# V4.4.5 资源和验证

- Gowin 1.9.11.03，布局 2、布线 1。
- 指令 RAM 为单数组整字写推断，映射 4 块 2048×8 SP；数据 RAM 为 2 块 SP16，寄存器堆为 2 块 SDPB。
- 板载 27 MHz 输入经 PLL 输出标称 27 MHz，系统时钟按 27 MHz（37.037 ns）约束。布线 Fmax 27.062 MHz，Setup WNS +0.086 ns。引脚频率未独立测量。
- 全机 1835 LUT、713 FF、272 ALU、8 BSRAM。原 SP16 版为 1949 LUT、710 FF、272 ALU、8 BSRAM，曾在 20.25 MHz 约束下测得 Fmax 23.976 MHz。
- 生成 RTL 通过 2048 字初始化、10000 次整字写、24100 次读及边界保持仿真。CoreMark CRC 通过，269334 周期。
- 27 MHz PLL 位流尚未上板。20.25 MHz PLL 版已通过 CoreMark 和 Dhrystone 下载回读与运行；27 MHz 运行需单独验证。
