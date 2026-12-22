# V4.6.1

裁剪 Mailbox，基准计时复用 Timer A，结果写入数据 RAM 的 0x2000～0x201F。使用 ./build.ps1 -V461 构建，运行 script/release_v46/test_benchmarks.ps1、test_mulshift.ps1 和 test_results_jtag.ps1 回归。

程序结束后使用 python -B script/jtag_port/host/murax_read_results.py 读取。该脚本会保持 CPU 复位，传入 --resume 可重新启动。布线 Fmax 26.272 MHz，27 MHz 约束未满足。尚未上板。
