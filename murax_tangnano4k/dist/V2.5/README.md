# Murax Tang Nano 4K V2.5

GW1NSR-4C，三级流水。保留 V2.3 的简单 ALU 和写回缓冲旁路，Load 等待写回。关闭静态分支预测和 1 项 RAS。保留目标预计算及 SRC2 优先级 MUX。指令 RAM 为 8 KiB，数据 RAM 为两块 1024×16 原生 SP，共 4 KiB。

## 交付文件

- MuraxV2.5.gprj、MuraxJtag.v、gw_jtag.v、指令 RAM 初始化文件及 rtl/ 为 Gowin 工程。
- MuraxV2.5.fs 为 FPGA 位流。
- firmware/ 包含 Dhrystone 100 次及 50,000 次 BIN、ELF、MAP。
- program_fpga_sram.ps1 写入并校验 FPGA 配置 SRAM。
- download_dhrystone.ps1 通过 USER1 写入并回读校验 RAM。
- read_debug.ps1 通过 USER2 读取 PC 和邮箱。
- SHA256SUMS.txt 为文件校验值。

## 使用

需要 Gowin Programmer、Python 3.10 或更新版本和 USB Debugger 驱动。

    .\program_fpga_sram.ps1 -CheckOnly
    .\program_fpga_sram.ps1
    .\download_dhrystone.ps1
    .\read_debug.ps1 -Count 3

编程只写 FPGA 配置 SRAM。下载固件会暂停 CPU、覆盖 RAM、回读并恢复。下载失败时 CPU 可能保持暂停。写入操作需由用户主动执行。

指令地址为 0x80000000–0x80001FFF，数据地址为 0x80002000–0x80002FFF。固件使用 split4k 链接脚本，BIN 数据从偏移 0x2000 开始。

## 验证

Dhrystone 使用 RV32I、O3、禁内联及链接松弛。全局关闭内建，显式启用 strcpy 和 strcmp 内建；保留字操作字符串回退实现。具体布线结果见项目 docs/official_v25.md。未进行单板验证。

RTL Dhrystone 100 次为 46,420 拍，约 1.2261 DMIPS/MHz。布线 Fmax 27.124 MHz，27 MHz 下 Setup 裕量 0.170 ns。资源为 1695 LUT、309 ALU、1157 FF、8 BSRAM。时序裕量很小。
