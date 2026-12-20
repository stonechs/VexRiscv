# Murax Tang Nano 4K V2.9.3

三级流水，独立 8 KiB 指令 RAM 和 4 KiB 数据 RAM。支持 RV32I_Zmmul，除法由软件实现。静态分支预测、RAS、Shift 旁路和 Load MEM→EX 快速旁路关闭。保留 ALU 和写回缓冲旁路。移位在 EX/MEM 两拍完成，支持连续独立移位重叠。`cmd.ready` 恢复原始逻辑。


GW1NSR-4C，27 MHz 约束。布线 Fmax 为 27.063 MHz，Setup 裕量 +0.087 ns，余量很小。资源为 1810 LUT、1199 FF、309 ALU。交付件尚未上板验证。

## 使用

```powershell
.\program_fpga_sram.ps1 -CheckOnly
.\program_fpga_sram.ps1
.\download_dhrystone.ps1
.\read_debug.ps1 -Count 3
```

编程脚本写入配置 SRAM。下载脚本通过 USER1 覆盖 RAM，调试脚本通过 USER2 读取邮箱。Gowin 工程为 `MuraxV2.9.3.gprj`，位流为 `MuraxV2.9.3.fs`。`firmware/` 包含 Dhrystone 和 CoreMark 镜像，`SHA256SUMS.txt` 提供文件校验值。

`netlist/murax_jtag_post_pnr.v` 为非加密布线后网表。

CoreMark 使用 RV32I_Zmmul、`-O2 -flto` 和链接松弛，2 KiB 数据集单次迭代。短测未满足官方 10 秒要求。
