# V5.0.13 独立回归报告

未进行代码覆盖率插桩。通过率为通过数除以总数。

## DspOutputReg=1

| 类别 | 总数 | 通过 | 失败 | 跳过 | 通过率 | 耗时（秒） |
|---|---:|---:|---:|---:|---:|---:|
| end_to_end | 4 | 4 | 0 | 0 | 100.0% | 2.18 |
| integration | 1 | 1 | 0 | 0 | 100.0% | 4.57 |
| preparation | 4 | 4 | 0 | 0 | 100.0% | 0.34 |
| simulation_build | 2 | 2 | 0 | 0 | 100.0% | 81.97 |
| static | 3 | 3 | 0 | 0 | 100.0% | 2.6 |
| testbench_compile | 17 | 17 | 0 | 0 | 100.0% | 13.81 |
| unit | 16 | 16 | 0 | 0 | 100.0% | 76.99 |

| 测试 | 周期 | 退休指令 | RAW 暂停 | 每 MHz 分数 |
|---|---:|---:|---:|---:|
| coremark | 345058 | 250881 | 62563 | 2.898064 |
| dhrystone_100 | 47816 | 36213 | 6501 | 1.190296 |

相对 V5.0.12 的性能变化为 {"coremark": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}, "dhrystone_100": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}}。

## DspOutputReg=0

| 类别 | 总数 | 通过 | 失败 | 跳过 | 通过率 | 耗时（秒） |
|---|---:|---:|---:|---:|---:|---:|
| end_to_end | 4 | 4 | 0 | 0 | 100.0% | 1.93 |
| integration | 1 | 1 | 0 | 0 | 100.0% | 6.47 |
| preparation | 4 | 4 | 0 | 0 | 100.0% | 0.63 |
| simulation_build | 2 | 2 | 0 | 0 | 100.0% | 75.36 |
| static | 3 | 3 | 0 | 0 | 100.0% | 3.26 |
| testbench_compile | 16 | 16 | 0 | 0 | 100.0% | 12.93 |
| unit | 15 | 15 | 0 | 0 | 100.0% | 65.73 |

| 测试 | 周期 | 退休指令 | RAW 暂停 | 每 MHz 分数 |
|---|---:|---:|---:|---:|
| coremark | 345058 | 250881 | 62563 | 2.898064 |
| dhrystone_100 | 47816 | 36213 | 6501 | 1.190296 |

相对 V5.0.12 的性能变化为 {"coremark": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}, "dhrystone_100": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}}。

## 说明

- 两种模式分别重新构建 Verilator 仿真器，使用单线程编译。
- upper_src_tb 覆盖 14560 项检查，包括无 CSR 配置下 CSR 无写回及访存副作用。
- dsp_raw_stalls 按 MEM 生产者类别统计，不能直接解释为 DSP 消费者暂停次数。
- Lint 使用非致命警告模式。未进行 FPGA 实板验证，未采集代码覆盖率。
- 额外执行更新后的 test_dsp.py，两种模式均通过，日志见 test_dsp_0.log 和 test_dsp_1.log。
