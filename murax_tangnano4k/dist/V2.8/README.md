# Murax Tang Nano 4K V2.8

三级流水，独立 8 KiB 指令 RAM 和 4 KiB 数据 RAM。支持 RV32I_Zmmul，硬件除法由软件实现。保留 ALU 和写回缓冲旁路，Load 格式化结果直连 RS1、RS2 末级选择。移位在 EX 和 MEM 连续执行，先按高两位粗移 0/8/16/24 位，再按低三位细移 0～7 位。Shift 结果旁路关闭。

GW1NSR-4C 在 27 MHz 约束下布线 Fmax 为 23.308 MHz，未满足 27 MHz。CoreMark 单次 RTL 仿真为 3.1042 CoreMark/MHz，CRC 通过。尚未进行单板验证。

## 文件

- `MuraxV2.8.gprj`、`MuraxJtag.v`、RAM 初始化文件、`rtl/` 和 `gw_jtag.v` 为 Gowin 工程。
- `MuraxV2.8.fs` 为 FPGA 位流。
- `firmware/` 包含 Dhrystone 100 次、50000 次及 CoreMark 的 BIN、ELF。Dhrystone 附 MAP。
- `program_fpga_sram.ps1` 写入并校验配置 SRAM。`download_dhrystone.ps1` 通过 USER1 加载 RAM。`read_debug.ps1` 通过 USER2 读取状态。
- `SHA256SUMS.txt` 为文件校验值。

## 使用

```powershell
.\program_fpga_sram.ps1 -CheckOnly
.\program_fpga_sram.ps1
.\download_dhrystone.ps1
.\read_debug.ps1 -Count 3
```

需要 Gowin Programmer、Python 和 USB Debugger 驱动。编程操作写配置 SRAM。固件下载会暂停 CPU 并覆盖 RAM，回读成功后恢复。指令地址从 `0x80000000` 开始，数据地址从 `0x80002000` 开始。

## 编译说明

Dhrystone 使用 RV32I_Zmmul、O3、禁内联、链接松弛及字符串字操作。CoreMark 使用 RV32I_Zmmul、O2、LTO 和链接松弛，2K 数据集单次迭代。CoreMark 短测未满足官方 10 秒运行要求。
