# Murax Tang Nano 4K V2.2

目标器件 GW1NSR-4C。采用三级流水、独立 I/D RAM、完整数据旁路、单项 RAS、静态分支预测及取指时序优化。JTAG 版移除 UART。

## 文件

- MuraxV2.2.gprj、MuraxJtag.v、gw_jtag.v、8 个 RAM 初始化文件和 rtl/ 为 Gowin 工程。
- MuraxV2.2.fs 为 FPGA 位流。
- firmware/ 包含 Dhrystone 100 次和 50,000 次的 BIN、ELF、MAP。使用 RV32I、O3、禁内联、字符串字操作及链接松弛。
- program_fpga_sram.ps1 下载并校验 FPGA 配置 SRAM。
- download_dhrystone.ps1 通过 USER1 写入并回读校验 CPU RAM。
- read_debug.ps1 通过 USER2 读取 PC 和软件邮箱。
- SHA256SUMS.txt 包含交付文件校验值。

## 使用

Windows 需要 Gowin Programmer、Python 3.10 或更新版本以及 USB Debugger 驱动。

在本目录执行

    .\program_fpga_sram.ps1 -CheckOnly
    .\program_fpga_sram.ps1
    .\download_dhrystone.ps1
    .\read_debug.ps1 -Count 3

第二条命令写 FPGA 配置 SRAM 并校验，不写 Flash。第三条命令暂停 CPU、覆盖运行时 RAM、回读校验并恢复 CPU。下载失败时 CPU 可能保持暂停。默认使用 USB Debugger 通道 0。

可用 -Programmer 指定 programmer_cli.exe。加载和调试脚本可用 -Ftd2xx 指定 ftd2xx.dll。加载其他镜像可用 -Image 指定不超过 8192 字节的裸 BIN，链接地址为 0x80000000。加载时指令 RAM 和数据 RAM 同步写入。

Dhrystone 完成后，DATA 最高位为自检通过标志，低 30 位为测量周期数。DMIPS 按迭代次数 × 时钟频率 / 周期数 / 1757 计算。

## 工程与验证

用 Gowin IDE 打开 MuraxV2.2.gprj。顶层为 murax_tangnano4k_jtag，RAM 初始化文件与工程文件位于同一目录。

RTL Dhrystone 100 次仿真为 50,919 拍，约 1.1178 DMIPS/MHz。Gowin 布线 Fmax 为 25.361 MHz，27 MHz 约束的 setup slack 为 −2.393 ns，尚未满足时序。V2.2 尚未进行单板验证。
