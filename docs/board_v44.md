# V4.4 单板验证

2026-12-19，GW1NSR-4C Tang Nano 4K。使用 V4.4 交付位流写配置 SRAM，未写 Flash。Gowin Programmer 返回 SRAM Program and Verify、Verify success。

## USER1 与 USER2

- USER1 在指令区 0x1FF0 写入 11223344、55667788、99AABBCC、DDEEFF00，连续三次读回一致。数据区 0x2FF0 写入 00000000、FFFFFFFF、01234567、89ABCDEF，同样三次一致。
- 测试前两次备份一致，测试后恢复并回读通过。CPU 暂停时 USER2 STATUS=0x10，恢复后 20 次 STATUS=0x00，PC 为 0x80000018 或 0x8000001C。
- 本次定向测试未复现 V4.3.1 的指令区字节回读异常。

## CoreMark

USER1 下载 8952 字节，2238 字逐字回读通过，CPU 恢复运行。USER2 连续 10 次返回 STATUS=0x00、PC=0x8000002C、DATA=0x80041C16、SEQ=1。CRC 成功标志为 10，计时为 269334 周期，与 RTL 仿真一致，折算 3.7129 CoreMark/MHz。

系统时钟使用板载 27 MHz 输入，未独立测量引脚频率。TCK 请求标称 1 MHz，实际频率未测量。此处为单轮短测试，不满足 CoreMark 官方长时测试要求。

日志位于 `build/v44_board/`，包括 `sram-program.log`、`user1-directed.log`、`coremark-load.log` 和 `coremark-user2.log`。板卡当前运行 CoreMark 完成后的等待循环。未进行全 RAM 长时间压力测试。
