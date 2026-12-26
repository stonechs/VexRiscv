# Murax Tang Nano 4K V4.8.50

V4.8.50 增加固定数据目标路由和可选有符号溢出诊断。默认保留多设备译码，诊断关闭。
整机使用 827 LUT、238 FF、45 ALU、561 CLS、8 BSRAM 和 2 DSP。
全局 Fmax 为 27.023 MHz，27 MHz 下 Setup 和 Hold 均无违规。时序余量很小，尚未上板验证。
CoreMark 单次 RTL 仿真 260113 拍，3.8445 CoreMark/MHz，按 27 MHz 折算 103.80 分。单次仿真未满足正式 10 秒计分要求。
Dhrystone 100 次 38215 拍，1.4893 DMIPS/MHz，按 27 MHz 折算 40.21 DMIPS。
固定目标模式会失去其他设备的访问能力，地址可能别名。JTAG 采样裕量仍需上板验证。

## 使用

```powershell
./program_fpga_sram.ps1 -CheckOnly
./program_fpga_sram.ps1
./download_dhrystone.ps1
./read_debug.ps1 -Count 3
```

编程脚本写入配置 SRAM。脚本默认使用当前用户目录下的 Gowin Education 1.9.11.03。
其他安装位置可用 -Programmer 或 -Ftd2xx 指定。
Gowin 工程为 MuraxV4.8.50.gprj，位流为 MuraxV4.8.50.fs。
工程需要同目录的 MuraxJtag.v_*.bin 初始化文件。
firmware/ 包含 CoreMark 和 Dhrystone 镜像。
SHA256SUMS.txt 包含交付件校验值。
