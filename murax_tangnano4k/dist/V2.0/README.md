# Murax Tang Nano 4K V2.0

目标器件 GW1NSR-4C。VexRiscv 两级流水、关闭数据旁路、同步寄存器堆、关闭取指注入级、直接 D-Bus、RV32I 软件乘除法。UART 已从 JTAG 版 SoC 中移除。

## 文件

- MuraxV2.0.gprj、MuraxJtag.v、gw_jtag.v、RAM 初始化文件及 rtl/ 为 Gowin 工程。
- MuraxV2.0.fs 为 FPGA 位流。
- firmware/ 包含 Dhrystone 100 次和 50,000 次的 RV32I 裸机 BIN、ELF、MAP。
- program_fpga_sram.ps1 下载并校验 FPGA 配置 SRAM。
- download_dhrystone.ps1 通过 USER1 写入并回读校验 CPU RAM。
- read_debug.ps1 通过 USER2 读取 PC 和软件邮箱。
- SHA256SUMS.txt 包含交付文件校验值。

## 使用

Windows 需要 Gowin Programmer、Python 3.10 或更新版本以及 USB Debugger 驱动。默认使用本机 Gowin 1.9.11.03 的安装路径。路径不同时可通过脚本参数指定。

在本目录执行

    .\program_fpga_sram.ps1 -CheckOnly
    .\program_fpga_sram.ps1
    .\download_dhrystone.ps1
    .\read_debug.ps1 -Count 3

第二条命令写 FPGA 配置 SRAM 并校验，不写 Flash。第三条命令会暂停 CPU、覆盖运行时 RAM、回读校验并恢复 CPU。默认选择 USB Debugger 通道 0。下载失败时 CPU 可能保持暂停。

可用 -Programmer 指定 programmer_cli.exe。加载和调试脚本可用 -Ftd2xx 指定 ftd2xx.dll。加载其他镜像可用 -Image 指定不超过 8192 字节的裸 BIN，链接地址为 0x80000000。

Dhrystone 完成后，DATA 最高位为自检通过标志，低 30 位为测量周期数。DMIPS 按迭代次数 × 时钟频率 / 周期数 / 1757 计算。固件缩小了数组并采用裸机邮箱输出。

## 工程

用 Gowin IDE 打开 MuraxV2.0.gprj。顶层为 murax_tangnano4k_jtag。RAM 初始化文件与工程文件位于同一目录。

RTL Dhrystone 100 次自检通过，101,321 拍。Gowin 布线资源为 1429 LUT、264 ALU、1012 FF、6 BSRAM。Fmax 为 27.055 MHz，27 MHz 时序余量很小，存在 PR1014 时钟布线警告。V2.0 尚未进行单板运行验证。
