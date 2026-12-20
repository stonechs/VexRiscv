# Murax Tang Nano 4K V4.4.2

基于 V4.4.1 的地址掩码优化版本。RAM 和外设忽略未参与译码的地址位，软件应使用规范地址。

- MuraxV4.4.2.gprj 为 Gowin 工程，MuraxV4.4.2.fs 为布线位流。
- 使用 Gowin gw_sh.exe build_gowin.tcl 重建，布局 2、布线 1。
- firmware/ 包含 CoreMark 和 Dhrystone 镜像。
- reports/ 包含资源及时序报告。工具 Fmax 为 24.860 MHz，未满足 27 MHz 约束。
- 尚未进行单板验证，下载会改变板卡状态。

```powershell
./program_fpga_sram.ps1 -CheckOnly
./program_fpga_sram.ps1
./download_coremark.ps1
./download_dhrystone.ps1
./read_debug.ps1
```

下载脚本需要 Gowin Programmer、Python 3 和 USB Debugger 驱动。USER1 的 0x3000 为只读调试 Mailbox 窗口，USER2 返回状态、PC 低 16 位和 Mailbox 序号。两次读取可能跨越一次更新。

CPU 地址为程序 RAM 0x00000000、数据 RAM 0x00002000、Mailbox 0xD0000000、Timer 0xE0000000、GPIO 0xF0000000。外设使用对齐的 32 位访问。旧固件需要重新链接。

使用 SHA256SUMS.txt 校验交付文件。
