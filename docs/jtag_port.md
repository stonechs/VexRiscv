# Murax 同步 JTAG 加载与调试

2026-12-16，目标 GW1NSR-4C。基于 GoWinJtagLoader `ff1b2e8` 的同步扫描和 RAM 协议移植。Murax 源自 VexRiscv `baf7dc82`。许可证保存在 `src/jtag/`。

## 结构

- USER1 使用原 33 位 token 协议，支持 HOLD、地址设置、32 位 RAM 读写和 RESUME。
- HOLD 期间 SoC 复位，下载器独占 8 KiB RAM。RESUME 后从 `0x80000000` 启动，外设状态也会复位。
- RAM 的 JTAG 地址为偏移 `0x0000`～`0x1FFC`，按 4 字节对齐。CPU 地址为 `0x80000000`～`0x80001FFF`。
- USER2 共 80 位，低位先出。`[7:0]` 为加载状态，`[39:8]` 为最近完成指令的 PC，`[71:40]` 为软件调试值，`[79:72]` 为写入序号。
- 软件向 `0xF0030000` 写 32 位调试值，序号每次写入加一并在 256 回绕。`0xF0030004` 可读取序号。邮箱只保留最新值，快速写入可能丢失中间值。
- USER2 读取两次，中间至少发送 32 个空闲 TCK。第二次返回上次扫描触发的系统域快照。调试输出是采样值，无法保证捕获每条指令或每条消息。

## 构建与测试

在 `murax_tangnano4k` 目录运行

```powershell
./script/jtag_port/build.ps1
./script/jtag_port/test.ps1
```

位流位于 `build/jtag/impl/pnr/murax_jtag.fs`。JTAG 版本独立于原点灯工程。脚本不会下载或写 Flash。

联合仿真覆盖 USER1 写入、回读、HOLD/RESUME、忙时丢弃、CPU 执行下载代码、GPIO、软件邮箱和 USER2 快照。主机位序和 token 有离线单测。Gowin 1.9.11.03 综合及布线成功，1629 LUT、318 ALU、1690 FF、6 BSRAM。27 MHz 系统时钟的布线后 Fmax 为 35.338 MHz。TCK 按 1 MHz 约束，两个时钟域之间设置了 false path。域内 Setup/Hold 违例为 0。仍有 PR1014 通用时钟布线警告。

跨域路径需要依赖同步器、快照稳定时间和低速 TCK 采样条件。时序报告未验证异步 CDC 的亚稳态或板级 TDO 时序。调试芯片的实际 TCK 尚未测量。

## 单板验证

2026-12-16，Tang Nano 4K / GW1NSR-4C，通过板载调试器通道 0 完成测试。

- FPGA SRAM Program 成功。首次 SRAM Program and Verify 报 `Verify Failed`，配置位流回读校验未通过。未写 Flash。
- USER1 下载 52 字节程序并回读 13 个 word，一致。CPU 恢复后 USER2 读取到变化的 PC 和邮箱序号。
- 使用保留启动程序的 8192 字节镜像覆盖整块 RAM，2048 个 word 回读逐字节一致，加载流程耗时 1.096 秒。
- 随后采样 20 次，状态均为 `0x00`，PC 位于测试程序循环内，邮箱数据出现 7 个不同值，数据低 8 位与序号一致。
- 当前板卡运行测试程序，周期翻转 GPIO0 并递增邮箱。LED 实际亮灭尚未观察确认。

日志保存在 `build/jtag/board_load.log`、`board_full_load.log` 和 `board_full_debug.log`。可用 `tests/jtag/build_board_probe.py OUTPUT.bin --full-ram` 生成测试镜像。加载会覆盖当前 RAM。

## 主机使用

先将 JTAG 版本位流下载到 FPGA 配置 SRAM，之后可加载链接到 `0x80000000` 的 raw binary。镜像最多 8192 字节，需包含启动代码。主机加载会 HOLD、写入、逐字回读比对，成功后 RESUME。失败时 CPU 可能保持 HOLD。

```powershell
python ./script/jtag_port/host/murax_jtag_load.py ./program.bin
python ./script/jtag_port/host/murax_jtag_debug.py --count 10
```

工具使用 Windows D2XX/MPSSE，默认选择通道 0，可用 `--ftd2xx` 和 `--channel` 指定。调试命令显示 `STATUS`、`PC`、`DATA` 和 `SEQ`。GoWinJtagLoader 的原加载器针对 16 KiB SERV RAM，本工程主机工具已限制为 8 KiB。

## 2026-12-16 安全位与 Dhrystone 更新

上述首次校验失败和点灯测试是历史记录。JTAG 构建现已设置 `-bit_security 0`，生成配置中的 `security_bit_enable = false`。重新下载到 SRAM 并校验，Gowin 返回 `Verify success`。未写 Flash。

当前板卡已通过 50,000 次 Dhrystone 自检。邮箱偏移 8 提供系统周期计数。测量结果和复现步骤见 [dhrystone.md](dhrystone.md)。
