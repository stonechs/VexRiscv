# Murax Tang Nano 4K V4.8.41

V4.8.41 复用加法器高位输入，合并 RS1 旁路与清零。Dhrystone 默认测试 100 次。
全局 Fmax 为 24.925 MHz，未满足板级 PLL 的 27 MHz 时序要求。
CoreMark 单次 RTL 仿真 260113 拍，3.8445 CoreMark/MHz，按 Fmax 折算 95.82 分。
JTAG 一级采样降低亚稳态隔离能力，尚需上板验证 TCK 速率与采样裕量。

## 使用

```powershell
./program_fpga_sram.ps1 -CheckOnly
./program_fpga_sram.ps1
./download_dhrystone.ps1
./read_debug.ps1 -Count 3
```

编程脚本写入配置 SRAM。脚本默认使用当前用户目录下的 Gowin Education 1.9.11.03。
其他安装位置可用 -Programmer 或 -Ftd2xx 指定。
Gowin 工程为 MuraxV4.8.41.gprj，位流为 MuraxV4.8.41.fs。
工程需要同目录的 MuraxJtag.v_*.bin 初始化文件。
firmware/ 包含 CoreMark 和 Dhrystone 镜像。
SHA256SUMS.txt 包含交付件校验值。
