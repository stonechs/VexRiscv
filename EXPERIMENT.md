# Mailbox 全部裁剪与 RAM 结果读取

基于 `exp/v46-mailbox-timer` 的 `e8f09c5a`，实验分支为 `exp/v46-ram-results`。

## 实现

V4.6 实验配置不实例化 Mailbox，删除 APB 选择和 JTAG 虚拟地址 `0x3000` 的 Mailbox 读口。USER2 的序号字段为零，PC 和状态仍可读取。Timer A 继续提供基准计时。

链接脚本预留 `0x2000～0x201F`，普通数据从 `0x2020` 开始。结果格式如下。

| 地址 | 内容 |
|---|---|
| 0x2000 | 状态，运行前为 0，成功为 0x80000000，失败置错误状态 |
| 0x2004 | 32 位测试周期数 |
| 0x2008 | 错误数或错误码 |
| 0x200C～0x201F | 保留 |

CPU 最后写状态。程序结束后，USER1 Hold 使 CPU 复位并取得 RAM 端口，读取结果时 RAM 内容保留。释放 Hold 后 CPU 从复位入口重新执行。读取前须由上位机等待程序完成。

使用 `python -B script/jtag_port/host/murax_read_results.py` 读取。默认保持 CPU 复位，传入 `--resume` 可重新启动。该命令会主动 Hold，请在测试结束后使用。

## 资源与时序

| 指标 | V4.6 | 仅移除独立计数器 | 本实验 |
|---|---:|---:|---:|
| LUT | 1631 | 1624 | 1632 |
| FF | 668 | 636 | 596 |
| ALU | 272 | 240 | 232 |
| BSRAM | 8 | 8 | 8 |
| Fmax | 25.976 MHz | 24.963 MHz | 26.272 MHz |

数据为 Gowin 布线报告。相对 V4.6 减少 72 FF、40 ALU，增加 1 LUT。27 MHz 约束仍未满足。

## 验证

`./build.ps1 -V46` 完整构建通过。Verilator 基准回归通过，Dhrystone 100 次为 39616 拍，CoreMark 为 269323 拍。乘移及移位专项通过。CoreMark 相对仅移除计数器版多 1 拍，软件重新编译后代码布局发生变化。

`script/release_v46/test_results_jtag.ps1` 通过 Icarus 模拟 USER1 下载程序、运行写 RAM、Hold 后串行读回。上位机脚本仅完成命令行检查，尚未实板验证。
