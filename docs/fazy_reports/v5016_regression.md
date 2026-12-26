# V5.0.16 独立回归报告

默认 SocDsp=0。未进行代码覆盖率插桩。通过率为通过数除以总数。

## DspOutputReg=1

| 类别 | 总数 | 通过 | 失败 | 跳过 | 通过率 | 耗时（秒） |
|---|---:|---:|---:|---:|---:|---:|
| end_to_end | 4 | 4 | 0 | 0 | 100.0% | 2.85 |
| integration | 1 | 1 | 0 | 0 | 100.0% | 9.47 |
| preparation | 4 | 4 | 0 | 0 | 100.0% | 0.59 |
| simulation_build | 2 | 2 | 0 | 0 | 100.0% | 151.17 |
| static | 3 | 3 | 0 | 0 | 100.0% | 3.16 |
| testbench_compile | 17 | 17 | 0 | 0 | 100.0% | 40.06 |
| unit | 18 | 18 | 0 | 0 | 100.0% | 127.8 |
| official_dsp | 9 | 9 | 0 | 0 | 100.0% | 102.91 |

布线结果 {"cpu_lut": 385, "cpu_ff": 66, "cpu_alu": 45, "soc_lut": 725, "soc_alu": 50, "soc_ff": 196, "cls": 460, "bsram": 8, "dsp": 2, "fmax_mhz": 32.588, "setup_slack_ns": 6.352, "hold_slack_ns": 0.708, "setup_violations": 0, "hold_violations": 0, "bitstream_sha256": "5e6515a19fb4cf0ae81af7e9cda981bfd772d73c7dfe1629e9f90ee25e6359e9"}。

| 测试 | 周期 | 退休指令 | RAW 暂停 | 每 MHz 分数 |
|---|---:|---:|---:|---:|
| coremark | 345058 | 250881 | 62563 | 2.898064 |
| dhrystone_100 | 47816 | 36213 | 6501 | 1.190296 |

布线资源及时序相对 V5.0.15 的变化 {"cpu_lut": -24, "cpu_ff": 0, "cpu_alu": 0, "soc_lut": 95, "soc_alu": 0, "soc_ff": 32, "cls": 42, "bsram": 0, "dsp": -3, "fmax_mhz": -0.984, "setup_slack_ns": 2.726, "hold_slack_ns": 0.15, "setup_violations": 0, "hold_violations": 0}。
CoreMark 按全局 Fmax 和 27 MHz 折算总分 {"at_fmax": 94.4421, "at_27mhz": 78.2477}。
相对 V5.0.15 的性能变化为 {"coremark": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}, "dhrystone_100": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}}。

## DspOutputReg=0

| 类别 | 总数 | 通过 | 失败 | 跳过 | 通过率 | 耗时（秒） |
|---|---:|---:|---:|---:|---:|---:|
| end_to_end | 4 | 4 | 0 | 0 | 100.0% | 2.18 |
| integration | 1 | 1 | 0 | 0 | 100.0% | 9.17 |
| preparation | 4 | 4 | 0 | 0 | 100.0% | 0.63 |
| simulation_build | 2 | 2 | 0 | 0 | 100.0% | 146.87 |
| static | 3 | 3 | 0 | 0 | 100.0% | 5.5 |
| testbench_compile | 16 | 16 | 0 | 0 | 100.0% | 37.25 |
| unit | 16 | 16 | 0 | 0 | 100.0% | 112.5 |
| official_dsp | 8 | 8 | 0 | 0 | 100.0% | 83.55 |

布线结果 {"cpu_lut": 401, "cpu_ff": 97, "cpu_alu": 45, "soc_lut": 746, "soc_alu": 50, "soc_ff": 227, "cls": 478, "bsram": 8, "dsp": 2, "fmax_mhz": 32.818, "setup_slack_ns": 3.283, "hold_slack_ns": 0.708, "setup_violations": 0, "hold_violations": 0, "bitstream_sha256": "22d39a4a9b544327fb6c2af22e31b5d8594166a57cb55770779feaec33cfb1e5"}。

| 测试 | 周期 | 退休指令 | RAW 暂停 | 每 MHz 分数 |
|---|---:|---:|---:|---:|
| coremark | 345058 | 250881 | 62563 | 2.898064 |
| dhrystone_100 | 47816 | 36213 | 6501 | 1.190296 |

布线资源及时序相对 V5.0.15 的变化 {"cpu_lut": -7, "cpu_ff": 0, "cpu_alu": 0, "soc_lut": 111, "soc_alu": 0, "soc_ff": 32, "cls": 51, "bsram": 0, "dsp": -3, "fmax_mhz": 1.659, "setup_slack_ns": -1.661, "hold_slack_ns": 0.294, "setup_violations": 0, "hold_violations": 0}。
CoreMark 按全局 Fmax 和 27 MHz 折算总分 {"at_fmax": 95.1086, "at_27mhz": 78.2477}。
相对 V5.0.15 的性能变化为 {"coremark": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}, "dhrystone_100": {"cycle_change_percent": 0.0, "retired_equal": true, "per_mhz_change_percent": 0.0}}。

## 说明

- 两种写回模式分别重新构建 Verilator 仿真器，使用单线程编译。
- timer_carry 对计数器各 4 位进位边界和 32 位回绕进行注入检查，共 10000 周期。
- VexRiscv、ExMulShift 与 FlowCCUnsafeByToggle 与 V5.0.15 对应模式逐字相同，详见 wiring_audit.json。
- dsp_raw_stalls 按 MEM 生产者类别统计，不能直接解释为 DSP 消费者暂停次数。
- Lint 使用非致命警告模式。未进行 FPGA 实板验证，未采集代码覆盖率。
- 正式 test_dsp.py 两种模式均通过，日志见 test_dsp_0.log 和 test_dsp_1.log。

## SocDsp=1 对照

完整结果见 socdsp1_REPORT.md 和 socdsp1_final_summary.json。

| 写回模式 | LUT | FF | DSP | Fmax MHz |
|---|---:|---:|---:|---:|
| 1 | 662 | 164 | 3 | 29.924 |
| 0 | 667 | 195 | 3 | 28.557 |

风险和限制：未进行实板验证或代码覆盖率采集，Lint 使用非致命警告模式。
