# V4.5.1

在 V4.5 上仅合入 APB 直接访问。SRC2 恢复 V4.5 的 MUX 选择，JTAG 保持不变。构建使用 `./build.ps1 -V451`。

CoreMark CRC 和 APB 定向仿真通过。公共约束布线 1796 LUT、705 FF、272 ALU、8 BSRAM，Fmax 26.152 MHz，Setup WNS −1.201 ns。**27 MHz 时序未满足，尚未上板。**

详细对比见 [资源报告](../script/release_v451/resources.md)。交付打包见 `script/release_v451/README.md`。
