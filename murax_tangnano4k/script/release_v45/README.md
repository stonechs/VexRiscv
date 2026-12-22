# V4.5

V4.5 为 V4.4.5 的 27 MHz PLL 版本，CPU、RAM 和外设逻辑保持一致。板级 SRAM 校验、USER1 回读、CoreMark CRC 和 Dhrystone 50000 次均通过。物理时钟频率未独立测量。

使用 `./build.ps1 -V45` 构建。沿用 `script/release_v445/package.py` 打包原始交付目录，再用 `python script/release_v45/package.py <原目录> <新目录>` 生成 V4.5 命名的交付件。目标目录必须不存在。