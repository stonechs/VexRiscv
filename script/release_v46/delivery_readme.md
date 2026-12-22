# Murax V4.6.1

Mailbox 已裁剪。基准测试使用 Timer A 计时，将结果写入数据 RAM 的 `0x2000～0x201F`。布线 Fmax 为 26.272 MHz，27 MHz 约束未满足。尚未上板。

## 使用

1. 使用 `program_fpga_sram.ps1` 加载位流，或使用高云工具加载 `MuraxV4.6.1.fs`。
2. 使用 `download_coremark.ps1` 或 `download_dhrystone.ps1` 下载程序。
3. 等待程序结束后运行 `./read_results.ps1`。读取会保持 CPU 复位，传入 `-Resume` 可重新启动。

结果位于 `0x2000` 状态、`0x2004` 周期数、`0x2008` 错误数或错误码。成功状态为 `0x80000000`。请在程序结束后读取。

资源与时序见 `reports/resources.md`。交付文件校验值见 `SHA256SUMS.txt`。
