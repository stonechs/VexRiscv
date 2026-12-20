# Murax Tang Nano 4K V4.4.1

基于 V4.4，收紧 CPU 分组范围至 R[2:19]C[5:31]，增加两条 36 ns 最大时延约束。RAM 固定位置保持不变，并采用紧凑 JTAG 调试。

- `MuraxV4.4.1.gprj` 为独立 Gowin 工程，`MuraxV4.4.1.fs` 为布线位流。
- 使用 Gowin `gw_sh.exe build_gowin.tcl` 可按布局 2、布线 1 重建。
- `firmware/` 包含 CoreMark 和 Dhrystone，`reports/` 包含资源及时序报告。
- 下载脚本使用 Gowin Programmer、Python 3 和 USB Debugger 驱动。

```powershell
./program_fpga_sram.ps1 -CheckOnly
./program_fpga_sram.ps1
./download_coremark.ps1
./download_dhrystone.ps1
./read_debug.ps1
```

USER2 返回 32 位快照，低 8 位为状态，随后 16 位为 PC 低位，最高 8 位为 Mailbox 序号。Mailbox 数据通过 USER1 地址 0x3000 只读访问。PC 为当前流水级值，可能处于停顿状态。旧 80 位 USER2 读取工具不适用。USER1 数据与 USER2 序号分别读取，可能跨越一次更新。

下载操作会改变板卡状态。使用 `SHA256SUMS.txt` 校验文件。具体时序结果见 `reports/resources.md`。
