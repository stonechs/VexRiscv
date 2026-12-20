# Load 直连末级时序节点

2026-12-17，基线 fcdb345，目标预计算、静态预测、取指 PC 独热、仅 LW 快速旁路，分支/JALR 消费者等待。末级 MUX 为默认选择。Gowin 27 MHz 约束，setup slack -3.429 ns，Fmax 24.712 MHz。

最差路径始于 loader/serv_hold_s0/Q，终止于指令 BSRAM AD[10]。以下为详细报告的累计到达时间，包含发射时钟路径。节点名称来自映射网表。

| 节点 | 到达 ns | 前一节点增量 ns |
|---|---:|---:|
| serv_hold/Q | 3.908 | — |
| system_cpu_when_MuraxHarvardJtag_l256/F | 7.458 | 3.550 |
| when_Pipeline_l124_35/F | 10.852 | 3.394 |
| execute_RS1_31/F | 13.438 | 2.586 |
| execute_RS1_2/F | 16.542 | 3.104 |
| execute_SRC1_2/F | 18.823 | 2.281 |
| sumExtended_3/COUT | 21.338 | 2.515 |
| sumExtended_32/SUM | 23.497 | 2.159 |
| execute_to_memory_REGFILE_WRITE_DATA 节点 | 26.422 | 2.925 |
| iBus_cmd_payload_pc_27 节点 | 31.104 | 4.682 |
| iBus_cmd_payload_pc_9 节点 | 39.142 | 8.038 |
| instructionRam 地址节点 | 41.108 | 1.966 |
| instruction BSRAM AD[10] | 43.872 | 2.764 |

数据路径的逻辑单元延迟 14.644 ns，布线 25.321 ns，时钟到输出 0.458 ns。该路径经停机/流水控制、RS1、SRC1、加减法进位链和取指 PC 逻辑。报告中没有从数据 RAM 直接发射的最差路径。门级节点名可能经过综合重命名。

报告位于 build/jtag_harvard_three_stage_alu_fast_addr_sel_study_targetstatic_load_both_select_finalmux_no_uart/impl/pnr/murax_jtag_tr_content.html。Dhrystone、JTAG、地址向量、主机测试通过。尚未上板。
