# Murax Tang Nano 4K V4.8.46

V4.8.46 用三张 LUT4 计算纠错地址的低位进位和第 2 位，保留 JALR 低两位进位。
整机使用 958 LUT、267 FF、45 ALU、596 CLS、8 BSRAM 和 2 DSP。
全局 Fmax 为 27.251 MHz，板级时钟为 27 MHz。未上板验证。
CoreMark 单次 RTL 仿真 260113 拍，3.8445 CoreMark/MHz，按 27 MHz 折算 103.80 分，按 Fmax 折算 104.77 分。
Dhrystone 100 次 38215 拍，1.4893 DMIPS/MHz，按 Fmax 折算 40.59 DMIPS。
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
Gowin 工程为 MuraxV4.8.46.gprj，位流为 MuraxV4.8.46.fs。
工程需要同目录的 MuraxJtag.v_*.bin 初始化文件。
firmware/ 包含 CoreMark 和 Dhrystone 镜像。
SHA256SUMS.txt 包含交付件校验值。
