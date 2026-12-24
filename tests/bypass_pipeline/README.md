# 旁路流水线冒烟测试

V4.8.23 完整版本回归先执行 ./build.ps1 -GenerateOnly，再执行 python -B script/release_v4823/test.py。旁路和中断测试对照 V4.8.22。RAS 会改变预测时机，因此核对退休、写回和存储事件的顺序与内容。另检查错误返回预测、x5、嵌套调用和非零 JALR 偏移。

单独运行 python -B tests/bypass_pipeline.py 时，默认用 V4.8.19 对照当前生成的 V4.8.23。设置 BYPASS_TRAP=1 可运行定时器中断和 MRET 测试。需要对比不同预测策略时，设置 BYPASS_NATIVE=1、BYPASS_NATIVE_BASELINE=1、BYPASS_ALLOW_TIMING_CHANGE=1 并指定 BYPASS_SMOKE_BASELINE。

## 旧版逐拍测试

用汇编期望值检查 ALU、Load、MUL、移位、JAL、连续写冲突、MEM→EX、双源 WB、分支、JALR、Store 地址与数据、x0。测试台增加确定性总线反压和响应延迟，逐拍检查操作数、总线和退休行为。V4.8.16 新增 12 组 LB、LBU、LH、LHU 后立即使用的序列，覆盖 4 个字节位置和 2 个对齐半字位置。两版运行扩展后的用例均为 932 周期退休 664 条指令，含 29 次读取、47 拍响应等待和 4 拍命令等待。V4.8.15 原用例为 840 周期退休 609 条指令。
