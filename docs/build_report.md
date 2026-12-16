# Murax Tang Nano 4K 构建记录

日期：2026-12-16  
设计：Murax 默认 VexRiscv CPU 插件，8 KiB 片上 RAM，27 MHz 时钟，预载 Murax LED/UART 演示固件  
目标：Sipeed Tang Nano 4K，GW1NSR-LV4CQN48PC6/I5  

## 构建结果

- SBT 1.6.0、Java 17、Scala 2.12.18、SpinalHDL 1.13.0：RTL 生成成功。
- Gowin EDA V1.9.11.03 Education：综合、布局布线、时序分析和 `.fs` 位流生成成功。
- LUT 1,391，ALU 310，FF 1,308，CLS 1,431/2,304，BSRAM 6/10。
- STA 约束 27 MHz，报告实际 Fmax 39.174 MHz；Setup 和 Hold 违例端点均为 0。
- 位流：`build/impl/pnr/murax_tangnano4k.fs`，1,773,017 字节。

## 处理事项和警告

- SpinalHDL 为 Murax RAM 初始化数据生成四个独立 `.bin` 文件。构建脚本将它们复制到 Gowin 的工作目录，供 `$readmemb` 在综合时读入；否则 CPU 会启动在未初始化 RAM 上。
- SpinalHDL 的调试代码含有被 `` `ifndef SYNTHESIS `` 包围的 `$urandom` 仿真初始化。构建脚本在生成 RTL 顶部定义 `SYNTHESIS`，让 Gowin 忽略这些非综合代码。顶层将 JTAG 输入固定为低，因此 Gowin 也移除了未使用的调试逻辑。
- PnR 保留警告 PR1014：`clk27M_d` 使用通用时钟布线资源，可能增加延迟或偏斜。尽管 STA 报告在 27 MHz 下没有 setup/hold 违例，仍应在后续板级运行中观察启动稳定性；必要时改用 Gowin 全局时钟缓冲或 PLL 时钟。
- SpinalHDL 提示该默认 VexRiscv 配置未启用软件 ebreak 和非法指令捕获。这是上游 Murax 默认配置，本次未修改。

## 板级验证边界

初始构建仅完成综合和位流生成。板级约束沿用 Tang Nano 4K 项目引脚记录，时钟 45、按键复位 15、UART TX/RX 44/46、LED 10。JTAG 不接出。

## 2026-12-16 点灯下载

- 扫描识别到一颗 GW1NSR-4C。原演示位流的 SRAM Program and Verify 报 `Verify Failed`，随后 SRAM Program 返回成功。
- 使用相同 Murax RTL 和独立 GPIO 闪烁固件重新生成位流，综合、布线及位流生成成功。通过 SRAM Program 下载成功，未写 Flash。
- 当前板卡留在 `build/led_test/impl/pnr/led_test.fs` 对应配置。LED 每轮翻转 GPIO0，并用软件循环延时。2026-12-16 用户观察确认板上 LED 周期亮灭。
- COM6 属于 BL701，未用于判断 FPGA 程序运行。独立点灯位流未做 SRAM 校验。
