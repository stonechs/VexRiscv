# Murax V4.5.2

基于 V4.5.1，乘法结果高低 32 位分别掩码后合入写回选择。保留原有三级流水、APB 直连和 JTAG。

使用 `./build.ps1 -V452` 构建。资源及时序见 `resources.md`。PLL 标称 27 MHz，单次布线和板级验证通过。见 `docs/board_v452.md`。

打包使用 `python -B script/release_v452/package.py build/v452_soc <V4.5交付目录> <新目录>`。目标目录须不存在。
