# V4.5.2

在 V4.5.1 基础上，将乘法高低位选择合并到写回掩码 OR 网络。JTAG、流水级和旁路保持不变。

构建使用 `./build.ps1 -V452`。资源、CPU 层级和时序对比见 [资源报告](../script/release_v452/resources.md)。单次布线 Fmax 27.064 MHz，Setup WNS +0.088 ns。

CoreMark CRC、APB 和 RV32M 乘法专项仿真通过。

2026-12-20 在 GW1NSR-4C 上通过 SRAM 校验、USER1 固件回读、USER2 状态和 CoreMark、Dhrystone 运行验证。未写 Flash。详见 [板测记录](board_v452.md)。
