# V4.3.1 USER2 系统时钟扫描

基于 V4.3。USER2 与 USER1 共用系统时钟对 TCK 和控制信号的同步采样。检测到 USER2 Capture/Shift 后，在系统时钟沿将状态、PC 和 Mailbox 一次装入 80 位扫描寄存器。之后检测 TCK 上升沿推进扫描。旧 TCK 域实现保留为模块参数 USER2_SYS_SYNC=0，V4.3.1 板级顶层选择 1。

原实现的 72 位快照、两级 72 位数据同步以及两级状态同步不再需要。扫描首次 TDO 需在 GW_JTAG 首次下降沿前稳定，因此 TCK 频率及相位须满足系统同步延迟。实际最高可靠 TCK 需上板验证。

## 综合与布线

|配置|Loader FF|整机 LUT/FF/ALU|Fmax MHz|27 MHz WNS ns|
|---|---:|---:|---:|---:|
|V4.3 TCK 域 USER2|384|1876/1079/306|27.028|+0.039|
|USER2 系统时钟|159|1842/854/306|25.337|-2.430|

整机减少 225 FF。单次布线未满足 27 MHz，最差路径仍位于数据 RAM 到 CPU 操作数选择相关逻辑。CoreMark CRC 通过，269334 拍。未执行板级写入或验证。

## 复现

```powershell
./build.ps1 -V431
./script/jtag_port/test_user2_sys.ps1
./script/release_v431/test_coremark.ps1
```

构建输出位于 `build/v43_user2_sys_soc/`。V4.3 使用 `-V43`，原标签及交付包保持不变。
