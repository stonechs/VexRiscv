# V4.5.3 正式配置

2026-12-21，基于 V4.5.2，将 GP 链接松弛用于 Dhrystone 和 CoreMark 固件。启用普通链接松弛、GP 松弛及启动时的 GP 初始化，数据 RAM 中点为 0x2800。CPU RTL、总线、JTAG 和流水级保持不变。

Dhrystone 100 次仿真由 41121 拍降至 40517 拍，吞吐量提高约 1.49%。CoreMark 由 269333 拍降至 269322 拍。布线 Fmax 27.064 MHz，整机 1775 LUT、705 FF、272 ALU。未进行新的板级验证。

构建和交付说明见 script/release_v453/README.md，资源见 script/release_v453/resources.md。
