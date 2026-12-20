# Murax Tang Nano 4K V4.4

V4.4 在 V4.3.1 基础上约束 CPU ALU 和三类 RAM。JTAG、外设及 CPU LUT、FF、DSP 由布局器自由放置。

- `MuraxV4.4.gprj` 为独立 Gowin 工程，`MuraxV4.4.fs` 为布线位流。
- 使用 Gowin `gw_sh.exe build_gowin.tcl` 可按布局 2、布线 1 重建。
- `rtl/`、`MuraxJtag.v`、初始化文件及 `gw_jtag.v` 为工程输入。
- `firmware/` 包含 CoreMark 和 Dhrystone 镜像。
- `reports/` 包含综合资源和布线时序报告，`netlist/` 包含非加密布线后网表。
- 27 MHz 约束下 Fmax 27.194 MHz，Setup WNS +0.265 ns。CoreMark CRC 通过，269334 周期。尚未上板验证。

使用 Gowin Programmer、Python 3 和 USB Debugger 驱动。以下下载操作会改变板卡状态。

```powershell
./program_fpga_sram.ps1 -CheckOnly
./program_fpga_sram.ps1
./download_coremark.ps1
./download_dhrystone.ps1
./read_debug.ps1
```

使用 `SHA256SUMS.txt` 校验文件。
