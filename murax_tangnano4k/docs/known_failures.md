# 已知问题

## 2026-12-17 V2.3 单板 RAM 回读不一致

在 GW1NSR-4C 上写入 `dist/V2.3/MuraxV2.3.fs` 后，Gowin SRAM Verify success。通过 USER1 下载 50,000 次 Dhrystone 时，首字读回 0x00013117，预期 0x00003117。加载器未恢复 CPU，USER2 STATUS=0x10。

只读复查显示 8 KiB 指令区的 byte lane 2 有 310 个字节不匹配，其余三个通道均匹配。4 KiB 数据区已加载的 128 字节及填充字节匹配。指令区偶数索引与下一字的 lane 2 值经常重复。重复读及单字读取仍可见异常。证据尚不能区分写入、RAM 地址映射和读回路径问题。

本机诊断数据位于 `build/v23_readback.bin` 和 `build/v23-readonly-pairs.log`。未重写 RAM、未再次编程 FPGA、未写 Flash。需要进一步离线检查综合映射及加载时序。后续板测写入需重新授权。

### 只读定位补充（2026-12-17）

CPU 保持暂停（STATUS=0x10），未写 RAM、未重编程 FPGA。对同一内容做 3 次完整回读，与首份镜像相比，分别有 55、50、38 个字节发生变化，全部位于指令区 byte lane 2。四份镜像合计 87 个 lane 2 字节有变化，其中 69 个至少一次等于预期值。另有 255 个 lane 2 字节在这四次中稳定但与固件不符。重复单字读取也可复现，例如偏移 0x0008 的 10 次读取中，0x00002297 出现 7 次，0x00822297 出现 3 次。

首份镜像的 313 个 lane 2 错误中，277 个等于相邻配对字的预期 lane 2 值。降低名义 TCK 至 50 kHz、增加空闲 TCK 至 1024、改变主机逐位采样打包均未消除异常。实际 TCK 未测量。数据见 build/v23-readonly-repeat-*.bin 和 build/v23_readonly_*.py。

与交付位流 SHA256 相同的原始布线报告显示 clk27M 的 Actual Fmax 为 25.734 MHz，27 MHz 下最差 setup slack 为 -1.822 ns。最差路径从 CPU decode_to_execute_INSTRUCTION_22 寄存器到 system_instructionRam/ram_symbol2_ram_symbol2_0_1_s/AD[3]。布线日志同时有 PR1014，提示 clk27M_d 使用通用时钟布线可能造成延迟或偏斜。原报告位于 experiments/v23-alu-sp4k/build/jtag_harvard_three_stage_alu_fast_addr_sel_study_targetstatic_valid_retime_ras_1_v23_no_uart/impl/pnr/murax_jtag_tr_content.html。离线重建的布线报告也给出 25.734 MHz，重建位流哈希不同。

目前定位到指令 RAM 的 lane 2 及其地址/读回链路。已确认回读不稳定和 27 MHz 时序不收敛。最差 STA 路径属于 CPU 取指路径，CPU 暂停时是否导致本次异常尚未证明。现有证据无法区分写入错误、BSRAM 映射/时钟问题和读回采样错误。进一步确认需要带可观测信号的诊断位流或授权后的定点写读实验；均未执行。
