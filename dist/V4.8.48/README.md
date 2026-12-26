# Murax Tang Nano 4K V4.8.48

V4.8.48 复用 DSP 高低字选择、移位量和 Store 数据选择逻辑，提前计算 Load 符号位。保留 CSR、RAS、MEM 旁路和地址检查。
整机使用 863 LUT、238 FF、45 ALU、575 CLS、8 BSRAM 和 2 DSP。
全局 Fmax 为 28.843 MHz，27 MHz 下 Setup 和 Hold 均无违规，尚未上板验证。
CoreMark 单次 RTL 仿真 260113 拍，3.8445 CoreMark/MHz，按 27 MHz 折算 103.80 分，按 Fmax 折算 110.89 分。单次仿真未满足正式 10 秒计分要求。
Dhrystone 100 次 38215 拍，1.4893 DMIPS/MHz，按 27 MHz 折算 40.21 DMIPS，按 Fmax 折算 42.96 DMIPS。
JTAG 一级采样仍需上板验证 TCK 速率与采样裕量。

## 使用

```powershell
./program_fpga_sram.ps1 -CheckOnly
./program_fpga_sram.ps1
./download_dhrystone.ps1
./read_debug.ps1 -Count 3
```

编程脚本写入配置 SRAM。脚本默认使用当前用户目录下的 Gowin Education 1.9.11.03。
其他安装位置可用 -Programmer 或 -Ftd2xx 指定。
Gowin 工程为 MuraxV4.8.48.gprj，位流为 MuraxV4.8.48.fs。
工程需要同目录的 MuraxJtag.v_*.bin 初始化文件。
firmware/ 包含 CoreMark 和 Dhrystone 镜像。
SHA256SUMS.txt 包含交付件校验值。
