# 旁路流水线冒烟测试

V4.8.21 完整版本回归先执行 `./build.ps1 -GenerateOnly`，再执行 `python -B script/release_v4821/test.py`。旁路和中断两项都对照 V4.8.20 的 SpinalHDL 输出。脚本核对基线 RTL 的 SHA-256，缺少匹配文件时从本地 V4.8.20 提交生成到新版构建目录的 reference 子目录。

单独运行 `python -B tests/bypass_pipeline.py` 时，默认用 V4.8.19 定版 RTL 对照当前 V4.8.21。设置 `$env:BYPASS_TRAP='1'` 可单独运行定时器中断、MRET、JALR 边界测试。指定另一份原生 SpinalHDL 基线时，同时设置 `BYPASS_SMOKE_BASELINE` 和 `BYPASS_NATIVE_BASELINE=1`。

两版分别在相同伪随机反压下运行，比较每次退休的周期、PC、指令、写回地址和数据，以及存储的周期、地址、掩码和数据。同时核对等待统计和旁路覆盖次数。旁路测试共 932 拍、665 次退休、5 次存储。中断测试共 200 拍、156 次退休、1 次存储。

## 旧版逐拍测试

用汇编期望值检查 ALU、Load、MUL、移位、JAL、连续写冲突、MEM→EX、双源 WB、分支、JALR、Store 地址与数据、x0。测试台增加确定性总线反压和响应延迟，逐拍检查操作数、总线和退休行为。V4.8.16 新增 12 组 LB、LBU、LH、LHU 后立即使用的序列，覆盖 4 个字节位置和 2 个对齐半字位置。两版运行扩展后的用例均为 932 周期退休 664 条指令，含 29 次读取、47 拍响应等待和 4 拍命令等待。V4.8.15 原用例为 840 周期退休 609 条指令。
