# Murax Tang Nano 4K V4.4.5

基于 V4.4.4，将 8 KiB 指令 RAM 改为单数组共享读写端口，由高云综合器推断。I RAM 仅支持整字写入，适配当前 USER1 全字下载。本次映射为 4 块 SP8。CPU 和数据 RAM 配置保持不变。

板载 27 MHz 输入经 PLL 得到标称 20.25 MHz，系统时钟按 27 MHz 约束，周期 37.037 ns。引脚频率未独立测量。Flash 不随 SRAM 下载写入。

- `MuraxV4.4.5.gprj` 为 Gowin 工程，`MuraxV4.4.5.fs` 为位流。
- `firmware/` 包含 CoreMark 和 Dhrystone 镜像。
- `reports/` 包含综合和时序报告。

```powershell
./program_fpga_sram.ps1 -CheckOnly
./program_fpga_sram.ps1
./download_coremark.ps1
./download_dhrystone.ps1
./read_debug.ps1
```

下载需要 Gowin Programmer、Python 3 和 USB Debugger 驱动。USER1 的 `0x3000` 为只读邮箱，USER2 返回状态、PC 低 16 位和邮箱序号。
