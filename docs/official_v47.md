# Murax Tang Nano 4K V4.7

## 主线配置

以 V4.6.2 的 Verilog 为基础，合入三项组合。保持三级流水、14 位跳转目标、32 位数据访问、8 KiB 指令 RAM 与 4 KiB 数据 RAM。超出 16 KiB 的跳转目标仍会回绕。结果区使用 0x2000 至 0x201F。

- Store 先组合低半字，再复用低半字产生高半字。保留 SB、SH、SW 的掩码和写入语义。
- 乘移共用数据通路保留移位量方向换算，用 8 行和 4 列译码形成 32 位因子。
- 比较复用减法借位。有符号且符号位不同时翻转无符号小于结果。

正式输入固定在 src/v47，包含 Gowin 工程、RTL、RAM 初始化、约束和三份既有基准镜像。MuraxJtag.v 的 SHA-256 为 b77dab9c1396c6e6294d3855aa4f25677908f12969805bb0da5fc031253e2a97。文件头的生成器哈希指向原始 Scala 来源，三项修改在生成后的 Verilog 中。旧版 Scala 路径保持原样，重新运行旧生成器不会自动带入三项改动。

## 构建与实测

在仓库根目录运行以下命令。默认使用本机 Gowin Education 1.9.11.03。可设置 GOWIN_SH 指向 gw_sh.exe，测试用 GOWIN_IDE 指向 IDE 目录。测试还使用 OSS CAD Suite、MSYS2 和 RISC-V GCC，可设置 OSS_CAD_SUITE、MSYS_ROOT、RISCV_BIN。只准备工程时使用 -GenerateOnly。

~~~powershell
./build.ps1 -V47
python -B script/release_v47/test.py
python -B script/release_v47/package.py
~~~

构建写到 build/v47_soc。打包写入仓库同级 dist/V4.7，已有目录会拒绝覆盖。交付包可在包目录运行 gw_sh.exe build_gowin.tcl 重新布线。硬件脚本仅在明确需要时手动运行，program_fpga_sram.ps1 写入 FPGA SRAM，download_coremark.ps1 和 download_dhrystone.ps1 写入 CPU RAM，程序结束后 read_results.ps1 会保持 CPU 复位并读取结果。

| 指标 | V4.6.2 | V4.7 |
|---|---:|---:|
| CPU 综合 LUT / FF / ALU | 1103 / 339 / 140 | 1050 / 339 / 140 |
| 整机布线 LUT / FF / ALU | 1643 / 578 / 196 | 1532 / 578 / 196 |
| CLS / BSRAM / DSP | 1121 / 8 / 2 | 1080 / 8 / 2 |
| Fmax MHz | 24.922 | 27.134 |
| Setup 最差裕量 ns | −4.125 | −0.853 |
| Setup 违规端点 | 84 | 4 |
| CoreMark 单次周期 | 269323 | 269323 |
| Dhrystone 100 次周期 | 39616 | 39616 |
| Dhrystone 50000 次周期 | 19850016 | 19850016 |

器件 GW1NSR-LV4CQN48PC6/I5，布局 2，布线 1。主时钟约束 27 MHz。数据 RAM 到指令 RAM 的 36 ns 路径仍有 4 个 Setup 违规，TNS −2.419 ns。Hold 无违规。不得据 Fmax 单独认定时序全部通过。

Verilator 回读 RAM 的两项基准、写入与比较、乘移和移位定向测试通过。Icarus USER1 Hold 后读回结果通过，测试台 GPIO 高位有宽度告警。未上板。实验与后续布局调整统一在仓库同级 experiments 下记录，不改变本版约束。
