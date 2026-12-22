# V4.6.1

基于 V4.6 删除整个 Mailbox。基准计时复用 Timer A，CPU 将结果写入数据 RAM 开头预留的 32 字节。程序结束后，USER1 Hold 复位 CPU 并读取 RAM。释放 Hold 后 CPU 从复位入口重新执行。

| 地址 | 内容 |
|---|---|
| 0x2000 | 状态，成功为 0x80000000 |
| 0x2004 | 32 位周期数 |
| 0x2008 | 错误数或错误码 |
| 0x200C～0x201F | 保留 |

运行 `python -B script/jtag_port/host/murax_read_results.py` 读取。脚本主动 Hold，请在程序完成后执行。传入 `--resume` 可重新启动 CPU。

完整构建、CoreMark、Dhrystone、乘移及 USER1 串行读回仿真通过。布线 Fmax 26.272 MHz，27 MHz 约束未满足。尚未上板。资源对比见 [资源报告](../script/release_v46/resources.md)。
