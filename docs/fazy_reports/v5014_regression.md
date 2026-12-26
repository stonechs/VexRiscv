# V5.0.14 独立回归报告

未进行代码覆盖率插桩。通过率为通过数除以总数。

## DspOutputReg=1

| 类别 | 总数 | 通过 | 失败 | 跳过 | 通过率 | 耗时（秒） |
|---|---:|---:|---:|---:|---:|---:|
| end_to_end | 4 | 4 | 0 | 0 | 100.0% | 3.49 |
| integration | 1 | 1 | 0 | 0 | 100.0% | 11.25 |
| preparation | 4 | 4 | 0 | 0 | 100.0% | 1.12 |
| simulation_build | 2 | 2 | 0 | 0 | 100.0% | 139.28 |
| static | 3 | 3 | 0 | 0 | 100.0% | 4.52 |
| testbench_compile | 17 | 17 | 0 | 0 | 100.0% | 34.8 |
| unit | 16 | 16 | 0 | 0 | 100.0% | 108.29 |

布线结果 {"cpu_lut": 428, "cpu_ff": 66, "cpu_alu": 45, "soc_lut": 660, "soc_alu": 50, "soc_ff": 164, "cls": 428, "bsram": 8, "dsp": 5, "fmax_mhz": 29.864, "setup_slack_ns": 1.776, "hold_slack_ns": 0.678, "setup_violations": 0, "hold_violations": 0, "bitstream_sha256": "25856a20b12e02e94878fbcac9a2c5e5ba2b43bf9b0bdd502f7325411ddd2b42"}。

| 测试 | 周期 | 退休指令 | RAW 暂停 | 每 MHz 分数 |
|---|---:|---:|---:|---:|
| coremark | 345058 | 250881 | 62563 | 2.898064 |
| dhrystone_100 | 47816 | 36213 | 6501 | 1.190296 |

相对 V5.0.13 的性能变化为 {"coremark": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}, "dhrystone_100": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}}。

## DspOutputReg=0

| 类别 | 总数 | 通过 | 失败 | 跳过 | 通过率 | 耗时（秒） |
|---|---:|---:|---:|---:|---:|---:|
| end_to_end | 4 | 4 | 0 | 0 | 100.0% | 2.75 |
| integration | 1 | 1 | 0 | 0 | 100.0% | 11.29 |
| preparation | 4 | 4 | 0 | 0 | 100.0% | 0.84 |
| simulation_build | 2 | 2 | 0 | 0 | 100.0% | 132.33 |
| static | 3 | 3 | 0 | 0 | 100.0% | 4.42 |
| testbench_compile | 16 | 16 | 0 | 0 | 100.0% | 34.69 |
| unit | 15 | 15 | 0 | 0 | 100.0% | 92.15 |

布线结果 {"cpu_lut": 408, "cpu_ff": 97, "cpu_alu": 45, "soc_lut": 635, "soc_alu": 50, "soc_ff": 195, "cls": 428, "bsram": 8, "dsp": 5, "fmax_mhz": 31.272, "setup_slack_ns": 5.06, "hold_slack_ns": 0.563, "setup_violations": 0, "hold_violations": 0, "bitstream_sha256": "be847d4f7d4f261d7a0f36b4e076e880e8d41403bc5865327accfa4322a56e93"}。

| 测试 | 周期 | 退休指令 | RAW 暂停 | 每 MHz 分数 |
|---|---:|---:|---:|---:|
| coremark | 345058 | 250881 | 62563 | 2.898064 |
| dhrystone_100 | 47816 | 36213 | 6501 | 1.190296 |

相对 V5.0.13 的性能变化为 {"coremark": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}, "dhrystone_100": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}}。

## 说明

- 两种模式分别重新构建 Verilator 仿真器，使用单线程编译。
- upper_src_tb 覆盖 14560 项检查，包括无 CSR 配置下 CSR 无写回及访存副作用。
- dsp_raw_stalls 按 MEM 生产者类别统计，不能直接解释为 DSP 消费者暂停次数。
- Lint 使用非致命警告模式。未进行 FPGA 实板验证，未采集代码覆盖率。
- 正式 test_dsp.py 两种模式均通过，日志见 test_dsp_0.log 和 test_dsp_1.log。首次运行时缺少 GSR 导致外部模式无法展开，测试台补齐 GSR 后重跑通过。
