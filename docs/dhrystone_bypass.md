# 数据旁路 Dhrystone 对比

2026-12-16，Tang Nano 4K，标称 27 MHz。两版均使用相同的 50,000 次裸机 Dhrystone 镜像和 8 KiB 共享 RAM。

| 项目 | 默认无旁路 | 开启旁路 |
| --- | ---: | ---: |
| 系统周期 | 93,250,025 | 62,300,017 |
| 周期/次 | 1,865.00 | 1,246.00 |
| DMIPS | 8.240 | 12.333 |
| DMIPS/MHz | 0.30518 | 0.45678 |
| LUT | 1,621 | 1,967 |
| ALU | 350 | 352 |
| FF | 1,721 | 1,756 |
| BSRAM | 6 | 6 |
| 布线后系统 Fmax | 43.277 MHz | 36.297 MHz |

旁路版周期减少 33.19%，同频性能提高 49.68%。DMIPS 使用 Dhrystones/s 除以 1757。频率来自板载标称值，未经仪器测量。Fmax 来自 STA。

开启 Execute、Memory、WriteBack 和 WriteBackBuffer 四项旁路，其他 CPU 配置保持默认。Gowin SRAM Program and Verify 成功，JTAG 镜像回读和固件自检通过。未写 Flash。

在项目目录运行 `./script/jtag_port/build.ps1 -Bypass` 生成独立的 `build/jtag_bypass/` 位流。下载至 SRAM 后，按 [dhrystone.md](dhrystone.md) 加载同一镜像。日志见 `build/jtag_bypass/`。
