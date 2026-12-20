# V4.5.2 单板验证

2026-12-20，Tang Nano 4K，GW1NSR-4C。使用 `dist/V4.5.2/MuraxV4.5.2.fs`，SHA256 为 `62E892C261F4E4CF8F8DFA3BB91705F88A5305C8F31526A30810C4CFC8C5372C`。

Gowin SRAM Program and Verify 返回 Verify success。未写 Flash。系统 PLL 标称 27 MHz，实际引脚频率未独立测量。JTAG 请求频率标称 1 MHz。

| 验证 | 结果 |
|---|---|
| CoreMark USER1 下载回读 | 2238 字全部一致 |
| CoreMark | USER1 数据 `0x80041C15`，CRC 成功，269333 周期 |
| Dhrystone 50000 次 USER1 下载回读 | 2080 字全部一致 |
| Dhrystone | USER1 数据 `0x81399186`，自检成功，20550022 周期 |
| USER2 | 两个程序均返回 STATUS `0x00`，Dhrystone 运行时 PC 在变化 |

CoreMark 为 3.7129/MHz。按 1757 Dhrystones/s 每 DMIPS 换算，Dhrystone 为 1.3848 DMIPS/MHz，标称 27 MHz 下约 37.39 DMIPS。CoreMark 为单轮短测。

下载回读日志位于 `build/v452_board/coremark_load.log` 和 `build/v452_board/dhrystone_load.log`。板卡当前运行 Dhrystone 测试程序。
