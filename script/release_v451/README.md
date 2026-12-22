# Murax V4.5.1

V4.5 基础上仅合入 APB 直接访问，SRC2 保持原 MUX 选择。JTAG 保持原样。APB 上游在访问结束前保持命令，读响应仍寄存。

使用 `./build.ps1 -V451` 构建。资源与时序见 `resources.md`。PLL 标称 27 MHz，布线结果须满足 27 MHz 约束才能用于该频率运行。尚未上板验证。

交付打包使用 `python -B script/release_v451/package.py build/v451_soc <V4.5交付目录> <新目录>`，目标目录须不存在。
