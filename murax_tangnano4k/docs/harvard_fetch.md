# 双 RAM 取指提前发请求实验

## 控制路径

原共享仲裁器的 `iBus.cmd.ready` 在 `dBus.cmd.valid` 时拉低。双 RAM 版已移除该仲裁器，I-Bus 的 ready 独立于 D-Bus。

VexRiscv 默认取指插件还用 `stage.output.ready` 决定是否发请求。Load 等待返回时，流水反压可沿此路径传回取指端。这个条件同时用于保持 PC 与返回指令的对应关系。

## 实验方案

`early` 模式在 PC 阶段等待下游时允许发一次请求，用 `issued` 防止重复发出。返回放入深度 4 的取指 FIFO，限制最多 3 个未消费请求。跳转刷新时丢弃旧响应。该插件仅面向当前无 MMU、无压缩指令的实验配置。

其他模式分别开启取指注入级、第二级发请求、请求保持以及第二级发请求加保持。CPU 的数据通路级数保持不变。

## 仿真结果

相同 RV32I 固件，Dhrystone 100 次，均通过自检。

| 配置 | 周期 | DMIPS/MHz |
| --- | ---: | ---: |
| 共享 RAM V2.1 | 87,720 | 0.6488 |
| 双 RAM 默认 | 82,718 | 0.6881 |
| injector | 92,517 | 0.6152 |
| fork | 92,517 | 0.6152 |
| buffer | 82,718 | 0.6881 |
| decoupled | 92,517 | 0.6152 |
| early，修复前 | 92,517 | 0.6152 |
| early，修复后 | 82,718 | 0.6881 |

`early` 的 I/D RAM 同周期请求为 21,596 次，默认双 RAM 为 8,858 次。针对 `LW → ADD` 的逐拍仿真中，`early` 在 C71 同时发出取指和 Load 请求，C72 Load 返回并完成，C73 ADD 完成。默认双 RAM 在 C71 仅发出 Load，C72 和 C73 的完成时刻相同。提前发请求没有缩短这个依赖序列的执行间隔。

修复前的 `!iBusRsp.flush` 条件阻止了跳转目标在刷新当拍发出。对齐 59,815 条执行指令后，多出的 9,799 拍全部位于跳转后，每次一拍。条件分支跳转 6,099 次，JALR 3,600 次，JAL 100 次。修复后允许刷新当拍发出目标请求，全部退休间隔与默认版一致。修复前源码见提交 `f99d421`。

例如计时窗口内 C15 执行 `80000338` 的 JALR，目标为 `80000238`。默认版和修复版在 C15 发出目标请求，C17 完成目标指令。修复前在 C16 发出，C18 完成。逐拍记录和分析工具见 `tests/harvard/cycle_profile_tb.v` 与 `script/harvard/analyze_redirects.py`。

`early` 和 `decoupled` 的 JTAG 同步下载仿真通过。提前发请求模式尚未进行综合或单板验证。保留默认双 RAM 作为当前最快方案。

## 复现

运行 `./script/harvard/test.ps1 -FetchModes` 生成并仿真全部模式。已有生成结果可加 `-SkipGenerate`。单独生成提前请求版使用 `./script/jtag_port/build.ps1 -Harvard -FetchMode early -GenerateOnly`。

逐拍测试见 `tests/harvard/fetch_load_trace_tb.v`。在对应 `build/harvard_compare/jtag_harvard_*` 目录下，用 `iverilog -g2012 -DHARVARD -s trace_tb -o trace.vvp MuraxJtag.v <项目目录>/tests/harvard/fetch_load_trace_tb.v` 编译，再运行 `vvp trace.vvp`。

完整周期记录使用 `iverilog -g2012 -DHARVARD -s profile_tb -o profile.vvp MuraxJtag.v <项目目录>/tests/harvard/cycle_profile_tb.v`，在各自的对比目录运行 `vvp profile.vvp`，生成 `cycles.csv`。保留两份 CSV 后，运行 `python script/harvard/analyze_redirects.py <基线CSV> <实验CSV>`。
