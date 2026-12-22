# Murax Dhrystone 单板测试

2026-12-16，Tang Nano 4K / GW1NSR-4C，Murax 默认 VexRiscv，8 KiB 共享 RAM。

## 配置与结果

JTAG 位流构建脚本设置 Gowin `-bit_security 0`，生成的 `device.cfg` 中为 `security_bit_enable = false`。重新生成位流后，Gowin SRAM Program and Verify 返回 `Verify success`。未写 Flash。

| 项目 | 实测或计算值 |
| --- | --- |
| Dhrystone 版本 | 2.1，裸机适配 |
| 循环次数 | 50,000 |
| 系统周期 | 93,250,025 |
| 每次循环 | 1,865.0005 周期 |
| 标称时钟 | 27 MHz |
| 运行时间 | 3.4537 秒，按标称时钟换算 |
| Dhrystones/s | 14,477.21 |
| DMIPS | 8.2397 |
| DMIPS/MHz | 0.30518 |

周期由 APB 邮箱 `0xF0030008` 的 32 位系统时钟计数器读取。完成后程序自检，将通过标志和周期写到 `0xF0030000`。单板 USER2 返回 `DATA=0x858EE1E9`，最高位为通过标志，低 30 位为周期数。DMIPS 使用 Dhrystones/s 除以 1757。27 MHz 为板载标称频率，未用仪器测量。

JTAG 位流布线后 STA 的系统时钟 Fmax 为 43.277 MHz。该值为时序分析结果，实际测试仍运行于标称 27 MHz。

## RAM 与编译

将原版整数数组 `Arr_1_Glob[50]` 和 `Arr_2_Glob[50][50]` 缩至 `[39]` 和 `[29][10]`，保留测试使用的下标。字符串仍使用 31 字节，保留 Dhrystone 的 30 字符内容和结尾零。数组尺寸与输出方式已修改，结果为本裸机配置的 Dhrystone 测量。

GCC 15.2.0，RV32I / ILP32，`-O2 -fno-inline -fno-builtin`。50000 次版本的 text 为 2383 字节，BSS 为 1496 字节，链接脚本至少预留 1 KiB 栈。链接器报告 RWX LOAD 段，符合本设计共享可读写执行 RAM 的布局。

## 复现

在 `murax_tangnano4k` 目录运行。首先用 SRAM Program and Verify 下载 JTAG 版本位流，随后加载程序。加载会覆盖当前 Murax RAM。

```powershell
./script/jtag_port/build.ps1
./tests/dhrystone/build.ps1
python ./script/jtag_port/host/murax_jtag_load.py ./build/dhrystone/run-50000/dhrystone.bin
Start-Sleep -Seconds 8
python ./script/jtag_port/host/murax_jtag_debug.py --count 3
```

本次 596 个 32 位字 JTAG 回读一致。日志位于 `build/jtag/board_security_verify.log` 和 `build/dhrystone/run-50000/`。另以 1000、5000 次运行核对周期随迭代次数增长。JTAG 联合仿真和两项主机单测通过。周期计数器未做独立仿真断言，已通过单板运行验证读数。
