# V5.0.15 独立回归报告

未进行代码覆盖率插桩。通过率为通过数除以总数。

## DspOutputReg=1

| 类别 | 总数 | 通过 | 失败 | 跳过 | 通过率 | 耗时（秒） |
|---|---:|---:|---:|---:|---:|---:|
| end_to_end | 4 | 4 | 0 | 0 | 100.0% | 3.12 |
| integration | 1 | 1 | 0 | 0 | 100.0% | 11.47 |
| preparation | 4 | 4 | 0 | 0 | 100.0% | 0.48 |
| simulation_build | 2 | 2 | 0 | 0 | 100.0% | 209.37 |
| static | 3 | 3 | 0 | 0 | 100.0% | 4.42 |
| testbench_compile | 17 | 17 | 0 | 0 | 100.0% | 63.92 |
| unit | 17 | 17 | 0 | 0 | 100.0% | 181.79 |

布线结果 {"cpu_lut": 409, "cpu_ff": 66, "cpu_alu": 45, "soc_lut": 630, "soc_alu": 50, "soc_ff": 164, "cls": 418, "bsram": 8, "dsp": 5, "fmax_mhz": 33.572, "setup_slack_ns": 3.626, "hold_slack_ns": 0.558, "setup_violations": 0, "hold_violations": 0, "bitstream_sha256": "4c83d80ef63c991069606f18fba3859f9924b8e24d378a71a76c1608985a0c1d"}。

| 测试 | 周期 | 退休指令 | RAW 暂停 | 每 MHz 分数 |
|---|---:|---:|---:|---:|
| coremark | 345058 | 250881 | 62563 | 2.898064 |
| dhrystone_100 | 47816 | 36213 | 6501 | 1.190296 |

相对 V5.0.14 的性能变化为 {"coremark": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}, "dhrystone_100": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}}。

## DspOutputReg=0

| 类别 | 总数 | 通过 | 失败 | 跳过 | 通过率 | 耗时（秒） |
|---|---:|---:|---:|---:|---:|---:|
| end_to_end | 4 | 4 | 0 | 0 | 100.0% | 2.79 |
| integration | 1 | 1 | 0 | 0 | 100.0% | 14.0 |
| preparation | 4 | 4 | 0 | 0 | 100.0% | 0.74 |
| simulation_build | 2 | 2 | 0 | 0 | 100.0% | 200.47 |
| static | 3 | 3 | 0 | 0 | 100.0% | 5.43 |
| testbench_compile | 16 | 16 | 0 | 0 | 100.0% | 69.48 |
| unit | 16 | 16 | 0 | 0 | 100.0% | 157.2 |

布线结果 {"cpu_lut": 408, "cpu_ff": 97, "cpu_alu": 45, "soc_lut": 635, "soc_alu": 50, "soc_ff": 195, "cls": 427, "bsram": 8, "dsp": 5, "fmax_mhz": 31.159, "setup_slack_ns": 4.944, "hold_slack_ns": 0.414, "setup_violations": 0, "hold_violations": 0, "bitstream_sha256": "8d7d2013ce97971c3523361ba8048e0d65ce24867effe0e7b178cfaf15bfcf9a"}。

| 测试 | 周期 | 退休指令 | RAW 暂停 | 每 MHz 分数 |
|---|---:|---:|---:|---:|
| coremark | 345058 | 250881 | 62563 | 2.898064 |
| dhrystone_100 | 47816 | 36213 | 6501 | 1.190296 |

相对 V5.0.14 的性能变化为 {"coremark": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}, "dhrystone_100": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}}。

## 说明

- 两种模式分别重新构建 Verilator 仿真器，使用单线程编译。新增 byte_lane_tb 检查各字节、对齐半字和字读及普通写回。
- upper_src_tb 覆盖 14560 项检查，包括无 CSR 配置下 CSR 无写回及访存副作用。
- dsp_raw_stalls 按 MEM 生产者类别统计，不能直接解释为 DSP 消费者暂停次数。
- Lint 使用非致命警告模式。未进行 FPGA 实板验证，未采集代码覆盖率。
- 正式 test_dsp.py 两种模式均通过，日志见 test_dsp_0.log 和 test_dsp_1.log。
