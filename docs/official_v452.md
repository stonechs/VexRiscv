# V4.5.2

在 V4.5.1 基础上，将乘法高低位选择合并到写回掩码 OR 网络。JTAG、流水级和旁路保持不变。

构建使用 `./build.ps1 -V452`。资源、CPU 层级和时序对比见 [资源报告](../tools/release_v452/resources.md)。单次布线 Fmax 27.064 MHz，Setup WNS +0.088 ns，尚未上板。

CoreMark CRC、APB 和 RV32M 乘法专项仿真通过。
