// Generator : SpinalHDL v1.13.0    git head : d9d72474863badf47d8585d187f3e04ae4749c59
// Component : MuraxJtag

`timescale 1ns/1ps

module MuraxJtag (
  input  wire          io_asyncReset,
  input  wire          io_mainClk,
  input  wire          io_loaderHold,
  input  wire          io_loaderCyc,
  input  wire          io_loaderWe,
  input  wire [31:0]   io_loaderAdr,
  input  wire [31:0]   io_loaderDat,
  input  wire [3:0]    io_loaderSel,
  output reg  [31:0]   io_loaderRdt,
  output wire [31:0]   io_debugPc,
  output wire [39:0]   io_debugMailbox,
  input  wire          io_jtag_tms,
  input  wire          io_jtag_tdi,
  output wire          io_jtag_tdo,
  input  wire          io_jtag_tck,
  input  wire [0:0]    io_gpioA_read,
  output wire [0:0]    io_gpioA_write,
  output wire [0:0]    io_gpioA_writeEnable
);

  wire                system_cpu_iBus_cmd_ready;
  wire       [7:0]    system_cpu_debug_bus_cmd_payload_address;
  wire                system_instructionRam_io_loaderEnable;
  wire                wideMux_I0;
  wire                wideMux_I1;
  wire                wideMux_1_I0;
  wire                wideMux_1_I1;
  wire                wideMux_2_I0;
  wire                wideMux_2_I1;
  wire                wideMux_3_I0;
  wire                wideMux_3_I1;
  wire                wideMux_4_I0;
  wire                wideMux_4_I1;
  wire                wideMux_5_I0;
  wire                wideMux_5_I1;
  wire                wideMux_6_I0;
  wire                wideMux_6_I1;
  wire                wideMux_7_I0;
  wire                wideMux_7_I1;
  wire                wideMux_8_I0;
  wire                wideMux_8_I1;
  wire                wideMux_9_I0;
  wire                wideMux_9_I1;
  wire                wideMux_10_I0;
  wire                wideMux_10_I1;
  wire                wideMux_11_I0;
  wire                wideMux_11_I1;
  wire                wideMux_12_I0;
  wire                wideMux_12_I1;
  wire                wideMux_13_I0;
  wire                wideMux_13_I1;
  wire                wideMux_14_I0;
  wire                wideMux_14_I1;
  wire                wideMux_15_I0;
  wire                wideMux_15_I1;
  wire                wideMux_16_I0;
  wire                wideMux_16_I1;
  wire                wideMux_17_I0;
  wire                wideMux_17_I1;
  wire                wideMux_18_I0;
  wire                wideMux_18_I1;
  wire                wideMux_19_I0;
  wire                wideMux_19_I1;
  wire                wideMux_20_I0;
  wire                wideMux_20_I1;
  wire                wideMux_21_I0;
  wire                wideMux_21_I1;
  wire                wideMux_22_I0;
  wire                wideMux_22_I1;
  wire                wideMux_23_I0;
  wire                wideMux_23_I1;
  wire                wideMux_24_I0;
  wire                wideMux_24_I1;
  wire                wideMux_25_I0;
  wire                wideMux_25_I1;
  wire                wideMux_26_I0;
  wire                wideMux_26_I1;
  wire                wideMux_27_I0;
  wire                wideMux_27_I1;
  wire                wideMux_28_I0;
  wire                wideMux_28_I1;
  wire                wideMux_29_I0;
  wire                wideMux_29_I1;
  wire                wideMux_30_I0;
  wire                wideMux_30_I1;
  wire                wideMux_31_I0;
  wire                wideMux_31_I1;
  wire       [31:0]   system_apbBridge_io_pipelinedMemoryBus_cmd_payload_address;
  wire                system_apbBridge_io_apb_PREADY;
  wire       [31:0]   system_apbBridge_io_apb_PRDATA;
  wire                system_apbBridge_io_apb_PSLVERROR;
  wire       [3:0]    system_gpioACtrl_io_apb_PADDR;
  wire       [0:0]    system_gpioACtrl_io_apb_PSEL;
  wire       [4:0]    system_timer_io_apb_PADDR;
  wire       [0:0]    system_timer_io_apb_PSEL;
  wire                gowinLut_I0;
  wire                gowinLut_I1;
  wire                gowinLut_I3;
  wire                gowinLut_1_I0;
  wire                gowinLut_1_I1;
  wire                gowinLut_1_I3;
  wire                gowinLut_2_I0;
  wire                gowinLut_2_I1;
  wire                gowinLut_2_I3;
  wire                gowinLut_3_I0;
  wire                gowinLut_3_I1;
  wire                gowinLut_3_I3;
  wire                gowinLut_4_I0;
  wire                gowinLut_4_I1;
  wire                gowinLut_4_I3;
  wire                gowinLut_5_I0;
  wire                gowinLut_5_I1;
  wire                gowinLut_5_I3;
  wire                gowinLut_6_I0;
  wire                gowinLut_6_I1;
  wire                gowinLut_6_I3;
  wire                gowinLut_7_I0;
  wire                gowinLut_7_I1;
  wire                gowinLut_7_I3;
  wire                gowinLut_8_I0;
  wire                gowinLut_8_I1;
  wire                gowinLut_8_I3;
  wire                gowinLut_9_I0;
  wire                gowinLut_9_I1;
  wire                gowinLut_9_I3;
  wire                gowinLut_10_I0;
  wire                gowinLut_10_I1;
  wire                gowinLut_10_I3;
  wire                gowinLut_11_I0;
  wire                gowinLut_11_I1;
  wire                gowinLut_11_I3;
  wire                gowinLut_12_I0;
  wire                gowinLut_12_I1;
  wire                gowinLut_12_I3;
  wire                gowinLut_13_I0;
  wire                gowinLut_13_I1;
  wire                gowinLut_13_I3;
  wire                gowinLut_14_I0;
  wire                gowinLut_14_I1;
  wire                gowinLut_14_I3;
  wire                gowinLut_15_I0;
  wire                gowinLut_15_I1;
  wire                gowinLut_15_I3;
  wire                gowinLut_16_I0;
  wire                gowinLut_16_I1;
  wire                gowinLut_16_I3;
  wire                gowinLut_17_I0;
  wire                gowinLut_17_I1;
  wire                gowinLut_17_I3;
  wire                gowinLut_18_I0;
  wire                gowinLut_18_I1;
  wire                gowinLut_18_I3;
  wire                gowinLut_19_I0;
  wire                gowinLut_19_I1;
  wire                gowinLut_19_I3;
  wire                gowinLut_20_I0;
  wire                gowinLut_20_I1;
  wire                gowinLut_20_I3;
  wire                gowinLut_21_I0;
  wire                gowinLut_21_I1;
  wire                gowinLut_21_I3;
  wire                gowinLut_22_I0;
  wire                gowinLut_22_I1;
  wire                gowinLut_22_I3;
  wire                gowinLut_23_I0;
  wire                gowinLut_23_I1;
  wire                gowinLut_23_I3;
  wire                gowinLut_24_I0;
  wire                gowinLut_24_I1;
  wire                gowinLut_24_I3;
  wire                gowinLut_25_I0;
  wire                gowinLut_25_I1;
  wire                gowinLut_25_I3;
  wire                gowinLut_26_I0;
  wire                gowinLut_26_I1;
  wire                gowinLut_26_I3;
  wire                gowinLut_27_I0;
  wire                gowinLut_27_I1;
  wire                gowinLut_27_I3;
  wire                gowinLut_28_I0;
  wire                gowinLut_28_I1;
  wire                gowinLut_28_I3;
  wire                gowinLut_29_I0;
  wire                gowinLut_29_I1;
  wire                gowinLut_29_I3;
  wire                gowinLut_30_I0;
  wire                gowinLut_30_I1;
  wire                gowinLut_30_I3;
  wire                wideMux_32_I0;
  wire                wideMux_32_I1;
  wire                wideMux_33_I0;
  wire                wideMux_33_I1;
  wire                wideMux_34_I0;
  wire                wideMux_34_I1;
  wire                wideMux_35_I0;
  wire                wideMux_35_I1;
  wire                wideMux_36_I0;
  wire                wideMux_36_I1;
  wire                wideMux_37_I0;
  wire                wideMux_37_I1;
  wire                wideMux_38_I0;
  wire                wideMux_38_I1;
  wire                wideMux_39_I0;
  wire                wideMux_39_I1;
  wire                wideMux_40_I0;
  wire                wideMux_40_I1;
  wire                wideMux_41_I0;
  wire                wideMux_41_I1;
  wire                wideMux_42_I0;
  wire                wideMux_42_I1;
  wire                wideMux_43_I0;
  wire                wideMux_43_I1;
  wire                wideMux_44_I0;
  wire                wideMux_44_I1;
  wire                wideMux_45_I0;
  wire                wideMux_45_I1;
  wire                wideMux_46_I0;
  wire                wideMux_46_I1;
  wire                wideMux_47_I0;
  wire                wideMux_47_I1;
  wire                wideMux_48_I0;
  wire                wideMux_48_I1;
  wire                wideMux_49_I0;
  wire                wideMux_49_I1;
  wire                wideMux_50_I0;
  wire                wideMux_50_I1;
  wire                wideMux_51_I0;
  wire                wideMux_51_I1;
  wire                wideMux_52_I0;
  wire                wideMux_52_I1;
  wire                wideMux_53_I0;
  wire                wideMux_53_I1;
  wire                wideMux_54_I0;
  wire                wideMux_54_I1;
  wire                wideMux_55_I0;
  wire                wideMux_55_I1;
  wire                wideMux_56_I0;
  wire                wideMux_56_I1;
  wire                wideMux_57_I0;
  wire                wideMux_57_I1;
  wire                wideMux_58_I0;
  wire                wideMux_58_I1;
  wire                wideMux_59_I0;
  wire                wideMux_59_I1;
  wire                wideMux_60_I0;
  wire                wideMux_60_I1;
  wire                wideMux_61_I0;
  wire                wideMux_61_I1;
  wire                wideMux_62_I0;
  wire                wideMux_62_I1;
  wire                io_asyncReset_buffercc_io_dataOut;
  wire                system_cpu_iBus_cmd_valid;
  wire       [31:0]   system_cpu_iBus_cmd_payload_pc;
  wire                system_cpu_debug_bus_cmd_ready;
  wire       [31:0]   system_cpu_debug_bus_rsp_data;
  wire                system_cpu_debug_resetOut;
  wire                system_cpu_dBus_cmd_valid;
  wire                system_cpu_dBus_cmd_payload_wr;
  wire       [3:0]    system_cpu_dBus_cmd_payload_mask;
  wire       [31:0]   system_cpu_dBus_cmd_payload_address;
  wire       [31:0]   system_cpu_dBus_cmd_payload_data;
  wire       [1:0]    system_cpu_dBus_cmd_payload_size;
  wire       [15:0]   system_cpu__zz_io_debugPc;
  wire                jtagBridge_1_io_jtag_tdo;
  wire                jtagBridge_1_io_remote_cmd_valid;
  wire                jtagBridge_1_io_remote_cmd_payload_last;
  wire       [0:0]    jtagBridge_1_io_remote_cmd_payload_fragment;
  wire                jtagBridge_1_io_remote_rsp_ready;
  wire                systemDebugger_1_io_remote_cmd_ready;
  wire                systemDebugger_1_io_remote_rsp_valid;
  wire                systemDebugger_1_io_remote_rsp_payload_error;
  wire       [31:0]   systemDebugger_1_io_remote_rsp_payload_data;
  wire                systemDebugger_1_io_mem_cmd_valid;
  wire       [31:0]   systemDebugger_1_io_mem_cmd_payload_address;
  wire       [31:0]   systemDebugger_1_io_mem_cmd_payload_data;
  wire                systemDebugger_1_io_mem_cmd_payload_wr;
  wire       [1:0]    systemDebugger_1_io_mem_cmd_payload_size;
  wire                system_spRam_io_bus_cmd_ready;
  wire                system_spRam_io_bus_rsp_valid;
  wire       [31:0]   system_spRam_io_bus_rsp_payload_data;
  wire       [31:0]   system_instructionRam_io_cpuData;
  wire       [31:0]   system_instructionRam_io_loaderRead;
  wire                wideMux_O;
  wire                wideMux_1_O;
  wire                wideMux_2_O;
  wire                wideMux_3_O;
  wire                wideMux_4_O;
  wire                wideMux_5_O;
  wire                wideMux_6_O;
  wire                wideMux_7_O;
  wire                wideMux_8_O;
  wire                wideMux_9_O;
  wire                wideMux_10_O;
  wire                wideMux_11_O;
  wire                wideMux_12_O;
  wire                wideMux_13_O;
  wire                wideMux_14_O;
  wire                wideMux_15_O;
  wire                wideMux_16_O;
  wire                wideMux_17_O;
  wire                wideMux_18_O;
  wire                wideMux_19_O;
  wire                wideMux_20_O;
  wire                wideMux_21_O;
  wire                wideMux_22_O;
  wire                wideMux_23_O;
  wire                wideMux_24_O;
  wire                wideMux_25_O;
  wire                wideMux_26_O;
  wire                wideMux_27_O;
  wire                wideMux_28_O;
  wire                wideMux_29_O;
  wire                wideMux_30_O;
  wire                wideMux_31_O;
  wire                system_apbBridge_io_pipelinedMemoryBus_cmd_ready;
  wire                system_apbBridge_io_pipelinedMemoryBus_rsp_valid;
  wire       [31:0]   system_apbBridge_io_pipelinedMemoryBus_rsp_payload_data;
  wire       [7:0]    system_apbBridge_io_apb_PADDR;
  wire       [0:0]    system_apbBridge_io_apb_PSEL;
  wire                system_apbBridge_io_apb_PENABLE;
  wire                system_apbBridge_io_apb_PWRITE;
  wire       [31:0]   system_apbBridge_io_apb_PWDATA;
  wire                system_gpioACtrl_io_apb_PREADY;
  wire       [31:0]   system_gpioACtrl_io_apb_PRDATA;
  wire                system_gpioACtrl_io_apb_PSLVERROR;
  wire       [0:0]    system_gpioACtrl_io_gpio_write;
  wire       [0:0]    system_gpioACtrl_io_gpio_writeEnable;
  wire       [0:0]    system_gpioACtrl_io_value;
  wire                system_timer_io_apb_PREADY;
  wire       [31:0]   system_timer_io_apb_PRDATA;
  wire                system_timer_io_apb_PSLVERROR;
  wire       [31:0]   system_timer_io_cycleCount;
  wire                gowinLut_F;
  wire                gowinLut_1_F;
  wire                gowinLut_2_F;
  wire                gowinLut_3_F;
  wire                gowinLut_4_F;
  wire                gowinLut_5_F;
  wire                gowinLut_6_F;
  wire                gowinLut_7_F;
  wire                gowinLut_8_F;
  wire                gowinLut_9_F;
  wire                gowinLut_10_F;
  wire                gowinLut_11_F;
  wire                gowinLut_12_F;
  wire                gowinLut_13_F;
  wire                gowinLut_14_F;
  wire                gowinLut_15_F;
  wire                gowinLut_16_F;
  wire                gowinLut_17_F;
  wire                gowinLut_18_F;
  wire                gowinLut_19_F;
  wire                gowinLut_20_F;
  wire                gowinLut_21_F;
  wire                gowinLut_22_F;
  wire                gowinLut_23_F;
  wire                gowinLut_24_F;
  wire                gowinLut_25_F;
  wire                gowinLut_26_F;
  wire                gowinLut_27_F;
  wire                gowinLut_28_F;
  wire                gowinLut_29_F;
  wire                gowinLut_30_F;
  wire                wideMux_32_O;
  wire                wideMux_33_O;
  wire                wideMux_34_O;
  wire                wideMux_35_O;
  wire                wideMux_36_O;
  wire                wideMux_37_O;
  wire                wideMux_38_O;
  wire                wideMux_39_O;
  wire                wideMux_40_O;
  wire                wideMux_41_O;
  wire                wideMux_42_O;
  wire                wideMux_43_O;
  wire                wideMux_44_O;
  wire                wideMux_45_O;
  wire                wideMux_46_O;
  wire                wideMux_47_O;
  wire                wideMux_48_O;
  wire                wideMux_49_O;
  wire                wideMux_50_O;
  wire                wideMux_51_O;
  wire                wideMux_52_O;
  wire                wideMux_53_O;
  wire                wideMux_54_O;
  wire                wideMux_55_O;
  wire                wideMux_56_O;
  wire                wideMux_57_O;
  wire                wideMux_58_O;
  wire                wideMux_59_O;
  wire                wideMux_60_O;
  wire                wideMux_61_O;
  wire                wideMux_62_O;
  wire       [4:0]    _zz_io_apb_PADDR;
  wire       [31:0]   _zz_system_apbCmdBus_rsp_payload_data;
  wire       [0:0]    _zz_system_apbCmdBus_rsp_payload_data_1;
  wire                resetCtrl_mainClkResetUnbuffered;
  reg        [5:0]    resetCtrl_delay;
  wire                resetCtrl_active;
  wire                resetCtrl_feedback;
  wire                when_AreaSoC_l65;
  reg                 resetCtrl_mainClkReset;
  reg                 resetCtrl_systemReset;
  wire                system_timerInterrupt;
  wire                system_externalInterrupt;
  reg                 debug_resetOut_regNext;
  wire                debug_bus_cmd_fire;
  reg                 debug_bus_cmd_fire_regNext;
  wire                system_dataMaster_cmd_valid;
  wire                system_dataMaster_cmd_ready;
  wire                system_dataMaster_cmd_payload_write;
  wire       [31:0]   system_dataMaster_cmd_payload_address;
  wire       [31:0]   system_dataMaster_cmd_payload_data;
  wire       [3:0]    system_dataMaster_cmd_payload_mask;
  wire                system_dataMaster_rsp_valid;
  wire       [31:0]   system_dataMaster_rsp_payload_data;
  reg        [3:0]    _zz_system_dataMaster_cmd_payload_mask;
  wire                system_ramBus_cmd_valid;
  wire                system_ramBus_cmd_ready;
  wire                system_ramBus_cmd_payload_write;
  wire       [31:0]   system_ramBus_cmd_payload_address;
  reg        [31:0]   system_ramBus_cmd_payload_data;
  wire       [3:0]    system_ramBus_cmd_payload_mask;
  wire                system_ramBus_rsp_valid;
  wire       [31:0]   system_ramBus_rsp_payload_data;
  wire                system_loaderAligned;
  wire                system_loaderData;
  wire                system_fetchRamEnable;
  reg                 system_instructionRspValid;
  wire                system_cpuRamBus_cmd_valid;
  wire                system_cpuRamBus_cmd_ready;
  wire                system_cpuRamBus_cmd_payload_write;
  wire       [31:0]   system_cpuRamBus_cmd_payload_address;
  wire       [31:0]   system_cpuRamBus_cmd_payload_data;
  wire       [3:0]    system_cpuRamBus_cmd_payload_mask;
  wire                system_cpuRamBus_rsp_valid;
  wire       [31:0]   system_cpuRamBus_rsp_payload_data;
  wire                system_apbCmdBus_cmd_valid;
  wire                system_apbCmdBus_cmd_ready;
  wire                system_apbCmdBus_cmd_payload_write;
  wire       [31:0]   system_apbCmdBus_cmd_payload_address;
  wire       [31:0]   system_apbCmdBus_cmd_payload_data;
  wire       [3:0]    system_apbCmdBus_cmd_payload_mask;
  wire                system_apbCmdBus_rsp_valid;
  wire       [31:0]   system_apbCmdBus_rsp_payload_data;
  wire       [2:0]    system_bridgeDevice;
  wire       [2:0]    system_deviceId;
  wire       [2:0]    system_regIndex;
  wire                system_gpioSel;
  wire                system_timerSel;
  reg                 system_cycles;
  reg                 system_gpio;
  reg        [1:0]    system_maskedHits;
  wire                system_dataMaster_cmd_fire;
  reg                 system_readPending;
  wire                system_ramRead;
  wire                system_tickRead;
  reg        [31:0]   system_readWord;

  assign _zz_io_apb_PADDR = (system_apbBridge_io_apb_PADDR[4 : 0] & 5'h1c);
  assign _zz_system_apbCmdBus_rsp_payload_data_1 = system_gpio;
  assign _zz_system_apbCmdBus_rsp_payload_data = {31'd0, _zz_system_apbCmdBus_rsp_payload_data_1};
  (* keep_hierarchy = "TRUE" *) BufferCC_2 io_asyncReset_buffercc (
    .io_dataIn  (io_asyncReset                    ), //i
    .io_dataOut (io_asyncReset_buffercc_io_dataOut), //o
    .io_mainClk (io_mainClk                       )  //i
  );
  VexRiscv system_cpu (
    .iBus_cmd_valid                (system_cpu_iBus_cmd_valid                     ), //o
    .iBus_cmd_ready                (system_cpu_iBus_cmd_ready                     ), //i
    .iBus_cmd_payload_pc           (system_cpu_iBus_cmd_payload_pc[31:0]          ), //o
    .iBus_rsp_valid                (system_instructionRspValid                    ), //i
    .iBus_rsp_payload_error        (1'b0                                          ), //i
    .iBus_rsp_payload_inst         (system_instructionRam_io_cpuData[31:0]        ), //i
    .timerInterrupt                (system_timerInterrupt                         ), //i
    .externalInterrupt             (system_externalInterrupt                      ), //i
    .softwareInterrupt             (1'b0                                          ), //i
    .debug_bus_cmd_valid           (systemDebugger_1_io_mem_cmd_valid             ), //i
    .debug_bus_cmd_ready           (system_cpu_debug_bus_cmd_ready                ), //o
    .debug_bus_cmd_payload_wr      (systemDebugger_1_io_mem_cmd_payload_wr        ), //i
    .debug_bus_cmd_payload_address (system_cpu_debug_bus_cmd_payload_address[7:0] ), //i
    .debug_bus_cmd_payload_data    (systemDebugger_1_io_mem_cmd_payload_data[31:0]), //i
    .debug_bus_rsp_data            (system_cpu_debug_bus_rsp_data[31:0]           ), //o
    .debug_resetOut                (system_cpu_debug_resetOut                     ), //o
    .dBus_cmd_valid                (system_cpu_dBus_cmd_valid                     ), //o
    .dBus_cmd_ready                (system_dataMaster_cmd_ready                   ), //i
    .dBus_cmd_payload_wr           (system_cpu_dBus_cmd_payload_wr                ), //o
    .dBus_cmd_payload_mask         (system_cpu_dBus_cmd_payload_mask[3:0]         ), //o
    .dBus_cmd_payload_address      (system_cpu_dBus_cmd_payload_address[31:0]     ), //o
    .dBus_cmd_payload_data         (system_cpu_dBus_cmd_payload_data[31:0]        ), //o
    .dBus_cmd_payload_size         (system_cpu_dBus_cmd_payload_size[1:0]         ), //o
    .dBus_rsp_ready                (system_dataMaster_rsp_valid                   ), //i
    .dBus_rsp_error                (1'b0                                          ), //i
    .dBus_rsp_data                 (system_dataMaster_rsp_payload_data[31:0]      ), //i
    .io_mainClk                    (io_mainClk                                    ), //i
    ._zz_io_debugPc                (system_cpu__zz_io_debugPc[15:0]               ), //o
    .resetCtrl_systemReset         (resetCtrl_systemReset                         ), //i
    .resetCtrl_mainClkReset        (resetCtrl_mainClkReset                        )  //i
  );
  JtagBridge jtagBridge_1 (
    .io_jtag_tms                    (io_jtag_tms                                      ), //i
    .io_jtag_tdi                    (io_jtag_tdi                                      ), //i
    .io_jtag_tdo                    (jtagBridge_1_io_jtag_tdo                         ), //o
    .io_jtag_tck                    (io_jtag_tck                                      ), //i
    .io_remote_cmd_valid            (jtagBridge_1_io_remote_cmd_valid                 ), //o
    .io_remote_cmd_ready            (systemDebugger_1_io_remote_cmd_ready             ), //i
    .io_remote_cmd_payload_last     (jtagBridge_1_io_remote_cmd_payload_last          ), //o
    .io_remote_cmd_payload_fragment (jtagBridge_1_io_remote_cmd_payload_fragment      ), //o
    .io_remote_rsp_valid            (systemDebugger_1_io_remote_rsp_valid             ), //i
    .io_remote_rsp_ready            (jtagBridge_1_io_remote_rsp_ready                 ), //o
    .io_remote_rsp_payload_error    (systemDebugger_1_io_remote_rsp_payload_error     ), //i
    .io_remote_rsp_payload_data     (systemDebugger_1_io_remote_rsp_payload_data[31:0]), //i
    .io_mainClk                     (io_mainClk                                       ), //i
    .resetCtrl_mainClkReset         (resetCtrl_mainClkReset                           )  //i
  );
  SystemDebugger systemDebugger_1 (
    .io_remote_cmd_valid            (jtagBridge_1_io_remote_cmd_valid                 ), //i
    .io_remote_cmd_ready            (systemDebugger_1_io_remote_cmd_ready             ), //o
    .io_remote_cmd_payload_last     (jtagBridge_1_io_remote_cmd_payload_last          ), //i
    .io_remote_cmd_payload_fragment (jtagBridge_1_io_remote_cmd_payload_fragment      ), //i
    .io_remote_rsp_valid            (systemDebugger_1_io_remote_rsp_valid             ), //o
    .io_remote_rsp_ready            (jtagBridge_1_io_remote_rsp_ready                 ), //i
    .io_remote_rsp_payload_error    (systemDebugger_1_io_remote_rsp_payload_error     ), //o
    .io_remote_rsp_payload_data     (systemDebugger_1_io_remote_rsp_payload_data[31:0]), //o
    .io_mem_cmd_valid               (systemDebugger_1_io_mem_cmd_valid                ), //o
    .io_mem_cmd_ready               (system_cpu_debug_bus_cmd_ready                   ), //i
    .io_mem_cmd_payload_address     (systemDebugger_1_io_mem_cmd_payload_address[31:0]), //o
    .io_mem_cmd_payload_data        (systemDebugger_1_io_mem_cmd_payload_data[31:0]   ), //o
    .io_mem_cmd_payload_wr          (systemDebugger_1_io_mem_cmd_payload_wr           ), //o
    .io_mem_cmd_payload_size        (systemDebugger_1_io_mem_cmd_payload_size[1:0]    ), //o
    .io_mem_rsp_valid               (debug_bus_cmd_fire_regNext                       ), //i
    .io_mem_rsp_payload             (system_cpu_debug_bus_rsp_data[31:0]              ), //i
    .io_mainClk                     (io_mainClk                                       ), //i
    .resetCtrl_mainClkReset         (resetCtrl_mainClkReset                           )  //i
  );
  MuraxDataSp4k system_spRam (
    .io_bus_cmd_valid           (system_ramBus_cmd_valid                   ), //i
    .io_bus_cmd_ready           (system_spRam_io_bus_cmd_ready             ), //o
    .io_bus_cmd_payload_write   (system_ramBus_cmd_payload_write           ), //i
    .io_bus_cmd_payload_address (system_ramBus_cmd_payload_address[31:0]   ), //i
    .io_bus_cmd_payload_data    (system_ramBus_cmd_payload_data[31:0]      ), //i
    .io_bus_cmd_payload_mask    (system_ramBus_cmd_payload_mask[3:0]       ), //i
    .io_bus_rsp_valid           (system_spRam_io_bus_rsp_valid             ), //o
    .io_bus_rsp_payload_data    (system_spRam_io_bus_rsp_payload_data[31:0]), //o
    .io_mainClk                 (io_mainClk                                ), //i
    .resetCtrl_systemReset      (resetCtrl_systemReset                     )  //i
  );
  MuraxInstructionDualPort system_instructionRam (
    .io_cpuAddress         (system_cpu_iBus_cmd_payload_pc[31:0]     ), //i
    .io_cpuEnable          (system_fetchRamEnable                    ), //i
    .io_cpuData            (system_instructionRam_io_cpuData[31:0]   ), //o
    .io_loaderAddress      (io_loaderAdr[31:0]                       ), //i
    .io_loaderSelect       (io_loaderHold                            ), //i
    .io_loaderEnable       (system_instructionRam_io_loaderEnable    ), //i
    .io_loaderWrite        (io_loaderWe                              ), //i
    .io_loaderData         (io_loaderDat[31:0]                       ), //i
    .io_loaderRead         (system_instructionRam_io_loaderRead[31:0]), //o
    .io_mainClk            (io_mainClk                               ), //i
    .resetCtrl_systemReset (resetCtrl_systemReset                    )  //i
  );
  MUX2_LUT5 wideMux (
    .I0 (wideMux_I0   ), //i
    .I1 (wideMux_I1   ), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_O    )  //o
  );
  MUX2_LUT5 wideMux_1 (
    .I0 (wideMux_1_I0 ), //i
    .I1 (wideMux_1_I1 ), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_1_O  )  //o
  );
  MUX2_LUT5 wideMux_2 (
    .I0 (wideMux_2_I0 ), //i
    .I1 (wideMux_2_I1 ), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_2_O  )  //o
  );
  MUX2_LUT5 wideMux_3 (
    .I0 (wideMux_3_I0 ), //i
    .I1 (wideMux_3_I1 ), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_3_O  )  //o
  );
  MUX2_LUT5 wideMux_4 (
    .I0 (wideMux_4_I0 ), //i
    .I1 (wideMux_4_I1 ), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_4_O  )  //o
  );
  MUX2_LUT5 wideMux_5 (
    .I0 (wideMux_5_I0 ), //i
    .I1 (wideMux_5_I1 ), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_5_O  )  //o
  );
  MUX2_LUT5 wideMux_6 (
    .I0 (wideMux_6_I0 ), //i
    .I1 (wideMux_6_I1 ), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_6_O  )  //o
  );
  MUX2_LUT5 wideMux_7 (
    .I0 (wideMux_7_I0 ), //i
    .I1 (wideMux_7_I1 ), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_7_O  )  //o
  );
  MUX2_LUT5 wideMux_8 (
    .I0 (wideMux_8_I0 ), //i
    .I1 (wideMux_8_I1 ), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_8_O  )  //o
  );
  MUX2_LUT5 wideMux_9 (
    .I0 (wideMux_9_I0 ), //i
    .I1 (wideMux_9_I1 ), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_9_O  )  //o
  );
  MUX2_LUT5 wideMux_10 (
    .I0 (wideMux_10_I0), //i
    .I1 (wideMux_10_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_10_O )  //o
  );
  MUX2_LUT5 wideMux_11 (
    .I0 (wideMux_11_I0), //i
    .I1 (wideMux_11_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_11_O )  //o
  );
  MUX2_LUT5 wideMux_12 (
    .I0 (wideMux_12_I0), //i
    .I1 (wideMux_12_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_12_O )  //o
  );
  MUX2_LUT5 wideMux_13 (
    .I0 (wideMux_13_I0), //i
    .I1 (wideMux_13_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_13_O )  //o
  );
  MUX2_LUT5 wideMux_14 (
    .I0 (wideMux_14_I0), //i
    .I1 (wideMux_14_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_14_O )  //o
  );
  MUX2_LUT5 wideMux_15 (
    .I0 (wideMux_15_I0), //i
    .I1 (wideMux_15_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_15_O )  //o
  );
  MUX2_LUT5 wideMux_16 (
    .I0 (wideMux_16_I0), //i
    .I1 (wideMux_16_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_16_O )  //o
  );
  MUX2_LUT5 wideMux_17 (
    .I0 (wideMux_17_I0), //i
    .I1 (wideMux_17_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_17_O )  //o
  );
  MUX2_LUT5 wideMux_18 (
    .I0 (wideMux_18_I0), //i
    .I1 (wideMux_18_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_18_O )  //o
  );
  MUX2_LUT5 wideMux_19 (
    .I0 (wideMux_19_I0), //i
    .I1 (wideMux_19_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_19_O )  //o
  );
  MUX2_LUT5 wideMux_20 (
    .I0 (wideMux_20_I0), //i
    .I1 (wideMux_20_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_20_O )  //o
  );
  MUX2_LUT5 wideMux_21 (
    .I0 (wideMux_21_I0), //i
    .I1 (wideMux_21_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_21_O )  //o
  );
  MUX2_LUT5 wideMux_22 (
    .I0 (wideMux_22_I0), //i
    .I1 (wideMux_22_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_22_O )  //o
  );
  MUX2_LUT5 wideMux_23 (
    .I0 (wideMux_23_I0), //i
    .I1 (wideMux_23_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_23_O )  //o
  );
  MUX2_LUT5 wideMux_24 (
    .I0 (wideMux_24_I0), //i
    .I1 (wideMux_24_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_24_O )  //o
  );
  MUX2_LUT5 wideMux_25 (
    .I0 (wideMux_25_I0), //i
    .I1 (wideMux_25_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_25_O )  //o
  );
  MUX2_LUT5 wideMux_26 (
    .I0 (wideMux_26_I0), //i
    .I1 (wideMux_26_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_26_O )  //o
  );
  MUX2_LUT5 wideMux_27 (
    .I0 (wideMux_27_I0), //i
    .I1 (wideMux_27_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_27_O )  //o
  );
  MUX2_LUT5 wideMux_28 (
    .I0 (wideMux_28_I0), //i
    .I1 (wideMux_28_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_28_O )  //o
  );
  MUX2_LUT5 wideMux_29 (
    .I0 (wideMux_29_I0), //i
    .I1 (wideMux_29_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_29_O )  //o
  );
  MUX2_LUT5 wideMux_30 (
    .I0 (wideMux_30_I0), //i
    .I1 (wideMux_30_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_30_O )  //o
  );
  MUX2_LUT5 wideMux_31 (
    .I0 (wideMux_31_I0), //i
    .I1 (wideMux_31_I1), //i
    .S0 (io_loaderHold), //i
    .O  (wideMux_31_O )  //o
  );
  DirectApbBridge system_apbBridge (
    .io_pipelinedMemoryBus_cmd_valid           (system_apbCmdBus_cmd_valid                                      ), //i
    .io_pipelinedMemoryBus_cmd_ready           (system_apbBridge_io_pipelinedMemoryBus_cmd_ready                ), //o
    .io_pipelinedMemoryBus_cmd_payload_write   (system_apbCmdBus_cmd_payload_write                              ), //i
    .io_pipelinedMemoryBus_cmd_payload_address (system_apbBridge_io_pipelinedMemoryBus_cmd_payload_address[31:0]), //i
    .io_pipelinedMemoryBus_cmd_payload_data    (system_apbCmdBus_cmd_payload_data[31:0]                         ), //i
    .io_pipelinedMemoryBus_cmd_payload_mask    (system_apbCmdBus_cmd_payload_mask[3:0]                          ), //i
    .io_pipelinedMemoryBus_rsp_valid           (system_apbBridge_io_pipelinedMemoryBus_rsp_valid                ), //o
    .io_pipelinedMemoryBus_rsp_payload_data    (system_apbBridge_io_pipelinedMemoryBus_rsp_payload_data[31:0]   ), //o
    .io_apb_PADDR                              (system_apbBridge_io_apb_PADDR[7:0]                              ), //o
    .io_apb_PSEL                               (system_apbBridge_io_apb_PSEL                                    ), //o
    .io_apb_PENABLE                            (system_apbBridge_io_apb_PENABLE                                 ), //o
    .io_apb_PREADY                             (system_apbBridge_io_apb_PREADY                                  ), //i
    .io_apb_PWRITE                             (system_apbBridge_io_apb_PWRITE                                  ), //o
    .io_apb_PWDATA                             (system_apbBridge_io_apb_PWDATA[31:0]                            ), //o
    .io_apb_PRDATA                             (system_apbBridge_io_apb_PRDATA[31:0]                            ), //i
    .io_apb_PSLVERROR                          (system_apbBridge_io_apb_PSLVERROR                               ), //i
    .io_mainClk                                (io_mainClk                                                      ), //i
    .resetCtrl_systemReset                     (resetCtrl_systemReset                                           )  //i
  );
  Apb3Gpio system_gpioACtrl (
    .io_apb_PADDR          (system_gpioACtrl_io_apb_PADDR[3:0]  ), //i
    .io_apb_PSEL           (system_gpioACtrl_io_apb_PSEL        ), //i
    .io_apb_PENABLE        (system_apbBridge_io_apb_PENABLE     ), //i
    .io_apb_PREADY         (system_gpioACtrl_io_apb_PREADY      ), //o
    .io_apb_PWRITE         (system_apbBridge_io_apb_PWRITE      ), //i
    .io_apb_PWDATA         (system_apbBridge_io_apb_PWDATA[31:0]), //i
    .io_apb_PRDATA         (system_gpioACtrl_io_apb_PRDATA[31:0]), //o
    .io_apb_PSLVERROR      (system_gpioACtrl_io_apb_PSLVERROR   ), //o
    .io_gpio_read          (io_gpioA_read                       ), //i
    .io_gpio_write         (system_gpioACtrl_io_gpio_write      ), //o
    .io_gpio_writeEnable   (system_gpioACtrl_io_gpio_writeEnable), //o
    .io_value              (system_gpioACtrl_io_value           ), //o
    .io_mainClk            (io_mainClk                          ), //i
    .resetCtrl_systemReset (resetCtrl_systemReset               )  //i
  );
  MuraxCompactTimer system_timer (
    .io_apb_PADDR          (system_timer_io_apb_PADDR[4:0]      ), //i
    .io_apb_PSEL           (system_timer_io_apb_PSEL            ), //i
    .io_apb_PENABLE        (system_apbBridge_io_apb_PENABLE     ), //i
    .io_apb_PREADY         (system_timer_io_apb_PREADY          ), //o
    .io_apb_PWRITE         (system_apbBridge_io_apb_PWRITE      ), //i
    .io_apb_PWDATA         (system_apbBridge_io_apb_PWDATA[31:0]), //i
    .io_apb_PRDATA         (system_timer_io_apb_PRDATA[31:0]    ), //o
    .io_apb_PSLVERROR      (system_timer_io_apb_PSLVERROR       ), //o
    .io_cycleCount         (system_timer_io_cycleCount[31:0]    ), //o
    .io_mainClk            (io_mainClk                          ), //i
    .resetCtrl_systemReset (resetCtrl_systemReset               )  //i
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut (
    .I0 (gowinLut_I0    ), //i
    .I1 (gowinLut_I1    ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_I3    ), //i
    .F  (gowinLut_F     )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_1 (
    .I0 (gowinLut_1_I0  ), //i
    .I1 (gowinLut_1_I1  ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_1_I3  ), //i
    .F  (gowinLut_1_F   )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_2 (
    .I0 (gowinLut_2_I0  ), //i
    .I1 (gowinLut_2_I1  ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_2_I3  ), //i
    .F  (gowinLut_2_F   )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_3 (
    .I0 (gowinLut_3_I0  ), //i
    .I1 (gowinLut_3_I1  ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_3_I3  ), //i
    .F  (gowinLut_3_F   )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_4 (
    .I0 (gowinLut_4_I0  ), //i
    .I1 (gowinLut_4_I1  ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_4_I3  ), //i
    .F  (gowinLut_4_F   )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_5 (
    .I0 (gowinLut_5_I0  ), //i
    .I1 (gowinLut_5_I1  ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_5_I3  ), //i
    .F  (gowinLut_5_F   )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_6 (
    .I0 (gowinLut_6_I0  ), //i
    .I1 (gowinLut_6_I1  ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_6_I3  ), //i
    .F  (gowinLut_6_F   )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_7 (
    .I0 (gowinLut_7_I0  ), //i
    .I1 (gowinLut_7_I1  ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_7_I3  ), //i
    .F  (gowinLut_7_F   )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_8 (
    .I0 (gowinLut_8_I0  ), //i
    .I1 (gowinLut_8_I1  ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_8_I3  ), //i
    .F  (gowinLut_8_F   )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_9 (
    .I0 (gowinLut_9_I0  ), //i
    .I1 (gowinLut_9_I1  ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_9_I3  ), //i
    .F  (gowinLut_9_F   )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_10 (
    .I0 (gowinLut_10_I0 ), //i
    .I1 (gowinLut_10_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_10_I3 ), //i
    .F  (gowinLut_10_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_11 (
    .I0 (gowinLut_11_I0 ), //i
    .I1 (gowinLut_11_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_11_I3 ), //i
    .F  (gowinLut_11_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_12 (
    .I0 (gowinLut_12_I0 ), //i
    .I1 (gowinLut_12_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_12_I3 ), //i
    .F  (gowinLut_12_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_13 (
    .I0 (gowinLut_13_I0 ), //i
    .I1 (gowinLut_13_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_13_I3 ), //i
    .F  (gowinLut_13_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_14 (
    .I0 (gowinLut_14_I0 ), //i
    .I1 (gowinLut_14_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_14_I3 ), //i
    .F  (gowinLut_14_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_15 (
    .I0 (gowinLut_15_I0 ), //i
    .I1 (gowinLut_15_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_15_I3 ), //i
    .F  (gowinLut_15_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_16 (
    .I0 (gowinLut_16_I0 ), //i
    .I1 (gowinLut_16_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_16_I3 ), //i
    .F  (gowinLut_16_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_17 (
    .I0 (gowinLut_17_I0 ), //i
    .I1 (gowinLut_17_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_17_I3 ), //i
    .F  (gowinLut_17_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_18 (
    .I0 (gowinLut_18_I0 ), //i
    .I1 (gowinLut_18_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_18_I3 ), //i
    .F  (gowinLut_18_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_19 (
    .I0 (gowinLut_19_I0 ), //i
    .I1 (gowinLut_19_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_19_I3 ), //i
    .F  (gowinLut_19_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_20 (
    .I0 (gowinLut_20_I0 ), //i
    .I1 (gowinLut_20_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_20_I3 ), //i
    .F  (gowinLut_20_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_21 (
    .I0 (gowinLut_21_I0 ), //i
    .I1 (gowinLut_21_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_21_I3 ), //i
    .F  (gowinLut_21_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_22 (
    .I0 (gowinLut_22_I0 ), //i
    .I1 (gowinLut_22_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_22_I3 ), //i
    .F  (gowinLut_22_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_23 (
    .I0 (gowinLut_23_I0 ), //i
    .I1 (gowinLut_23_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_23_I3 ), //i
    .F  (gowinLut_23_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_24 (
    .I0 (gowinLut_24_I0 ), //i
    .I1 (gowinLut_24_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_24_I3 ), //i
    .F  (gowinLut_24_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_25 (
    .I0 (gowinLut_25_I0 ), //i
    .I1 (gowinLut_25_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_25_I3 ), //i
    .F  (gowinLut_25_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_26 (
    .I0 (gowinLut_26_I0 ), //i
    .I1 (gowinLut_26_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_26_I3 ), //i
    .F  (gowinLut_26_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_27 (
    .I0 (gowinLut_27_I0 ), //i
    .I1 (gowinLut_27_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_27_I3 ), //i
    .F  (gowinLut_27_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_28 (
    .I0 (gowinLut_28_I0 ), //i
    .I1 (gowinLut_28_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_28_I3 ), //i
    .F  (gowinLut_28_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_29 (
    .I0 (gowinLut_29_I0 ), //i
    .I1 (gowinLut_29_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_29_I3 ), //i
    .F  (gowinLut_29_F  )  //o
  );
  LUT4 #(
    .INIT (16'hf444)
  ) gowinLut_30 (
    .I0 (gowinLut_30_I0 ), //i
    .I1 (gowinLut_30_I1 ), //i
    .I2 (system_tickRead), //i
    .I3 (gowinLut_30_I3 ), //i
    .F  (gowinLut_30_F  )  //o
  );
  MUX2_LUT5 wideMux_32 (
    .I0 (wideMux_32_I0    ), //i
    .I1 (wideMux_32_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_32_O     )  //o
  );
  MUX2_LUT5 wideMux_33 (
    .I0 (wideMux_33_I0    ), //i
    .I1 (wideMux_33_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_33_O     )  //o
  );
  MUX2_LUT5 wideMux_34 (
    .I0 (wideMux_34_I0    ), //i
    .I1 (wideMux_34_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_34_O     )  //o
  );
  MUX2_LUT5 wideMux_35 (
    .I0 (wideMux_35_I0    ), //i
    .I1 (wideMux_35_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_35_O     )  //o
  );
  MUX2_LUT5 wideMux_36 (
    .I0 (wideMux_36_I0    ), //i
    .I1 (wideMux_36_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_36_O     )  //o
  );
  MUX2_LUT5 wideMux_37 (
    .I0 (wideMux_37_I0    ), //i
    .I1 (wideMux_37_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_37_O     )  //o
  );
  MUX2_LUT5 wideMux_38 (
    .I0 (wideMux_38_I0    ), //i
    .I1 (wideMux_38_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_38_O     )  //o
  );
  MUX2_LUT5 wideMux_39 (
    .I0 (wideMux_39_I0    ), //i
    .I1 (wideMux_39_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_39_O     )  //o
  );
  MUX2_LUT5 wideMux_40 (
    .I0 (wideMux_40_I0    ), //i
    .I1 (wideMux_40_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_40_O     )  //o
  );
  MUX2_LUT5 wideMux_41 (
    .I0 (wideMux_41_I0    ), //i
    .I1 (wideMux_41_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_41_O     )  //o
  );
  MUX2_LUT5 wideMux_42 (
    .I0 (wideMux_42_I0    ), //i
    .I1 (wideMux_42_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_42_O     )  //o
  );
  MUX2_LUT5 wideMux_43 (
    .I0 (wideMux_43_I0    ), //i
    .I1 (wideMux_43_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_43_O     )  //o
  );
  MUX2_LUT5 wideMux_44 (
    .I0 (wideMux_44_I0    ), //i
    .I1 (wideMux_44_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_44_O     )  //o
  );
  MUX2_LUT5 wideMux_45 (
    .I0 (wideMux_45_I0    ), //i
    .I1 (wideMux_45_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_45_O     )  //o
  );
  MUX2_LUT5 wideMux_46 (
    .I0 (wideMux_46_I0    ), //i
    .I1 (wideMux_46_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_46_O     )  //o
  );
  MUX2_LUT5 wideMux_47 (
    .I0 (wideMux_47_I0    ), //i
    .I1 (wideMux_47_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_47_O     )  //o
  );
  MUX2_LUT5 wideMux_48 (
    .I0 (wideMux_48_I0    ), //i
    .I1 (wideMux_48_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_48_O     )  //o
  );
  MUX2_LUT5 wideMux_49 (
    .I0 (wideMux_49_I0    ), //i
    .I1 (wideMux_49_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_49_O     )  //o
  );
  MUX2_LUT5 wideMux_50 (
    .I0 (wideMux_50_I0    ), //i
    .I1 (wideMux_50_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_50_O     )  //o
  );
  MUX2_LUT5 wideMux_51 (
    .I0 (wideMux_51_I0    ), //i
    .I1 (wideMux_51_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_51_O     )  //o
  );
  MUX2_LUT5 wideMux_52 (
    .I0 (wideMux_52_I0    ), //i
    .I1 (wideMux_52_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_52_O     )  //o
  );
  MUX2_LUT5 wideMux_53 (
    .I0 (wideMux_53_I0    ), //i
    .I1 (wideMux_53_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_53_O     )  //o
  );
  MUX2_LUT5 wideMux_54 (
    .I0 (wideMux_54_I0    ), //i
    .I1 (wideMux_54_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_54_O     )  //o
  );
  MUX2_LUT5 wideMux_55 (
    .I0 (wideMux_55_I0    ), //i
    .I1 (wideMux_55_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_55_O     )  //o
  );
  MUX2_LUT5 wideMux_56 (
    .I0 (wideMux_56_I0    ), //i
    .I1 (wideMux_56_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_56_O     )  //o
  );
  MUX2_LUT5 wideMux_57 (
    .I0 (wideMux_57_I0    ), //i
    .I1 (wideMux_57_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_57_O     )  //o
  );
  MUX2_LUT5 wideMux_58 (
    .I0 (wideMux_58_I0    ), //i
    .I1 (wideMux_58_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_58_O     )  //o
  );
  MUX2_LUT5 wideMux_59 (
    .I0 (wideMux_59_I0    ), //i
    .I1 (wideMux_59_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_59_O     )  //o
  );
  MUX2_LUT5 wideMux_60 (
    .I0 (wideMux_60_I0    ), //i
    .I1 (wideMux_60_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_60_O     )  //o
  );
  MUX2_LUT5 wideMux_61 (
    .I0 (wideMux_61_I0    ), //i
    .I1 (wideMux_61_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_61_O     )  //o
  );
  MUX2_LUT5 wideMux_62 (
    .I0 (wideMux_62_I0    ), //i
    .I1 (wideMux_62_I1    ), //i
    .S0 (system_loaderData), //i
    .O  (wideMux_62_O     )  //o
  );
  initial begin
    resetCtrl_delay = 6'h01;
  end

  assign resetCtrl_active = (|resetCtrl_delay[4 : 0]);
  assign resetCtrl_feedback = ((resetCtrl_delay[5] ^ resetCtrl_delay[4]) && resetCtrl_active);
  assign resetCtrl_mainClkResetUnbuffered = (|resetCtrl_delay);
  assign when_AreaSoC_l65 = io_asyncReset_buffercc_io_dataOut;
  assign system_timerInterrupt = 1'b0;
  assign system_externalInterrupt = 1'b0;
  assign system_cpu_debug_bus_cmd_payload_address = systemDebugger_1_io_mem_cmd_payload_address[7:0];
  assign debug_bus_cmd_fire = (systemDebugger_1_io_mem_cmd_valid && system_cpu_debug_bus_cmd_ready);
  assign io_jtag_tdo = jtagBridge_1_io_jtag_tdo;
  assign system_dataMaster_cmd_valid = system_cpu_dBus_cmd_valid;
  assign system_dataMaster_cmd_payload_write = system_cpu_dBus_cmd_payload_wr;
  assign system_dataMaster_cmd_payload_address = system_cpu_dBus_cmd_payload_address;
  assign system_dataMaster_cmd_payload_data = system_cpu_dBus_cmd_payload_data;
  always @(*) begin
    case(system_cpu_dBus_cmd_payload_size)
      2'b00 : begin
        _zz_system_dataMaster_cmd_payload_mask = 4'b0001;
      end
      2'b01 : begin
        _zz_system_dataMaster_cmd_payload_mask = 4'b0011;
      end
      default : begin
        _zz_system_dataMaster_cmd_payload_mask = 4'b1111;
      end
    endcase
  end

  assign system_dataMaster_cmd_payload_mask = (_zz_system_dataMaster_cmd_payload_mask <<< system_cpu_dBus_cmd_payload_address[1 : 0]);
  assign system_ramBus_cmd_ready = system_spRam_io_bus_cmd_ready;
  assign system_ramBus_rsp_valid = system_spRam_io_bus_rsp_valid;
  assign system_ramBus_rsp_payload_data = system_spRam_io_bus_rsp_payload_data;
  assign system_loaderAligned = (io_loaderAdr[1 : 0] == 2'b00);
  assign system_loaderData = io_loaderAdr[13];
  assign system_cpu_iBus_cmd_ready = (! io_loaderHold);
  assign system_fetchRamEnable = (system_cpu_iBus_cmd_valid && system_cpu_iBus_cmd_ready);
  assign system_instructionRam_io_loaderEnable = (((io_loaderHold && io_loaderCyc) && system_loaderAligned) && (! system_loaderData));
  assign system_ramBus_cmd_valid = (io_loaderHold ? ((io_loaderCyc && system_loaderAligned) && system_loaderData) : system_cpuRamBus_cmd_valid);
  assign system_ramBus_cmd_payload_address = (io_loaderHold ? io_loaderAdr : system_cpuRamBus_cmd_payload_address);
  assign wideMux_I0 = system_cpuRamBus_cmd_payload_data[0];
  assign wideMux_I1 = io_loaderDat[0];
  always @(*) begin
    system_ramBus_cmd_payload_data[0] = wideMux_O;
    system_ramBus_cmd_payload_data[1] = wideMux_1_O;
    system_ramBus_cmd_payload_data[2] = wideMux_2_O;
    system_ramBus_cmd_payload_data[3] = wideMux_3_O;
    system_ramBus_cmd_payload_data[4] = wideMux_4_O;
    system_ramBus_cmd_payload_data[5] = wideMux_5_O;
    system_ramBus_cmd_payload_data[6] = wideMux_6_O;
    system_ramBus_cmd_payload_data[7] = wideMux_7_O;
    system_ramBus_cmd_payload_data[8] = wideMux_8_O;
    system_ramBus_cmd_payload_data[9] = wideMux_9_O;
    system_ramBus_cmd_payload_data[10] = wideMux_10_O;
    system_ramBus_cmd_payload_data[11] = wideMux_11_O;
    system_ramBus_cmd_payload_data[12] = wideMux_12_O;
    system_ramBus_cmd_payload_data[13] = wideMux_13_O;
    system_ramBus_cmd_payload_data[14] = wideMux_14_O;
    system_ramBus_cmd_payload_data[15] = wideMux_15_O;
    system_ramBus_cmd_payload_data[16] = wideMux_16_O;
    system_ramBus_cmd_payload_data[17] = wideMux_17_O;
    system_ramBus_cmd_payload_data[18] = wideMux_18_O;
    system_ramBus_cmd_payload_data[19] = wideMux_19_O;
    system_ramBus_cmd_payload_data[20] = wideMux_20_O;
    system_ramBus_cmd_payload_data[21] = wideMux_21_O;
    system_ramBus_cmd_payload_data[22] = wideMux_22_O;
    system_ramBus_cmd_payload_data[23] = wideMux_23_O;
    system_ramBus_cmd_payload_data[24] = wideMux_24_O;
    system_ramBus_cmd_payload_data[25] = wideMux_25_O;
    system_ramBus_cmd_payload_data[26] = wideMux_26_O;
    system_ramBus_cmd_payload_data[27] = wideMux_27_O;
    system_ramBus_cmd_payload_data[28] = wideMux_28_O;
    system_ramBus_cmd_payload_data[29] = wideMux_29_O;
    system_ramBus_cmd_payload_data[30] = wideMux_30_O;
    system_ramBus_cmd_payload_data[31] = wideMux_31_O;
  end

  assign wideMux_1_I0 = system_cpuRamBus_cmd_payload_data[1];
  assign wideMux_1_I1 = io_loaderDat[1];
  assign wideMux_2_I0 = system_cpuRamBus_cmd_payload_data[2];
  assign wideMux_2_I1 = io_loaderDat[2];
  assign wideMux_3_I0 = system_cpuRamBus_cmd_payload_data[3];
  assign wideMux_3_I1 = io_loaderDat[3];
  assign wideMux_4_I0 = system_cpuRamBus_cmd_payload_data[4];
  assign wideMux_4_I1 = io_loaderDat[4];
  assign wideMux_5_I0 = system_cpuRamBus_cmd_payload_data[5];
  assign wideMux_5_I1 = io_loaderDat[5];
  assign wideMux_6_I0 = system_cpuRamBus_cmd_payload_data[6];
  assign wideMux_6_I1 = io_loaderDat[6];
  assign wideMux_7_I0 = system_cpuRamBus_cmd_payload_data[7];
  assign wideMux_7_I1 = io_loaderDat[7];
  assign wideMux_8_I0 = system_cpuRamBus_cmd_payload_data[8];
  assign wideMux_8_I1 = io_loaderDat[8];
  assign wideMux_9_I0 = system_cpuRamBus_cmd_payload_data[9];
  assign wideMux_9_I1 = io_loaderDat[9];
  assign wideMux_10_I0 = system_cpuRamBus_cmd_payload_data[10];
  assign wideMux_10_I1 = io_loaderDat[10];
  assign wideMux_11_I0 = system_cpuRamBus_cmd_payload_data[11];
  assign wideMux_11_I1 = io_loaderDat[11];
  assign wideMux_12_I0 = system_cpuRamBus_cmd_payload_data[12];
  assign wideMux_12_I1 = io_loaderDat[12];
  assign wideMux_13_I0 = system_cpuRamBus_cmd_payload_data[13];
  assign wideMux_13_I1 = io_loaderDat[13];
  assign wideMux_14_I0 = system_cpuRamBus_cmd_payload_data[14];
  assign wideMux_14_I1 = io_loaderDat[14];
  assign wideMux_15_I0 = system_cpuRamBus_cmd_payload_data[15];
  assign wideMux_15_I1 = io_loaderDat[15];
  assign wideMux_16_I0 = system_cpuRamBus_cmd_payload_data[16];
  assign wideMux_16_I1 = io_loaderDat[16];
  assign wideMux_17_I0 = system_cpuRamBus_cmd_payload_data[17];
  assign wideMux_17_I1 = io_loaderDat[17];
  assign wideMux_18_I0 = system_cpuRamBus_cmd_payload_data[18];
  assign wideMux_18_I1 = io_loaderDat[18];
  assign wideMux_19_I0 = system_cpuRamBus_cmd_payload_data[19];
  assign wideMux_19_I1 = io_loaderDat[19];
  assign wideMux_20_I0 = system_cpuRamBus_cmd_payload_data[20];
  assign wideMux_20_I1 = io_loaderDat[20];
  assign wideMux_21_I0 = system_cpuRamBus_cmd_payload_data[21];
  assign wideMux_21_I1 = io_loaderDat[21];
  assign wideMux_22_I0 = system_cpuRamBus_cmd_payload_data[22];
  assign wideMux_22_I1 = io_loaderDat[22];
  assign wideMux_23_I0 = system_cpuRamBus_cmd_payload_data[23];
  assign wideMux_23_I1 = io_loaderDat[23];
  assign wideMux_24_I0 = system_cpuRamBus_cmd_payload_data[24];
  assign wideMux_24_I1 = io_loaderDat[24];
  assign wideMux_25_I0 = system_cpuRamBus_cmd_payload_data[25];
  assign wideMux_25_I1 = io_loaderDat[25];
  assign wideMux_26_I0 = system_cpuRamBus_cmd_payload_data[26];
  assign wideMux_26_I1 = io_loaderDat[26];
  assign wideMux_27_I0 = system_cpuRamBus_cmd_payload_data[27];
  assign wideMux_27_I1 = io_loaderDat[27];
  assign wideMux_28_I0 = system_cpuRamBus_cmd_payload_data[28];
  assign wideMux_28_I1 = io_loaderDat[28];
  assign wideMux_29_I0 = system_cpuRamBus_cmd_payload_data[29];
  assign wideMux_29_I1 = io_loaderDat[29];
  assign wideMux_30_I0 = system_cpuRamBus_cmd_payload_data[30];
  assign wideMux_30_I1 = io_loaderDat[30];
  assign wideMux_31_I0 = system_cpuRamBus_cmd_payload_data[31];
  assign wideMux_31_I1 = io_loaderDat[31];
  assign system_ramBus_cmd_payload_mask = (io_loaderHold ? io_loaderSel : system_cpuRamBus_cmd_payload_mask);
  assign system_ramBus_cmd_payload_write = (io_loaderHold ? io_loaderWe : system_cpuRamBus_cmd_payload_write);
  assign system_cpuRamBus_cmd_ready = ((! io_loaderHold) && system_ramBus_cmd_ready);
  assign system_cpuRamBus_rsp_valid = ((! io_loaderHold) && system_ramBus_rsp_valid);
  assign system_cpuRamBus_rsp_payload_data = system_ramBus_rsp_payload_data;
  assign system_apbCmdBus_cmd_ready = system_apbBridge_io_pipelinedMemoryBus_cmd_ready;
  assign system_bridgeDevice = system_apbCmdBus_cmd_payload_address[30 : 28];
  assign system_apbBridge_io_pipelinedMemoryBus_cmd_payload_address = {{{24'h0,system_bridgeDevice},system_apbCmdBus_cmd_payload_address[4 : 2]},2'b00};
  assign system_apbCmdBus_rsp_valid = system_apbBridge_io_pipelinedMemoryBus_rsp_valid;
  assign io_gpioA_write = system_gpioACtrl_io_gpio_write;
  assign io_gpioA_writeEnable = system_gpioACtrl_io_gpio_writeEnable;
  assign io_debugMailbox = 40'h0;
  assign system_deviceId = system_apbBridge_io_apb_PADDR[7 : 5];
  assign system_regIndex = system_apbBridge_io_apb_PADDR[4 : 2];
  assign system_gpioSel = ((system_apbBridge_io_apb_PSEL[0] && (system_deviceId == 3'b111)) && (system_regIndex <= 3'b010));
  assign system_timerSel = ((system_apbBridge_io_apb_PSEL[0] && (system_deviceId == 3'b110)) && ((system_regIndex == 3'b000) || (system_regIndex == 3'b110)));
  assign system_gpioACtrl_io_apb_PADDR = _zz_io_apb_PADDR[3:0];
  assign system_gpioACtrl_io_apb_PSEL[0] = system_gpioSel;
  assign system_timer_io_apb_PADDR = (system_apbBridge_io_apb_PADDR[4 : 0] & 5'h1c);
  assign system_timer_io_apb_PSEL[0] = system_timerSel;
  assign system_apbBridge_io_apb_PRDATA = (system_timerSel ? system_timer_io_apb_PRDATA : (system_gpioSel ? system_gpioACtrl_io_apb_PRDATA : 32'h0));
  assign system_apbCmdBus_rsp_payload_data = ((system_cycles ? system_timer_io_cycleCount : 32'h0) | _zz_system_apbCmdBus_rsp_payload_data);
  assign system_apbBridge_io_apb_PREADY = (system_gpioSel ? system_gpioACtrl_io_apb_PREADY : (system_timerSel ? system_timer_io_apb_PREADY : 1'b1));
  assign system_apbBridge_io_apb_PSLVERROR = (((system_gpioSel && system_gpioACtrl_io_apb_PSLVERROR) || (system_timerSel && system_timer_io_apb_PSLVERROR)) || (system_apbBridge_io_apb_PSEL[0] && (! (system_gpioSel || system_timerSel))));
  always @(*) begin
    system_maskedHits[0] = ((system_dataMaster_cmd_payload_address & 32'h80003000) == 32'h00002000);
    system_maskedHits[1] = ((system_dataMaster_cmd_payload_address[31] && system_dataMaster_cmd_payload_address[30]) && (system_dataMaster_cmd_payload_address[29] || system_dataMaster_cmd_payload_address[28]));
  end

  assign system_cpuRamBus_cmd_payload_write = system_dataMaster_cmd_payload_write;
  assign system_cpuRamBus_cmd_payload_address = system_dataMaster_cmd_payload_address;
  assign system_cpuRamBus_cmd_payload_data = system_dataMaster_cmd_payload_data;
  assign system_cpuRamBus_cmd_payload_mask = system_dataMaster_cmd_payload_mask;
  assign system_apbCmdBus_cmd_payload_write = system_dataMaster_cmd_payload_write;
  assign system_apbCmdBus_cmd_payload_address = system_dataMaster_cmd_payload_address;
  assign system_apbCmdBus_cmd_payload_data = system_dataMaster_cmd_payload_data;
  assign system_apbCmdBus_cmd_payload_mask = system_dataMaster_cmd_payload_mask;
  assign system_dataMaster_cmd_fire = (system_dataMaster_cmd_valid && system_dataMaster_cmd_ready);
  assign system_dataMaster_cmd_ready = ((! io_loaderHold) && ((! system_maskedHits[1]) || system_apbCmdBus_cmd_ready));
  assign system_cpuRamBus_cmd_valid = ((system_dataMaster_cmd_valid && system_maskedHits[0]) && (! io_loaderHold));
  assign system_apbCmdBus_cmd_valid = ((system_dataMaster_cmd_valid && system_maskedHits[1]) && (! io_loaderHold));
  assign system_dataMaster_rsp_valid = system_readPending;
  assign system_ramRead = (! system_apbCmdBus_rsp_valid);
  assign system_tickRead = (system_cycles && (! system_ramRead));
  always @(*) begin
    system_readWord[0] = (system_ramRead ? system_cpuRamBus_rsp_payload_data[0] : system_apbCmdBus_rsp_payload_data[0]);
    system_readWord[1] = gowinLut_F;
    system_readWord[2] = gowinLut_1_F;
    system_readWord[3] = gowinLut_2_F;
    system_readWord[4] = gowinLut_3_F;
    system_readWord[5] = gowinLut_4_F;
    system_readWord[6] = gowinLut_5_F;
    system_readWord[7] = gowinLut_6_F;
    system_readWord[8] = gowinLut_7_F;
    system_readWord[9] = gowinLut_8_F;
    system_readWord[10] = gowinLut_9_F;
    system_readWord[11] = gowinLut_10_F;
    system_readWord[12] = gowinLut_11_F;
    system_readWord[13] = gowinLut_12_F;
    system_readWord[14] = gowinLut_13_F;
    system_readWord[15] = gowinLut_14_F;
    system_readWord[16] = gowinLut_15_F;
    system_readWord[17] = gowinLut_16_F;
    system_readWord[18] = gowinLut_17_F;
    system_readWord[19] = gowinLut_18_F;
    system_readWord[20] = gowinLut_19_F;
    system_readWord[21] = gowinLut_20_F;
    system_readWord[22] = gowinLut_21_F;
    system_readWord[23] = gowinLut_22_F;
    system_readWord[24] = gowinLut_23_F;
    system_readWord[25] = gowinLut_24_F;
    system_readWord[26] = gowinLut_25_F;
    system_readWord[27] = gowinLut_26_F;
    system_readWord[28] = gowinLut_27_F;
    system_readWord[29] = gowinLut_28_F;
    system_readWord[30] = gowinLut_29_F;
    system_readWord[31] = gowinLut_30_F;
  end

  assign gowinLut_I0 = (! system_ramRead);
  assign gowinLut_I1 = system_cpuRamBus_rsp_payload_data[1];
  assign gowinLut_I3 = system_timer_io_cycleCount[1];
  assign gowinLut_1_I0 = (! system_ramRead);
  assign gowinLut_1_I1 = system_cpuRamBus_rsp_payload_data[2];
  assign gowinLut_1_I3 = system_timer_io_cycleCount[2];
  assign gowinLut_2_I0 = (! system_ramRead);
  assign gowinLut_2_I1 = system_cpuRamBus_rsp_payload_data[3];
  assign gowinLut_2_I3 = system_timer_io_cycleCount[3];
  assign gowinLut_3_I0 = (! system_ramRead);
  assign gowinLut_3_I1 = system_cpuRamBus_rsp_payload_data[4];
  assign gowinLut_3_I3 = system_timer_io_cycleCount[4];
  assign gowinLut_4_I0 = (! system_ramRead);
  assign gowinLut_4_I1 = system_cpuRamBus_rsp_payload_data[5];
  assign gowinLut_4_I3 = system_timer_io_cycleCount[5];
  assign gowinLut_5_I0 = (! system_ramRead);
  assign gowinLut_5_I1 = system_cpuRamBus_rsp_payload_data[6];
  assign gowinLut_5_I3 = system_timer_io_cycleCount[6];
  assign gowinLut_6_I0 = (! system_ramRead);
  assign gowinLut_6_I1 = system_cpuRamBus_rsp_payload_data[7];
  assign gowinLut_6_I3 = system_timer_io_cycleCount[7];
  assign gowinLut_7_I0 = (! system_ramRead);
  assign gowinLut_7_I1 = system_cpuRamBus_rsp_payload_data[8];
  assign gowinLut_7_I3 = system_timer_io_cycleCount[8];
  assign gowinLut_8_I0 = (! system_ramRead);
  assign gowinLut_8_I1 = system_cpuRamBus_rsp_payload_data[9];
  assign gowinLut_8_I3 = system_timer_io_cycleCount[9];
  assign gowinLut_9_I0 = (! system_ramRead);
  assign gowinLut_9_I1 = system_cpuRamBus_rsp_payload_data[10];
  assign gowinLut_9_I3 = system_timer_io_cycleCount[10];
  assign gowinLut_10_I0 = (! system_ramRead);
  assign gowinLut_10_I1 = system_cpuRamBus_rsp_payload_data[11];
  assign gowinLut_10_I3 = system_timer_io_cycleCount[11];
  assign gowinLut_11_I0 = (! system_ramRead);
  assign gowinLut_11_I1 = system_cpuRamBus_rsp_payload_data[12];
  assign gowinLut_11_I3 = system_timer_io_cycleCount[12];
  assign gowinLut_12_I0 = (! system_ramRead);
  assign gowinLut_12_I1 = system_cpuRamBus_rsp_payload_data[13];
  assign gowinLut_12_I3 = system_timer_io_cycleCount[13];
  assign gowinLut_13_I0 = (! system_ramRead);
  assign gowinLut_13_I1 = system_cpuRamBus_rsp_payload_data[14];
  assign gowinLut_13_I3 = system_timer_io_cycleCount[14];
  assign gowinLut_14_I0 = (! system_ramRead);
  assign gowinLut_14_I1 = system_cpuRamBus_rsp_payload_data[15];
  assign gowinLut_14_I3 = system_timer_io_cycleCount[15];
  assign gowinLut_15_I0 = (! system_ramRead);
  assign gowinLut_15_I1 = system_cpuRamBus_rsp_payload_data[16];
  assign gowinLut_15_I3 = system_timer_io_cycleCount[16];
  assign gowinLut_16_I0 = (! system_ramRead);
  assign gowinLut_16_I1 = system_cpuRamBus_rsp_payload_data[17];
  assign gowinLut_16_I3 = system_timer_io_cycleCount[17];
  assign gowinLut_17_I0 = (! system_ramRead);
  assign gowinLut_17_I1 = system_cpuRamBus_rsp_payload_data[18];
  assign gowinLut_17_I3 = system_timer_io_cycleCount[18];
  assign gowinLut_18_I0 = (! system_ramRead);
  assign gowinLut_18_I1 = system_cpuRamBus_rsp_payload_data[19];
  assign gowinLut_18_I3 = system_timer_io_cycleCount[19];
  assign gowinLut_19_I0 = (! system_ramRead);
  assign gowinLut_19_I1 = system_cpuRamBus_rsp_payload_data[20];
  assign gowinLut_19_I3 = system_timer_io_cycleCount[20];
  assign gowinLut_20_I0 = (! system_ramRead);
  assign gowinLut_20_I1 = system_cpuRamBus_rsp_payload_data[21];
  assign gowinLut_20_I3 = system_timer_io_cycleCount[21];
  assign gowinLut_21_I0 = (! system_ramRead);
  assign gowinLut_21_I1 = system_cpuRamBus_rsp_payload_data[22];
  assign gowinLut_21_I3 = system_timer_io_cycleCount[22];
  assign gowinLut_22_I0 = (! system_ramRead);
  assign gowinLut_22_I1 = system_cpuRamBus_rsp_payload_data[23];
  assign gowinLut_22_I3 = system_timer_io_cycleCount[23];
  assign gowinLut_23_I0 = (! system_ramRead);
  assign gowinLut_23_I1 = system_cpuRamBus_rsp_payload_data[24];
  assign gowinLut_23_I3 = system_timer_io_cycleCount[24];
  assign gowinLut_24_I0 = (! system_ramRead);
  assign gowinLut_24_I1 = system_cpuRamBus_rsp_payload_data[25];
  assign gowinLut_24_I3 = system_timer_io_cycleCount[25];
  assign gowinLut_25_I0 = (! system_ramRead);
  assign gowinLut_25_I1 = system_cpuRamBus_rsp_payload_data[26];
  assign gowinLut_25_I3 = system_timer_io_cycleCount[26];
  assign gowinLut_26_I0 = (! system_ramRead);
  assign gowinLut_26_I1 = system_cpuRamBus_rsp_payload_data[27];
  assign gowinLut_26_I3 = system_timer_io_cycleCount[27];
  assign gowinLut_27_I0 = (! system_ramRead);
  assign gowinLut_27_I1 = system_cpuRamBus_rsp_payload_data[28];
  assign gowinLut_27_I3 = system_timer_io_cycleCount[28];
  assign gowinLut_28_I0 = (! system_ramRead);
  assign gowinLut_28_I1 = system_cpuRamBus_rsp_payload_data[29];
  assign gowinLut_28_I3 = system_timer_io_cycleCount[29];
  assign gowinLut_29_I0 = (! system_ramRead);
  assign gowinLut_29_I1 = system_cpuRamBus_rsp_payload_data[30];
  assign gowinLut_29_I3 = system_timer_io_cycleCount[30];
  assign gowinLut_30_I0 = (! system_ramRead);
  assign gowinLut_30_I1 = system_cpuRamBus_rsp_payload_data[31];
  assign gowinLut_30_I3 = system_timer_io_cycleCount[31];
  assign system_dataMaster_rsp_payload_data = system_readWord;
  always @(*) begin
    io_loaderRdt[0] = (system_loaderData ? system_readWord[0] : system_instructionRam_io_loaderRead[0]);
    io_loaderRdt[1] = wideMux_32_O;
    io_loaderRdt[2] = wideMux_33_O;
    io_loaderRdt[3] = wideMux_34_O;
    io_loaderRdt[4] = wideMux_35_O;
    io_loaderRdt[5] = wideMux_36_O;
    io_loaderRdt[6] = wideMux_37_O;
    io_loaderRdt[7] = wideMux_38_O;
    io_loaderRdt[8] = wideMux_39_O;
    io_loaderRdt[9] = wideMux_40_O;
    io_loaderRdt[10] = wideMux_41_O;
    io_loaderRdt[11] = wideMux_42_O;
    io_loaderRdt[12] = wideMux_43_O;
    io_loaderRdt[13] = wideMux_44_O;
    io_loaderRdt[14] = wideMux_45_O;
    io_loaderRdt[15] = wideMux_46_O;
    io_loaderRdt[16] = wideMux_47_O;
    io_loaderRdt[17] = wideMux_48_O;
    io_loaderRdt[18] = wideMux_49_O;
    io_loaderRdt[19] = wideMux_50_O;
    io_loaderRdt[20] = wideMux_51_O;
    io_loaderRdt[21] = wideMux_52_O;
    io_loaderRdt[22] = wideMux_53_O;
    io_loaderRdt[23] = wideMux_54_O;
    io_loaderRdt[24] = wideMux_55_O;
    io_loaderRdt[25] = wideMux_56_O;
    io_loaderRdt[26] = wideMux_57_O;
    io_loaderRdt[27] = wideMux_58_O;
    io_loaderRdt[28] = wideMux_59_O;
    io_loaderRdt[29] = wideMux_60_O;
    io_loaderRdt[30] = wideMux_61_O;
    io_loaderRdt[31] = wideMux_62_O;
  end

  assign wideMux_32_I0 = system_instructionRam_io_loaderRead[1];
  assign wideMux_32_I1 = system_readWord[1];
  assign wideMux_33_I0 = system_instructionRam_io_loaderRead[2];
  assign wideMux_33_I1 = system_readWord[2];
  assign wideMux_34_I0 = system_instructionRam_io_loaderRead[3];
  assign wideMux_34_I1 = system_readWord[3];
  assign wideMux_35_I0 = system_instructionRam_io_loaderRead[4];
  assign wideMux_35_I1 = system_readWord[4];
  assign wideMux_36_I0 = system_instructionRam_io_loaderRead[5];
  assign wideMux_36_I1 = system_readWord[5];
  assign wideMux_37_I0 = system_instructionRam_io_loaderRead[6];
  assign wideMux_37_I1 = system_readWord[6];
  assign wideMux_38_I0 = system_instructionRam_io_loaderRead[7];
  assign wideMux_38_I1 = system_readWord[7];
  assign wideMux_39_I0 = system_instructionRam_io_loaderRead[8];
  assign wideMux_39_I1 = system_readWord[8];
  assign wideMux_40_I0 = system_instructionRam_io_loaderRead[9];
  assign wideMux_40_I1 = system_readWord[9];
  assign wideMux_41_I0 = system_instructionRam_io_loaderRead[10];
  assign wideMux_41_I1 = system_readWord[10];
  assign wideMux_42_I0 = system_instructionRam_io_loaderRead[11];
  assign wideMux_42_I1 = system_readWord[11];
  assign wideMux_43_I0 = system_instructionRam_io_loaderRead[12];
  assign wideMux_43_I1 = system_readWord[12];
  assign wideMux_44_I0 = system_instructionRam_io_loaderRead[13];
  assign wideMux_44_I1 = system_readWord[13];
  assign wideMux_45_I0 = system_instructionRam_io_loaderRead[14];
  assign wideMux_45_I1 = system_readWord[14];
  assign wideMux_46_I0 = system_instructionRam_io_loaderRead[15];
  assign wideMux_46_I1 = system_readWord[15];
  assign wideMux_47_I0 = system_instructionRam_io_loaderRead[16];
  assign wideMux_47_I1 = system_readWord[16];
  assign wideMux_48_I0 = system_instructionRam_io_loaderRead[17];
  assign wideMux_48_I1 = system_readWord[17];
  assign wideMux_49_I0 = system_instructionRam_io_loaderRead[18];
  assign wideMux_49_I1 = system_readWord[18];
  assign wideMux_50_I0 = system_instructionRam_io_loaderRead[19];
  assign wideMux_50_I1 = system_readWord[19];
  assign wideMux_51_I0 = system_instructionRam_io_loaderRead[20];
  assign wideMux_51_I1 = system_readWord[20];
  assign wideMux_52_I0 = system_instructionRam_io_loaderRead[21];
  assign wideMux_52_I1 = system_readWord[21];
  assign wideMux_53_I0 = system_instructionRam_io_loaderRead[22];
  assign wideMux_53_I1 = system_readWord[22];
  assign wideMux_54_I0 = system_instructionRam_io_loaderRead[23];
  assign wideMux_54_I1 = system_readWord[23];
  assign wideMux_55_I0 = system_instructionRam_io_loaderRead[24];
  assign wideMux_55_I1 = system_readWord[24];
  assign wideMux_56_I0 = system_instructionRam_io_loaderRead[25];
  assign wideMux_56_I1 = system_readWord[25];
  assign wideMux_57_I0 = system_instructionRam_io_loaderRead[26];
  assign wideMux_57_I1 = system_readWord[26];
  assign wideMux_58_I0 = system_instructionRam_io_loaderRead[27];
  assign wideMux_58_I1 = system_readWord[27];
  assign wideMux_59_I0 = system_instructionRam_io_loaderRead[28];
  assign wideMux_59_I1 = system_readWord[28];
  assign wideMux_60_I0 = system_instructionRam_io_loaderRead[29];
  assign wideMux_60_I1 = system_readWord[29];
  assign wideMux_61_I0 = system_instructionRam_io_loaderRead[30];
  assign wideMux_61_I1 = system_readWord[30];
  assign wideMux_62_I0 = system_instructionRam_io_loaderRead[31];
  assign wideMux_62_I1 = system_readWord[31];
  assign io_debugPc = {16'h0,system_cpu__zz_io_debugPc};
  always @(posedge io_mainClk) begin
    resetCtrl_delay <= {resetCtrl_delay[4 : 0],resetCtrl_feedback};
    if(when_AreaSoC_l65) begin
      resetCtrl_delay <= 6'h01;
    end
  end

  always @(posedge io_mainClk) begin
    resetCtrl_mainClkReset <= resetCtrl_mainClkResetUnbuffered;
    resetCtrl_systemReset <= resetCtrl_mainClkResetUnbuffered;
    if(debug_resetOut_regNext) begin
      resetCtrl_systemReset <= 1'b1;
    end
  end

  always @(posedge io_mainClk) begin
    debug_resetOut_regNext <= system_cpu_debug_resetOut;
  end

  always @(posedge io_mainClk or posedge resetCtrl_mainClkReset) begin
    if(resetCtrl_mainClkReset) begin
      debug_bus_cmd_fire_regNext <= 1'b0;
    end else begin
      debug_bus_cmd_fire_regNext <= debug_bus_cmd_fire;
    end
  end

  always @(posedge io_mainClk or posedge resetCtrl_systemReset) begin
    if(resetCtrl_systemReset) begin
      system_instructionRspValid <= 1'b0;
      system_readPending <= 1'b0;
    end else begin
      system_instructionRspValid <= system_fetchRamEnable;
      system_readPending <= (system_dataMaster_cmd_fire && (! system_dataMaster_cmd_payload_write));
    end
  end

  always @(posedge io_mainClk) begin
    system_cycles <= ((system_deviceId == 3'b110) && (system_regIndex == 3'b110));
    system_gpio <= (system_gpioSel && system_gpioACtrl_io_apb_PRDATA[0]);
  end


endmodule

module MuraxCompactTimer (
  input  wire [4:0]    io_apb_PADDR,
  input  wire [0:0]    io_apb_PSEL,
  input  wire          io_apb_PENABLE,
  output wire          io_apb_PREADY,
  input  wire          io_apb_PWRITE,
  input  wire [31:0]   io_apb_PWDATA,
  output wire [31:0]   io_apb_PRDATA,
  output wire          io_apb_PSLVERROR,
  output wire [31:0]   io_cycleCount,
  input  wire          io_mainClk,
  input  wire          resetCtrl_systemReset
);

  wire                access_1;
  wire                command;
  wire                start;
  reg                 running;
  reg        [31:0]   counter;

  assign access_1 = (io_apb_PSEL[0] && io_apb_PENABLE);
  assign command = (access_1 && io_apb_PWRITE);
  assign start = (command && (io_apb_PADDR == 5'h0));
  assign io_cycleCount = counter;
  assign io_apb_PRDATA = ((io_apb_PADDR == 5'h18) ? counter : 32'h0);
  assign io_apb_PREADY = 1'b1;
  assign io_apb_PSLVERROR = 1'b0;
  always @(posedge io_mainClk or posedge resetCtrl_systemReset) begin
    if(resetCtrl_systemReset) begin
      running <= 1'b0;
    end else begin
      if(start) begin
        running <= 1'b1;
      end
    end
  end

  always @(posedge io_mainClk) begin
    if(resetCtrl_systemReset) begin
      counter <= 32'h0;
    end else begin
      if(start) begin
        counter <= 32'h0;
      end else begin
        if(running) begin
          counter <= (counter + 32'h00000001);
        end
      end
    end
  end


endmodule

module Apb3Gpio (
  input  wire [3:0]    io_apb_PADDR,
  input  wire [0:0]    io_apb_PSEL,
  input  wire          io_apb_PENABLE,
  output wire          io_apb_PREADY,
  input  wire          io_apb_PWRITE,
  input  wire [31:0]   io_apb_PWDATA,
  output reg  [31:0]   io_apb_PRDATA,
  output wire          io_apb_PSLVERROR,
  input  wire [0:0]    io_gpio_read,
  output wire [0:0]    io_gpio_write,
  output wire [0:0]    io_gpio_writeEnable,
  output wire [0:0]    io_value,
  input  wire          io_mainClk,
  input  wire          resetCtrl_systemReset
);

  wire       [0:0]    io_gpio_read_buffercc_io_dataOut;
  wire                ctrl_readErrorFlag;
  wire                ctrl_writeErrorFlag;
  wire                ctrl_askWrite;
  wire                ctrl_askRead;
  wire                ctrl_doWrite;
  wire                ctrl_doRead;
  reg        [0:0]    io_gpio_write_driver;
  reg        [0:0]    io_gpio_writeEnable_driver;

  (* keep_hierarchy = "TRUE" *) BufferCC_1 io_gpio_read_buffercc (
    .io_dataIn             (io_gpio_read                    ), //i
    .io_dataOut            (io_gpio_read_buffercc_io_dataOut), //o
    .io_mainClk            (io_mainClk                      ), //i
    .resetCtrl_systemReset (resetCtrl_systemReset           )  //i
  );
  assign io_value = io_gpio_read_buffercc_io_dataOut;
  assign ctrl_readErrorFlag = 1'b0;
  assign ctrl_writeErrorFlag = 1'b0;
  assign io_apb_PREADY = 1'b1;
  always @(*) begin
    io_apb_PRDATA = 32'h0;
    case(io_apb_PADDR)
      4'b0000 : begin
        io_apb_PRDATA[0 : 0] = io_value;
      end
      4'b0100 : begin
        io_apb_PRDATA[0 : 0] = io_gpio_write_driver;
      end
      4'b1000 : begin
        io_apb_PRDATA[0 : 0] = io_gpio_writeEnable_driver;
      end
      default : begin
      end
    endcase
  end

  assign ctrl_askWrite = ((io_apb_PSEL[0] && io_apb_PENABLE) && io_apb_PWRITE);
  assign ctrl_askRead = ((io_apb_PSEL[0] && io_apb_PENABLE) && (! io_apb_PWRITE));
  assign ctrl_doWrite = (((io_apb_PSEL[0] && io_apb_PENABLE) && io_apb_PREADY) && io_apb_PWRITE);
  assign ctrl_doRead = (((io_apb_PSEL[0] && io_apb_PENABLE) && io_apb_PREADY) && (! io_apb_PWRITE));
  assign io_apb_PSLVERROR = ((ctrl_doWrite && ctrl_writeErrorFlag) || (ctrl_doRead && ctrl_readErrorFlag));
  assign io_gpio_write = io_gpio_write_driver;
  assign io_gpio_writeEnable = io_gpio_writeEnable_driver;
  always @(posedge io_mainClk or posedge resetCtrl_systemReset) begin
    if(resetCtrl_systemReset) begin
      io_gpio_writeEnable_driver <= 1'b0;
    end else begin
      case(io_apb_PADDR)
        4'b1000 : begin
          if(ctrl_doWrite) begin
            io_gpio_writeEnable_driver <= io_apb_PWDATA[0 : 0];
          end
        end
        default : begin
        end
      endcase
    end
  end

  always @(posedge io_mainClk) begin
    case(io_apb_PADDR)
      4'b0100 : begin
        if(ctrl_doWrite) begin
          io_gpio_write_driver <= io_apb_PWDATA[0 : 0];
        end
      end
      default : begin
      end
    endcase
  end


endmodule

module DirectApbBridge (
  input  wire          io_pipelinedMemoryBus_cmd_valid,
  output wire          io_pipelinedMemoryBus_cmd_ready,
  input  wire          io_pipelinedMemoryBus_cmd_payload_write,
  input  wire [31:0]   io_pipelinedMemoryBus_cmd_payload_address,
  input  wire [31:0]   io_pipelinedMemoryBus_cmd_payload_data,
  input  wire [3:0]    io_pipelinedMemoryBus_cmd_payload_mask,
  output wire          io_pipelinedMemoryBus_rsp_valid,
  output wire [31:0]   io_pipelinedMemoryBus_rsp_payload_data,
  output wire [7:0]    io_apb_PADDR,
  output wire [0:0]    io_apb_PSEL,
  output wire          io_apb_PENABLE,
  input  wire          io_apb_PREADY,
  output wire          io_apb_PWRITE,
  output wire [31:0]   io_apb_PWDATA,
  input  wire [31:0]   io_apb_PRDATA,
  input  wire          io_apb_PSLVERROR,
  input  wire          io_mainClk,
  input  wire          resetCtrl_systemReset
);

  reg                 access_1;
  wire                when_DirectApbBridge_l16;
  wire                when_DirectApbBridge_l19;
  wire                io_pipelinedMemoryBus_cmd_fire;
  wire                readFire;
  reg                 readFire_regNext;
  reg        [31:0]   response;

  assign when_DirectApbBridge_l16 = (! access_1);
  assign when_DirectApbBridge_l19 = (io_apb_PREADY || (! io_pipelinedMemoryBus_cmd_valid));
  assign io_apb_PSEL[0] = io_pipelinedMemoryBus_cmd_valid;
  assign io_apb_PENABLE = access_1;
  assign io_apb_PADDR = io_pipelinedMemoryBus_cmd_payload_address[7 : 0];
  assign io_apb_PWRITE = io_pipelinedMemoryBus_cmd_payload_write;
  assign io_apb_PWDATA = io_pipelinedMemoryBus_cmd_payload_data;
  assign io_pipelinedMemoryBus_cmd_ready = (access_1 && io_apb_PREADY);
  assign io_pipelinedMemoryBus_cmd_fire = (io_pipelinedMemoryBus_cmd_valid && io_pipelinedMemoryBus_cmd_ready);
  assign readFire = (io_pipelinedMemoryBus_cmd_fire && (! io_pipelinedMemoryBus_cmd_payload_write));
  assign io_pipelinedMemoryBus_rsp_valid = readFire_regNext;
  assign io_pipelinedMemoryBus_rsp_payload_data = response;
  always @(posedge io_mainClk or posedge resetCtrl_systemReset) begin
    if(resetCtrl_systemReset) begin
      access_1 <= 1'b0;
      readFire_regNext <= 1'b0;
    end else begin
      if(when_DirectApbBridge_l16) begin
        if(io_pipelinedMemoryBus_cmd_valid) begin
          access_1 <= 1'b1;
        end
      end else begin
        if(when_DirectApbBridge_l19) begin
          access_1 <= 1'b0;
        end
      end
      readFire_regNext <= readFire;
    end
  end

  always @(posedge io_mainClk) begin
    if(readFire) begin
      response <= io_apb_PRDATA;
    end
  end


endmodule

module MuraxInstructionDualPort (
  input  wire [31:0]   io_cpuAddress,
  input  wire          io_cpuEnable,
  output wire [31:0]   io_cpuData,
  input  wire [31:0]   io_loaderAddress,
  input  wire          io_loaderSelect,
  input  wire          io_loaderEnable,
  input  wire          io_loaderWrite,
  input  wire [31:0]   io_loaderData,
  output wire [31:0]   io_loaderRead,
  input  wire          io_mainClk,
  input  wire          resetCtrl_systemReset
);

  reg        [31:0]   ram_spinal_port0;
  wire       [10:0]   address;
  wire                enable;
  wire                _zz_readData;
  wire       [31:0]   _zz_readData_1;
  wire       [31:0]   readData;
  reg [31:0] ram [0:2047];

  initial begin
    $readmemb("MuraxJtag.v_toplevel_system_instructionRam_ram.bin",ram);
  end
  always @(posedge io_mainClk) begin
    if(enable) begin
      ram_spinal_port0 <= ram[address];
    end
  end

  always @(posedge io_mainClk) begin
    if(enable && _zz_readData ) begin
      ram[address] <= _zz_readData_1;
    end
  end

  assign address = (io_loaderSelect ? io_loaderAddress[12 : 2] : io_cpuAddress[12 : 2]);
  assign enable = (io_loaderSelect ? io_loaderEnable : io_cpuEnable);
  assign _zz_readData = ((io_loaderSelect && io_loaderEnable) && io_loaderWrite);
  assign _zz_readData_1 = io_loaderData;
  assign readData = ram_spinal_port0;
  assign io_cpuData = readData;
  assign io_loaderRead = readData;

endmodule

module MuraxDataSp4k (
  input  wire          io_bus_cmd_valid,
  output wire          io_bus_cmd_ready,
  input  wire          io_bus_cmd_payload_write,
  input  wire [31:0]   io_bus_cmd_payload_address,
  input  wire [31:0]   io_bus_cmd_payload_data,
  input  wire [3:0]    io_bus_cmd_payload_mask,
  output wire          io_bus_rsp_valid,
  output wire [31:0]   io_bus_rsp_payload_data,
  input  wire          io_mainClk,
  input  wire          resetCtrl_systemReset
);

  wire       [31:0]   gowinSp16_DI;
  wire       [13:0]   gowinSp16_AD;
  wire       [31:0]   gowinSp16_1_DI;
  wire       [13:0]   gowinSp16_1_AD;
  wire       [31:0]   gowinSp16_DO;
  wire       [31:0]   gowinSp16_1_DO;
  wire       [29:0]   _zz_address;
  wire       [9:0]    address;
  wire       [15:0]   halves_0;
  wire       [15:0]   halves_1;
  wire                io_bus_cmd_fire;
  reg                 _zz_io_bus_rsp_valid;

  assign _zz_address = (io_bus_cmd_payload_address >>> 2'd2);
  SP #(
    .BIT_WIDTH  (16),
    .READ_MODE  (0 ),
    .WRITE_MODE (0 )
  ) gowinSp16 (
    .DO     (gowinSp16_DO[31:0]      ), //o
    .DI     (gowinSp16_DI[31:0]      ), //i
    .BLKSEL (3'b000                  ), //i
    .AD     (gowinSp16_AD[13:0]      ), //i
    .WRE    (io_bus_cmd_payload_write), //i
    .CLK    (io_mainClk              ), //i
    .CE     (io_bus_cmd_valid        ), //i
    .OCE    (1'b1                    ), //i
    .RESET  (1'b0                    )  //i
  );
  SP #(
    .BIT_WIDTH  (16),
    .READ_MODE  (0 ),
    .WRITE_MODE (0 )
  ) gowinSp16_1 (
    .DO     (gowinSp16_1_DO[31:0]    ), //o
    .DI     (gowinSp16_1_DI[31:0]    ), //i
    .BLKSEL (3'b000                  ), //i
    .AD     (gowinSp16_1_AD[13:0]    ), //i
    .WRE    (io_bus_cmd_payload_write), //i
    .CLK    (io_mainClk              ), //i
    .CE     (io_bus_cmd_valid        ), //i
    .OCE    (1'b1                    ), //i
    .RESET  (1'b0                    )  //i
  );
  assign address = _zz_address[9:0];
  assign gowinSp16_AD = {{address,2'b00},io_bus_cmd_payload_mask[1 : 0]};
  assign gowinSp16_DI = {16'h0,io_bus_cmd_payload_data[15 : 0]};
  assign halves_0 = gowinSp16_DO[15 : 0];
  assign gowinSp16_1_AD = {{address,2'b00},io_bus_cmd_payload_mask[3 : 2]};
  assign gowinSp16_1_DI = {16'h0,io_bus_cmd_payload_data[31 : 16]};
  assign halves_1 = gowinSp16_1_DO[15 : 0];
  assign io_bus_cmd_ready = 1'b1;
  assign io_bus_cmd_fire = (io_bus_cmd_valid && io_bus_cmd_ready);
  assign io_bus_rsp_valid = _zz_io_bus_rsp_valid;
  assign io_bus_rsp_payload_data = {halves_1,halves_0};
  always @(posedge io_mainClk or posedge resetCtrl_systemReset) begin
    if(resetCtrl_systemReset) begin
      _zz_io_bus_rsp_valid <= 1'b0;
    end else begin
      _zz_io_bus_rsp_valid <= (io_bus_cmd_fire && (! io_bus_cmd_payload_write));
    end
  end


endmodule

module SystemDebugger (
  input  wire          io_remote_cmd_valid,
  output wire          io_remote_cmd_ready,
  input  wire          io_remote_cmd_payload_last,
  input  wire [0:0]    io_remote_cmd_payload_fragment,
  output wire          io_remote_rsp_valid,
  input  wire          io_remote_rsp_ready,
  output wire          io_remote_rsp_payload_error,
  output wire [31:0]   io_remote_rsp_payload_data,
  output wire          io_mem_cmd_valid,
  input  wire          io_mem_cmd_ready,
  output wire [31:0]   io_mem_cmd_payload_address,
  output wire [31:0]   io_mem_cmd_payload_data,
  output wire          io_mem_cmd_payload_wr,
  output wire [1:0]    io_mem_cmd_payload_size,
  input  wire          io_mem_rsp_valid,
  input  wire [31:0]   io_mem_rsp_payload,
  input  wire          io_mainClk,
  input  wire          resetCtrl_mainClkReset
);

  reg        [66:0]   dispatcher_dataShifter;
  reg                 dispatcher_dataLoaded;
  reg        [7:0]    dispatcher_headerShifter;
  wire       [7:0]    dispatcher_header;
  reg                 dispatcher_headerLoaded;
  reg        [2:0]    dispatcher_counter;
  wire                when_Fragment_l358;
  wire                when_Fragment_l361;
  wire       [66:0]   _zz_io_mem_cmd_payload_address;
  wire                io_mem_cmd_isStall;
  wire                when_Fragment_l384;

  assign dispatcher_header = dispatcher_headerShifter[7 : 0];
  assign when_Fragment_l358 = (dispatcher_headerLoaded == 1'b0);
  assign when_Fragment_l361 = (dispatcher_counter == 3'b111);
  assign io_remote_cmd_ready = (! dispatcher_dataLoaded);
  assign _zz_io_mem_cmd_payload_address = dispatcher_dataShifter[66 : 0];
  assign io_mem_cmd_payload_address = _zz_io_mem_cmd_payload_address[31 : 0];
  assign io_mem_cmd_payload_data = _zz_io_mem_cmd_payload_address[63 : 32];
  assign io_mem_cmd_payload_wr = _zz_io_mem_cmd_payload_address[64];
  assign io_mem_cmd_payload_size = _zz_io_mem_cmd_payload_address[66 : 65];
  assign io_mem_cmd_valid = (dispatcher_dataLoaded && (dispatcher_header == 8'h0));
  assign io_mem_cmd_isStall = (io_mem_cmd_valid && (! io_mem_cmd_ready));
  assign when_Fragment_l384 = ((dispatcher_headerLoaded && dispatcher_dataLoaded) && (! io_mem_cmd_isStall));
  assign io_remote_rsp_valid = io_mem_rsp_valid;
  assign io_remote_rsp_payload_error = 1'b0;
  assign io_remote_rsp_payload_data = io_mem_rsp_payload;
  always @(posedge io_mainClk or posedge resetCtrl_mainClkReset) begin
    if(resetCtrl_mainClkReset) begin
      dispatcher_dataLoaded <= 1'b0;
      dispatcher_headerLoaded <= 1'b0;
      dispatcher_counter <= 3'b000;
    end else begin
      if(io_remote_cmd_valid) begin
        if(when_Fragment_l358) begin
          dispatcher_counter <= (dispatcher_counter + 3'b001);
          if(when_Fragment_l361) begin
            dispatcher_headerLoaded <= 1'b1;
          end
        end
        if(io_remote_cmd_payload_last) begin
          dispatcher_headerLoaded <= 1'b1;
          dispatcher_dataLoaded <= 1'b1;
          dispatcher_counter <= 3'b000;
        end
      end
      if(when_Fragment_l384) begin
        dispatcher_headerLoaded <= 1'b0;
        dispatcher_dataLoaded <= 1'b0;
      end
    end
  end

  always @(posedge io_mainClk) begin
    if(io_remote_cmd_valid) begin
      if(when_Fragment_l358) begin
        dispatcher_headerShifter <= ({io_remote_cmd_payload_fragment,dispatcher_headerShifter} >>> 1'd1);
      end else begin
        dispatcher_dataShifter <= ({io_remote_cmd_payload_fragment,dispatcher_dataShifter} >>> 1'd1);
      end
    end
  end


endmodule

module JtagBridge (
  input  wire          io_jtag_tms,
  input  wire          io_jtag_tdi,
  output wire          io_jtag_tdo,
  input  wire          io_jtag_tck,
  output wire          io_remote_cmd_valid,
  input  wire          io_remote_cmd_ready,
  output wire          io_remote_cmd_payload_last,
  output wire [0:0]    io_remote_cmd_payload_fragment,
  input  wire          io_remote_rsp_valid,
  output wire          io_remote_rsp_ready,
  input  wire          io_remote_rsp_payload_error,
  input  wire [31:0]   io_remote_rsp_payload_data,
  input  wire          io_mainClk,
  input  wire          resetCtrl_mainClkReset
);
  localparam JtagState_RESET = 4'd0;
  localparam JtagState_IDLE = 4'd1;
  localparam JtagState_IR_SELECT = 4'd2;
  localparam JtagState_IR_CAPTURE = 4'd3;
  localparam JtagState_IR_SHIFT = 4'd4;
  localparam JtagState_IR_EXIT1 = 4'd5;
  localparam JtagState_IR_PAUSE = 4'd6;
  localparam JtagState_IR_EXIT2 = 4'd7;
  localparam JtagState_IR_UPDATE = 4'd8;
  localparam JtagState_DR_SELECT = 4'd9;
  localparam JtagState_DR_CAPTURE = 4'd10;
  localparam JtagState_DR_SHIFT = 4'd11;
  localparam JtagState_DR_EXIT1 = 4'd12;
  localparam JtagState_DR_PAUSE = 4'd13;
  localparam JtagState_DR_EXIT2 = 4'd14;
  localparam JtagState_DR_UPDATE = 4'd15;

  wire                flowCCUnsafeByToggle_1_io_output_valid;
  wire                flowCCUnsafeByToggle_1_io_output_payload_last;
  wire       [0:0]    flowCCUnsafeByToggle_1_io_output_payload_fragment;
  wire       [3:0]    _zz_jtag_tap_isBypass;
  wire       [1:0]    _zz_jtag_tap_instructionShift;
  wire                system_cmd_valid;
  wire                system_cmd_payload_last;
  wire       [0:0]    system_cmd_payload_fragment;
  wire                system_cmd_toStream_valid;
  wire                system_cmd_toStream_ready;
  wire                system_cmd_toStream_payload_last;
  wire       [0:0]    system_cmd_toStream_payload_fragment;
  (* async_reg = "true" *) reg                 system_rsp_valid;
  (* async_reg = "true" *) reg                 system_rsp_payload_error;
  (* async_reg = "true" *) reg        [31:0]   system_rsp_payload_data;
  wire                io_remote_rsp_fire;
  reg        [3:0]    jtag_tap_fsm_stateNext;
  reg        [3:0]    jtag_tap_fsm_state;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_1;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_2;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_3;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_4;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_5;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_6;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_7;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_8;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_9;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_10;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_11;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_12;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_13;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_14;
  wire       [3:0]    _zz_jtag_tap_fsm_stateNext_15;
  reg        [3:0]    jtag_tap_instruction;
  reg        [3:0]    jtag_tap_instructionShift;
  reg                 jtag_tap_bypass;
  reg                 jtag_tap_tdoUnbufferd;
  reg                 jtag_tap_tdoDr;
  wire                jtag_tap_tdoIr;
  wire                jtag_tap_isBypass;
  reg                 jtag_tap_tdoUnbufferd_regNext;
  wire                jtag_idcodeArea_ctrl_tdi;
  wire                jtag_idcodeArea_ctrl_enable;
  wire                jtag_idcodeArea_ctrl_capture;
  wire                jtag_idcodeArea_ctrl_shift;
  wire                jtag_idcodeArea_ctrl_update;
  wire                jtag_idcodeArea_ctrl_reset;
  wire                jtag_idcodeArea_ctrl_tdo;
  reg        [31:0]   jtag_idcodeArea_shifter;
  wire                when_JtagTap_l121;
  wire                jtag_writeArea_ctrl_tdi;
  wire                jtag_writeArea_ctrl_enable;
  wire                jtag_writeArea_ctrl_capture;
  wire                jtag_writeArea_ctrl_shift;
  wire                jtag_writeArea_ctrl_update;
  wire                jtag_writeArea_ctrl_reset;
  wire                jtag_writeArea_ctrl_tdo;
  wire                jtag_writeArea_source_valid;
  wire                jtag_writeArea_source_payload_last;
  wire       [0:0]    jtag_writeArea_source_payload_fragment;
  reg                 jtag_writeArea_valid;
  reg                 jtag_writeArea_data;
  wire                jtag_readArea_ctrl_tdi;
  wire                jtag_readArea_ctrl_enable;
  wire                jtag_readArea_ctrl_capture;
  wire                jtag_readArea_ctrl_shift;
  wire                jtag_readArea_ctrl_update;
  wire                jtag_readArea_ctrl_reset;
  wire                jtag_readArea_ctrl_tdo;
  reg        [33:0]   jtag_readArea_full_shifter;
  `ifndef SYNTHESIS
  reg [79:0] jtag_tap_fsm_stateNext_string;
  reg [79:0] jtag_tap_fsm_state_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_1_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_2_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_3_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_4_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_5_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_6_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_7_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_8_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_9_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_10_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_11_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_12_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_13_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_14_string;
  reg [79:0] _zz_jtag_tap_fsm_stateNext_15_string;
  `endif


  assign _zz_jtag_tap_isBypass = jtag_tap_instruction;
  assign _zz_jtag_tap_instructionShift = 2'b01;
  FlowCCUnsafeByToggle flowCCUnsafeByToggle_1 (
    .io_input_valid             (jtag_writeArea_source_valid                      ), //i
    .io_input_payload_last      (jtag_writeArea_source_payload_last               ), //i
    .io_input_payload_fragment  (jtag_writeArea_source_payload_fragment           ), //i
    .io_output_valid            (flowCCUnsafeByToggle_1_io_output_valid           ), //o
    .io_output_payload_last     (flowCCUnsafeByToggle_1_io_output_payload_last    ), //o
    .io_output_payload_fragment (flowCCUnsafeByToggle_1_io_output_payload_fragment), //o
    .io_jtag_tck                (io_jtag_tck                                      ), //i
    .io_mainClk                 (io_mainClk                                       ), //i
    .resetCtrl_mainClkReset     (resetCtrl_mainClkReset                           )  //i
  );
  `ifndef SYNTHESIS
  always @(*) begin
    case(jtag_tap_fsm_stateNext)
      JtagState_RESET : jtag_tap_fsm_stateNext_string = "RESET     ";
      JtagState_IDLE : jtag_tap_fsm_stateNext_string = "IDLE      ";
      JtagState_IR_SELECT : jtag_tap_fsm_stateNext_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : jtag_tap_fsm_stateNext_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : jtag_tap_fsm_stateNext_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : jtag_tap_fsm_stateNext_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : jtag_tap_fsm_stateNext_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : jtag_tap_fsm_stateNext_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : jtag_tap_fsm_stateNext_string = "IR_UPDATE ";
      JtagState_DR_SELECT : jtag_tap_fsm_stateNext_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : jtag_tap_fsm_stateNext_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : jtag_tap_fsm_stateNext_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : jtag_tap_fsm_stateNext_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : jtag_tap_fsm_stateNext_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : jtag_tap_fsm_stateNext_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : jtag_tap_fsm_stateNext_string = "DR_UPDATE ";
      default : jtag_tap_fsm_stateNext_string = "??????????";
    endcase
  end
  always @(*) begin
    case(jtag_tap_fsm_state)
      JtagState_RESET : jtag_tap_fsm_state_string = "RESET     ";
      JtagState_IDLE : jtag_tap_fsm_state_string = "IDLE      ";
      JtagState_IR_SELECT : jtag_tap_fsm_state_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : jtag_tap_fsm_state_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : jtag_tap_fsm_state_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : jtag_tap_fsm_state_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : jtag_tap_fsm_state_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : jtag_tap_fsm_state_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : jtag_tap_fsm_state_string = "IR_UPDATE ";
      JtagState_DR_SELECT : jtag_tap_fsm_state_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : jtag_tap_fsm_state_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : jtag_tap_fsm_state_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : jtag_tap_fsm_state_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : jtag_tap_fsm_state_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : jtag_tap_fsm_state_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : jtag_tap_fsm_state_string = "DR_UPDATE ";
      default : jtag_tap_fsm_state_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_1)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_1_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_1_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_1_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_1_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_1_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_1_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_1_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_1_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_1_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_1_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_1_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_1_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_1_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_1_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_1_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_1_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_1_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_2)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_2_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_2_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_2_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_2_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_2_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_2_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_2_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_2_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_2_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_2_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_2_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_2_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_2_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_2_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_2_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_2_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_2_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_3)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_3_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_3_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_3_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_3_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_3_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_3_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_3_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_3_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_3_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_3_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_3_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_3_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_3_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_3_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_3_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_3_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_3_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_4)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_4_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_4_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_4_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_4_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_4_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_4_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_4_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_4_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_4_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_4_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_4_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_4_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_4_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_4_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_4_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_4_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_4_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_5)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_5_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_5_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_5_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_5_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_5_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_5_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_5_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_5_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_5_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_5_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_5_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_5_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_5_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_5_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_5_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_5_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_5_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_6)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_6_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_6_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_6_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_6_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_6_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_6_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_6_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_6_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_6_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_6_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_6_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_6_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_6_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_6_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_6_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_6_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_6_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_7)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_7_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_7_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_7_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_7_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_7_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_7_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_7_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_7_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_7_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_7_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_7_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_7_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_7_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_7_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_7_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_7_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_7_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_8)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_8_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_8_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_8_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_8_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_8_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_8_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_8_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_8_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_8_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_8_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_8_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_8_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_8_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_8_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_8_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_8_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_8_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_9)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_9_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_9_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_9_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_9_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_9_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_9_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_9_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_9_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_9_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_9_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_9_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_9_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_9_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_9_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_9_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_9_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_9_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_10)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_10_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_10_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_10_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_10_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_10_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_10_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_10_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_10_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_10_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_10_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_10_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_10_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_10_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_10_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_10_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_10_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_10_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_11)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_11_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_11_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_11_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_11_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_11_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_11_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_11_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_11_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_11_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_11_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_11_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_11_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_11_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_11_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_11_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_11_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_11_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_12)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_12_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_12_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_12_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_12_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_12_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_12_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_12_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_12_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_12_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_12_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_12_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_12_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_12_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_12_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_12_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_12_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_12_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_13)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_13_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_13_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_13_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_13_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_13_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_13_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_13_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_13_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_13_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_13_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_13_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_13_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_13_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_13_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_13_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_13_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_13_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_14)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_14_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_14_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_14_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_14_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_14_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_14_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_14_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_14_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_14_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_14_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_14_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_14_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_14_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_14_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_14_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_14_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_14_string = "??????????";
    endcase
  end
  always @(*) begin
    case(_zz_jtag_tap_fsm_stateNext_15)
      JtagState_RESET : _zz_jtag_tap_fsm_stateNext_15_string = "RESET     ";
      JtagState_IDLE : _zz_jtag_tap_fsm_stateNext_15_string = "IDLE      ";
      JtagState_IR_SELECT : _zz_jtag_tap_fsm_stateNext_15_string = "IR_SELECT ";
      JtagState_IR_CAPTURE : _zz_jtag_tap_fsm_stateNext_15_string = "IR_CAPTURE";
      JtagState_IR_SHIFT : _zz_jtag_tap_fsm_stateNext_15_string = "IR_SHIFT  ";
      JtagState_IR_EXIT1 : _zz_jtag_tap_fsm_stateNext_15_string = "IR_EXIT1  ";
      JtagState_IR_PAUSE : _zz_jtag_tap_fsm_stateNext_15_string = "IR_PAUSE  ";
      JtagState_IR_EXIT2 : _zz_jtag_tap_fsm_stateNext_15_string = "IR_EXIT2  ";
      JtagState_IR_UPDATE : _zz_jtag_tap_fsm_stateNext_15_string = "IR_UPDATE ";
      JtagState_DR_SELECT : _zz_jtag_tap_fsm_stateNext_15_string = "DR_SELECT ";
      JtagState_DR_CAPTURE : _zz_jtag_tap_fsm_stateNext_15_string = "DR_CAPTURE";
      JtagState_DR_SHIFT : _zz_jtag_tap_fsm_stateNext_15_string = "DR_SHIFT  ";
      JtagState_DR_EXIT1 : _zz_jtag_tap_fsm_stateNext_15_string = "DR_EXIT1  ";
      JtagState_DR_PAUSE : _zz_jtag_tap_fsm_stateNext_15_string = "DR_PAUSE  ";
      JtagState_DR_EXIT2 : _zz_jtag_tap_fsm_stateNext_15_string = "DR_EXIT2  ";
      JtagState_DR_UPDATE : _zz_jtag_tap_fsm_stateNext_15_string = "DR_UPDATE ";
      default : _zz_jtag_tap_fsm_stateNext_15_string = "??????????";
    endcase
  end
  `endif

  assign system_cmd_toStream_valid = system_cmd_valid;
  assign system_cmd_toStream_payload_last = system_cmd_payload_last;
  assign system_cmd_toStream_payload_fragment = system_cmd_payload_fragment;
  assign io_remote_cmd_valid = system_cmd_toStream_valid;
  assign system_cmd_toStream_ready = io_remote_cmd_ready;
  assign io_remote_cmd_payload_last = system_cmd_toStream_payload_last;
  assign io_remote_cmd_payload_fragment = system_cmd_toStream_payload_fragment;
  assign io_remote_rsp_fire = (io_remote_rsp_valid && io_remote_rsp_ready);
  assign io_remote_rsp_ready = 1'b1;
  assign _zz_jtag_tap_fsm_stateNext = (io_jtag_tms ? JtagState_RESET : JtagState_IDLE);
  always @(*) begin
    case(jtag_tap_fsm_state)
      JtagState_RESET : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext;
      end
      JtagState_IDLE : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_1;
      end
      JtagState_IR_SELECT : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_2;
      end
      JtagState_IR_CAPTURE : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_3;
      end
      JtagState_IR_SHIFT : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_4;
      end
      JtagState_IR_EXIT1 : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_5;
      end
      JtagState_IR_PAUSE : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_6;
      end
      JtagState_IR_EXIT2 : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_7;
      end
      JtagState_IR_UPDATE : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_8;
      end
      JtagState_DR_SELECT : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_9;
      end
      JtagState_DR_CAPTURE : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_10;
      end
      JtagState_DR_SHIFT : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_11;
      end
      JtagState_DR_EXIT1 : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_12;
      end
      JtagState_DR_PAUSE : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_13;
      end
      JtagState_DR_EXIT2 : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_14;
      end
      JtagState_DR_UPDATE : begin
        jtag_tap_fsm_stateNext = _zz_jtag_tap_fsm_stateNext_15;
      end
      default : begin
      end
    endcase
  end

  assign _zz_jtag_tap_fsm_stateNext_1 = (io_jtag_tms ? JtagState_DR_SELECT : JtagState_IDLE);
  assign _zz_jtag_tap_fsm_stateNext_2 = (io_jtag_tms ? JtagState_RESET : JtagState_IR_CAPTURE);
  assign _zz_jtag_tap_fsm_stateNext_3 = (io_jtag_tms ? JtagState_IR_EXIT1 : JtagState_IR_SHIFT);
  assign _zz_jtag_tap_fsm_stateNext_4 = (io_jtag_tms ? JtagState_IR_EXIT1 : JtagState_IR_SHIFT);
  assign _zz_jtag_tap_fsm_stateNext_5 = (io_jtag_tms ? JtagState_IR_UPDATE : JtagState_IR_PAUSE);
  assign _zz_jtag_tap_fsm_stateNext_6 = (io_jtag_tms ? JtagState_IR_EXIT2 : JtagState_IR_PAUSE);
  assign _zz_jtag_tap_fsm_stateNext_7 = (io_jtag_tms ? JtagState_IR_UPDATE : JtagState_IR_SHIFT);
  assign _zz_jtag_tap_fsm_stateNext_8 = (io_jtag_tms ? JtagState_DR_SELECT : JtagState_IDLE);
  assign _zz_jtag_tap_fsm_stateNext_9 = (io_jtag_tms ? JtagState_IR_SELECT : JtagState_DR_CAPTURE);
  assign _zz_jtag_tap_fsm_stateNext_10 = (io_jtag_tms ? JtagState_DR_EXIT1 : JtagState_DR_SHIFT);
  assign _zz_jtag_tap_fsm_stateNext_11 = (io_jtag_tms ? JtagState_DR_EXIT1 : JtagState_DR_SHIFT);
  assign _zz_jtag_tap_fsm_stateNext_12 = (io_jtag_tms ? JtagState_DR_UPDATE : JtagState_DR_PAUSE);
  assign _zz_jtag_tap_fsm_stateNext_13 = (io_jtag_tms ? JtagState_DR_EXIT2 : JtagState_DR_PAUSE);
  assign _zz_jtag_tap_fsm_stateNext_14 = (io_jtag_tms ? JtagState_DR_UPDATE : JtagState_DR_SHIFT);
  assign _zz_jtag_tap_fsm_stateNext_15 = (io_jtag_tms ? JtagState_DR_SELECT : JtagState_IDLE);
  always @(*) begin
    jtag_tap_tdoUnbufferd = jtag_tap_bypass;
    case(jtag_tap_fsm_state)
      JtagState_IR_SHIFT : begin
        jtag_tap_tdoUnbufferd = jtag_tap_tdoIr;
      end
      JtagState_DR_SHIFT : begin
        if(jtag_tap_isBypass) begin
          jtag_tap_tdoUnbufferd = jtag_tap_bypass;
        end else begin
          jtag_tap_tdoUnbufferd = jtag_tap_tdoDr;
        end
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    jtag_tap_tdoDr = 1'b0;
    if(jtag_idcodeArea_ctrl_enable) begin
      jtag_tap_tdoDr = jtag_idcodeArea_ctrl_tdo;
    end
    if(jtag_writeArea_ctrl_enable) begin
      jtag_tap_tdoDr = jtag_writeArea_ctrl_tdo;
    end
    if(jtag_readArea_ctrl_enable) begin
      jtag_tap_tdoDr = jtag_readArea_ctrl_tdo;
    end
  end

  assign jtag_tap_tdoIr = jtag_tap_instructionShift[0];
  assign jtag_tap_isBypass = ($signed(_zz_jtag_tap_isBypass) == $signed(4'b1111));
  assign io_jtag_tdo = jtag_tap_tdoUnbufferd_regNext;
  assign jtag_idcodeArea_ctrl_tdo = jtag_idcodeArea_shifter[0];
  assign jtag_idcodeArea_ctrl_tdi = io_jtag_tdi;
  assign jtag_idcodeArea_ctrl_enable = (jtag_tap_instruction == 4'b0001);
  assign jtag_idcodeArea_ctrl_capture = (jtag_tap_fsm_state == JtagState_DR_CAPTURE);
  assign jtag_idcodeArea_ctrl_shift = (jtag_tap_fsm_state == JtagState_DR_SHIFT);
  assign jtag_idcodeArea_ctrl_update = (jtag_tap_fsm_state == JtagState_DR_UPDATE);
  assign jtag_idcodeArea_ctrl_reset = (jtag_tap_fsm_state == JtagState_RESET);
  assign when_JtagTap_l121 = (jtag_tap_fsm_state == JtagState_RESET);
  assign jtag_writeArea_source_valid = jtag_writeArea_valid;
  assign jtag_writeArea_source_payload_last = (! (jtag_writeArea_ctrl_enable && jtag_writeArea_ctrl_shift));
  assign jtag_writeArea_source_payload_fragment[0] = jtag_writeArea_data;
  assign system_cmd_valid = flowCCUnsafeByToggle_1_io_output_valid;
  assign system_cmd_payload_last = flowCCUnsafeByToggle_1_io_output_payload_last;
  assign system_cmd_payload_fragment = flowCCUnsafeByToggle_1_io_output_payload_fragment;
  assign jtag_writeArea_ctrl_tdo = 1'b0;
  assign jtag_writeArea_ctrl_tdi = io_jtag_tdi;
  assign jtag_writeArea_ctrl_enable = (jtag_tap_instruction == 4'b0010);
  assign jtag_writeArea_ctrl_capture = (jtag_tap_fsm_state == JtagState_DR_CAPTURE);
  assign jtag_writeArea_ctrl_shift = (jtag_tap_fsm_state == JtagState_DR_SHIFT);
  assign jtag_writeArea_ctrl_update = (jtag_tap_fsm_state == JtagState_DR_UPDATE);
  assign jtag_writeArea_ctrl_reset = (jtag_tap_fsm_state == JtagState_RESET);
  assign jtag_readArea_ctrl_tdo = jtag_readArea_full_shifter[0];
  assign jtag_readArea_ctrl_tdi = io_jtag_tdi;
  assign jtag_readArea_ctrl_enable = (jtag_tap_instruction == 4'b0011);
  assign jtag_readArea_ctrl_capture = (jtag_tap_fsm_state == JtagState_DR_CAPTURE);
  assign jtag_readArea_ctrl_shift = (jtag_tap_fsm_state == JtagState_DR_SHIFT);
  assign jtag_readArea_ctrl_update = (jtag_tap_fsm_state == JtagState_DR_UPDATE);
  assign jtag_readArea_ctrl_reset = (jtag_tap_fsm_state == JtagState_RESET);
  always @(posedge io_mainClk) begin
    if(io_remote_cmd_valid) begin
      system_rsp_valid <= 1'b0;
    end
    if(io_remote_rsp_fire) begin
      system_rsp_valid <= 1'b1;
      system_rsp_payload_error <= io_remote_rsp_payload_error;
      system_rsp_payload_data <= io_remote_rsp_payload_data;
    end
  end

  always @(posedge io_jtag_tck) begin
    jtag_tap_fsm_state <= jtag_tap_fsm_stateNext;
    jtag_tap_bypass <= io_jtag_tdi;
    case(jtag_tap_fsm_state)
      JtagState_IR_CAPTURE : begin
        jtag_tap_instructionShift <= {2'd0, _zz_jtag_tap_instructionShift};
      end
      JtagState_IR_SHIFT : begin
        jtag_tap_instructionShift <= ({io_jtag_tdi,jtag_tap_instructionShift} >>> 1'd1);
      end
      JtagState_IR_UPDATE : begin
        jtag_tap_instruction <= jtag_tap_instructionShift;
      end
      JtagState_DR_SHIFT : begin
        jtag_tap_instructionShift <= ({io_jtag_tdi,jtag_tap_instructionShift} >>> 1'd1);
      end
      default : begin
      end
    endcase
    if(jtag_idcodeArea_ctrl_enable) begin
      if(jtag_idcodeArea_ctrl_shift) begin
        jtag_idcodeArea_shifter <= ({jtag_idcodeArea_ctrl_tdi,jtag_idcodeArea_shifter} >>> 1'd1);
      end
    end
    if(jtag_idcodeArea_ctrl_capture) begin
      jtag_idcodeArea_shifter <= 32'h10001fff;
    end
    if(when_JtagTap_l121) begin
      jtag_tap_instruction <= 4'b0001;
    end
    jtag_writeArea_valid <= (jtag_writeArea_ctrl_enable && jtag_writeArea_ctrl_shift);
    jtag_writeArea_data <= jtag_writeArea_ctrl_tdi;
    if(jtag_readArea_ctrl_enable) begin
      if(jtag_readArea_ctrl_capture) begin
        jtag_readArea_full_shifter <= {{system_rsp_payload_data,system_rsp_payload_error},system_rsp_valid};
      end
      if(jtag_readArea_ctrl_shift) begin
        jtag_readArea_full_shifter <= ({jtag_readArea_ctrl_tdi,jtag_readArea_full_shifter} >>> 1'd1);
      end
    end
  end

  always @(negedge io_jtag_tck) begin
    jtag_tap_tdoUnbufferd_regNext <= jtag_tap_tdoUnbufferd;
  end


endmodule

module VexRiscv (
  output wire          iBus_cmd_valid,
  input  wire          iBus_cmd_ready,
  output wire [31:0]   iBus_cmd_payload_pc,
  input  wire          iBus_rsp_valid,
  input  wire          iBus_rsp_payload_error,
  input  wire [31:0]   iBus_rsp_payload_inst,
  input  wire          timerInterrupt,
  input  wire          externalInterrupt,
  input  wire          softwareInterrupt,
  input  wire          debug_bus_cmd_valid,
  output reg           debug_bus_cmd_ready,
  input  wire          debug_bus_cmd_payload_wr,
  input  wire [7:0]    debug_bus_cmd_payload_address,
  input  wire [31:0]   debug_bus_cmd_payload_data,
  output reg  [31:0]   debug_bus_rsp_data,
  output wire          debug_resetOut,
  output wire          dBus_cmd_valid,
  input  wire          dBus_cmd_ready,
  output wire          dBus_cmd_payload_wr,
  output wire [3:0]    dBus_cmd_payload_mask,
  output wire [31:0]   dBus_cmd_payload_address,
  output wire [31:0]   dBus_cmd_payload_data,
  output wire [1:0]    dBus_cmd_payload_size,
  input  wire          dBus_rsp_ready,
  input  wire          dBus_rsp_error,
  input  wire [31:0]   dBus_rsp_data,
  input  wire          io_mainClk,
  output wire [15:0]   _zz_io_debugPc,
  input  wire          resetCtrl_systemReset,
  input  wire          resetCtrl_mainClkReset
);
  localparam ShiftCtrlEnum_DISABLE_1 = 2'd0;
  localparam ShiftCtrlEnum_SLL_1 = 2'd1;
  localparam ShiftCtrlEnum_SRL_1 = 2'd2;
  localparam ShiftCtrlEnum_SRA_1 = 2'd3;
  localparam AluBitwiseCtrlEnum_XOR_1 = 2'd0;
  localparam AluBitwiseCtrlEnum_OR_1 = 2'd1;
  localparam AluBitwiseCtrlEnum_AND_1 = 2'd2;
  localparam AluCtrlEnum_ADD_SUB = 2'd0;
  localparam AluCtrlEnum_SLT_SLTU = 2'd1;
  localparam AluCtrlEnum_BITWISE = 2'd2;
  localparam EnvCtrlEnum_NONE = 1'd0;
  localparam EnvCtrlEnum_XRET = 1'd1;
  localparam Src2CtrlEnum_RS = 2'd0;
  localparam Src2CtrlEnum_IMI = 2'd1;
  localparam Src2CtrlEnum_IMS = 2'd2;
  localparam Src2CtrlEnum_PC = 2'd3;
  localparam Src1CtrlEnum_RS = 2'd0;
  localparam Src1CtrlEnum_IMU = 2'd1;
  localparam Src1CtrlEnum_PC_INCREMENT = 2'd2;
  localparam Src1CtrlEnum_URS1 = 2'd3;
  localparam BranchCtrlEnum_INC = 2'd0;
  localparam BranchCtrlEnum_B = 2'd1;
  localparam BranchCtrlEnum_JAL = 2'd2;
  localparam BranchCtrlEnum_JALR = 2'd3;

  wire                gowinLut_I0;
  wire                gowinLut_I1;
  wire                gowinLut_1_I0;
  wire                gowinLut_1_I1;
  wire                gowinLut_2_I0;
  wire                gowinLut_2_I1;
  wire                gowinLut_3_I0;
  wire                gowinLut_3_I1;
  wire                gowinLut_4_I0;
  wire                gowinLut_4_I1;
  wire                gowinLut_5_I0;
  wire                gowinLut_5_I1;
  wire                gowinLut_6_I0;
  wire                gowinLut_6_I1;
  wire                gowinLut_7_I0;
  wire                gowinLut_7_I1;
  wire                gowinLut_8_I0;
  wire                gowinLut_8_I1;
  wire                gowinLut_9_I0;
  wire                gowinLut_9_I1;
  wire                gowinLut_10_I0;
  wire                gowinLut_10_I1;
  wire                gowinLut_11_I0;
  wire                gowinLut_11_I1;
  wire                gowinLut_12_I0;
  wire                gowinLut_12_I1;
  wire                gowinLut_13_I0;
  wire                gowinLut_13_I1;
  wire                gowinLut_14_I0;
  wire                gowinLut_14_I1;
  wire                gowinLut_15_I0;
  wire                gowinLut_15_I1;
  wire                gowinLut_16_I0;
  wire                gowinLut_16_I1;
  wire                gowinLut_17_I0;
  wire                gowinLut_17_I1;
  wire                gowinLut_18_I0;
  wire                gowinLut_18_I1;
  wire                gowinLut_19_I0;
  wire                gowinLut_19_I1;
  wire                gowinLut_20_I0;
  wire                gowinLut_20_I1;
  wire                gowinLut_20_I2;
  wire                gowinLut_20_I3;
  wire                gowinLut_21_I0;
  wire                gowinLut_21_I1;
  wire                gowinLut_22_I0;
  wire                gowinLut_22_I1;
  wire                gowinLut_23_I0;
  wire                gowinLut_23_I1;
  wire                gowinLut_24_I0;
  wire                gowinLut_24_I1;
  wire                wideMux_I0;
  wire                wideMux_I1;
  wire                wideMux_1_I0;
  wire                wideMux_1_I1;
  wire                wideMux_2_I0;
  wire                wideMux_2_I1;
  wire                wideMux_3_I0;
  wire                wideMux_3_I1;
  wire                wideMux_4_I0;
  wire                wideMux_4_I1;
  wire                wideMux_5_I0;
  wire                wideMux_5_I1;
  wire                wideMux_6_I0;
  wire                wideMux_6_I1;
  wire                wideMux_7_I0;
  wire                wideMux_7_I1;
  wire                wideMux_8_I0;
  wire                wideMux_8_I1;
  wire                wideMux_9_I0;
  wire                wideMux_9_I1;
  wire                wideMux_10_I0;
  wire                wideMux_10_I1;
  wire                wideMux_11_I0;
  wire                wideMux_11_I1;
  wire                wideMux_12_I0;
  wire                wideMux_12_I1;
  wire                wideMux_13_I0;
  wire                wideMux_13_I1;
  wire                wideMux_14_I0;
  wire                wideMux_14_I1;
  wire                wideMux_14_S0;
  wire                wideMux_15_I0;
  wire                wideMux_15_I1;
  wire                wideMux_15_S0;
  wire                wideMux_16_I0;
  wire                wideMux_16_I1;
  wire                wideMux_16_S0;
  wire                wideMux_17_I0;
  wire                wideMux_17_I1;
  wire                wideMux_17_S0;
  wire                wideMux_18_I0;
  wire                wideMux_18_I1;
  wire                wideMux_18_S0;
  wire                wideMux_19_I0;
  wire                wideMux_19_I1;
  wire                wideMux_19_S0;
  wire                wideMux_20_I0;
  wire                wideMux_20_I1;
  wire                wideMux_20_S0;
  wire                wideMux_21_I0;
  wire                wideMux_21_I1;
  wire                wideMux_21_S0;
  wire                gowinLut_25_I0;
  wire                gowinLut_25_I1;
  wire                gowinLut_25_I3;
  wire                gowinLut_26_I0;
  wire                gowinLut_26_I1;
  wire                gowinLut_26_I3;
  wire                wideMux_22_I0;
  wire                wideMux_22_I1;
  wire                wideMux_23_I0;
  wire                wideMux_23_I1;
  wire                wideMux_24_I0;
  wire                wideMux_24_I1;
  wire                wideMux_25_I0;
  wire                wideMux_25_I1;
  wire                wideMux_26_I0;
  wire                wideMux_26_I1;
  wire                wideMux_27_I0;
  wire                wideMux_27_I1;
  wire                wideMux_28_I0;
  wire                wideMux_28_I1;
  wire                wideMux_29_I0;
  wire                wideMux_29_I1;
  wire                wideMux_30_I0;
  wire                wideMux_30_I1;
  wire                wideMux_31_I0;
  wire                wideMux_31_I1;
  wire                wideMux_32_I0;
  wire                wideMux_32_I1;
  wire                wideMux_33_I0;
  wire                wideMux_33_I1;
  wire                wideMux_34_I0;
  wire                wideMux_34_I1;
  wire                wideMux_35_I0;
  wire                wideMux_35_I1;
  wire                wideMux_36_I0;
  wire                wideMux_36_I1;
  wire                wideMux_37_I0;
  wire                wideMux_37_I1;
  wire                wideMux_38_I0;
  wire                wideMux_38_I1;
  wire                wideMux_39_I0;
  wire                wideMux_39_I1;
  wire                wideMux_40_I0;
  wire                wideMux_40_I1;
  wire                wideMux_41_I0;
  wire                wideMux_41_I1;
  wire                wideMux_42_I0;
  wire                wideMux_42_I1;
  wire                wideMux_43_I0;
  wire                wideMux_43_I1;
  wire                wideMux_44_I0;
  wire                wideMux_44_I1;
  wire                wideMux_45_I0;
  wire                wideMux_45_I1;
  wire                wideMux_46_I0;
  wire                wideMux_46_I1;
  wire                wideMux_47_I0;
  wire                wideMux_47_I1;
  wire                wideMux_48_I0;
  wire                wideMux_48_I1;
  wire                wideMux_49_I0;
  wire                wideMux_49_I1;
  wire                wideMux_50_I0;
  wire                wideMux_50_I1;
  wire                wideMux_51_I0;
  wire                wideMux_51_I1;
  wire                wideMux_52_I0;
  wire                wideMux_52_I1;
  wire                wideMux_53_I0;
  wire                wideMux_53_I1;
  wire                gowinLut_27_I0;
  wire                gowinLut_27_I1;
  wire                gowinLut_28_I0;
  wire                gowinLut_28_I1;
  wire                gowinLut_29_I0;
  wire                gowinLut_29_I1;
  wire                gowinLut_30_I0;
  wire                gowinLut_30_I1;
  wire                gowinLut_31_I0;
  wire                gowinLut_31_I1;
  wire                gowinLut_32_I0;
  wire                gowinLut_32_I1;
  wire                gowinLut_33_I0;
  wire                gowinLut_33_I1;
  wire                gowinLut_34_I0;
  wire                gowinLut_34_I1;
  wire                gowinLut_35_I0;
  wire                gowinLut_35_I1;
  wire                gowinLut_36_I0;
  wire                gowinLut_36_I1;
  wire                gowinLut_37_I0;
  wire                gowinLut_37_I1;
  wire                gowinLut_38_I0;
  wire                gowinLut_38_I1;
  wire                gowinLut_39_I0;
  wire                gowinLut_39_I1;
  wire                gowinLut_40_I0;
  wire                gowinLut_40_I1;
  wire                gowinLut_41_I0;
  wire                gowinLut_41_I1;
  wire                gowinLut_42_I0;
  wire                gowinLut_42_I1;
  wire                gowinLut_43_I0;
  wire                gowinLut_43_I1;
  wire                gowinLut_44_I0;
  wire                gowinLut_44_I1;
  wire                gowinLut_45_I0;
  wire                gowinLut_45_I1;
  wire                gowinLut_46_I0;
  wire                gowinLut_46_I1;
  wire                gowinLut_47_I0;
  wire                gowinLut_47_I1;
  wire                gowinLut_48_I0;
  wire                gowinLut_48_I1;
  wire                gowinLut_49_I0;
  wire                gowinLut_49_I1;
  wire                gowinLut_50_I0;
  wire                gowinLut_50_I1;
  wire                gowinLut_51_I0;
  wire                gowinLut_51_I1;
  wire                gowinLut_52_I0;
  wire                gowinLut_52_I1;
  wire                gowinLut_53_I0;
  wire                gowinLut_53_I1;
  wire                gowinLut_54_I0;
  wire                gowinLut_54_I1;
  wire                gowinLut_55_I0;
  wire                gowinLut_55_I1;
  wire                gowinLut_56_I0;
  wire                gowinLut_56_I1;
  wire                gowinLut_57_I0;
  wire                gowinLut_57_I1;
  wire                gowinLut_58_I0;
  wire                gowinLut_58_I1;
  wire                wideMux_54_I1;
  wire                wideMux_54_S0;
  wire                wideMux_55_I1;
  wire                wideMux_55_S0;
  wire                wideMux_56_I1;
  wire                wideMux_56_S0;
  wire                wideMux_57_I1;
  wire                wideMux_57_S0;
  wire                wideMux_58_I1;
  wire                wideMux_58_S0;
  wire                wideMux_59_I1;
  wire                wideMux_59_S0;
  wire                wideMux_60_I1;
  wire                wideMux_60_S0;
  wire                gowinLut_59_I0;
  wire                gowinLut_59_I1;
  wire                gowinLut_60_I0;
  wire                gowinLut_60_I1;
  wire                gowinLut_61_I0;
  wire                gowinLut_61_I1;
  wire                wideMux_61_I1;
  wire                gowinLut_62_I0;
  wire                gowinLut_62_I1;
  wire                wideMux_62_I1;
  wire                gowinLut_63_I0;
  wire                gowinLut_63_I1;
  wire                wideMux_63_I1;
  wire                gowinLut_64_I1;
  wire                gowinLut_64_I3;
  wire                wideMux_64_I1;
  wire                gowinLut_65_I1;
  wire                gowinLut_65_I3;
  wire                wideMux_65_I1;
  wire                gowinLut_66_I1;
  wire                gowinLut_66_I3;
  wire                wideMux_66_I1;
  wire                gowinLut_67_I1;
  wire                gowinLut_67_I3;
  wire                wideMux_67_I1;
  wire                gowinLut_68_I1;
  wire                gowinLut_68_I3;
  wire                wideMux_68_I1;
  wire                gowinLut_69_I1;
  wire                gowinLut_69_I3;
  wire                wideMux_69_I1;
  wire                gowinLut_70_I0;
  wire                gowinLut_70_I1;
  wire                gowinLut_71_I0;
  wire                gowinLut_71_I1;
  wire                gowinLut_72_I0;
  wire                gowinLut_72_I1;
  wire                gowinLut_73_I0;
  wire                gowinLut_73_I1;
  wire                gowinLut_74_I0;
  wire                gowinLut_74_I1;
  wire                gowinLut_75_I0;
  wire                gowinLut_75_I1;
  wire                gowinLut_76_I0;
  wire                gowinLut_76_I1;
  wire                gowinLut_77_I0;
  wire                gowinLut_77_I1;
  wire                gowinLut_78_I0;
  wire                gowinLut_78_I1;
  wire                gowinLut_79_I0;
  wire                gowinLut_79_I1;
  wire                gowinLut_80_I0;
  wire                gowinLut_80_I1;
  wire                gowinLut_81_I0;
  wire                gowinLut_81_I1;
  wire                gowinLut_82_I0;
  wire                gowinLut_82_I1;
  wire                gowinLut_83_I0;
  wire                gowinLut_83_I1;
  wire                gowinLut_84_I0;
  wire                gowinLut_84_I1;
  wire                gowinLut_85_I0;
  wire                gowinLut_85_I1;
  wire                gowinLut_86_I0;
  wire                gowinLut_86_I1;
  wire                gowinLut_87_I0;
  wire                gowinLut_87_I1;
  wire                gowinLut_88_I0;
  wire                gowinLut_88_I1;
  wire                gowinLut_89_I0;
  wire                gowinLut_89_I1;
  wire                gowinLut_90_I0;
  wire                gowinLut_90_I1;
  wire                addSubBit_I0;
  wire                addSubBit_I1;
  wire                addSubBit_I3;
  wire                addSubBit_1_I0;
  wire                addSubBit_1_I1;
  wire                addSubBit_1_I3;
  wire                addSubBit_2_I0;
  wire                addSubBit_2_I1;
  wire                addSubBit_2_I3;
  wire                addSubBit_3_I0;
  wire                addSubBit_3_I1;
  wire                addSubBit_3_I3;
  wire                addSubBit_4_I0;
  wire                addSubBit_4_I1;
  wire                addSubBit_4_I3;
  wire                addSubBit_5_I0;
  wire                addSubBit_5_I1;
  wire                addSubBit_5_I3;
  wire                addSubBit_6_I0;
  wire                addSubBit_6_I1;
  wire                addSubBit_6_I3;
  wire                addSubBit_7_I0;
  wire                addSubBit_7_I1;
  wire                addSubBit_7_I3;
  wire                addSubBit_8_I0;
  wire                addSubBit_8_I1;
  wire                addSubBit_8_I3;
  wire                addSubBit_9_I0;
  wire                addSubBit_9_I1;
  wire                addSubBit_9_I3;
  wire                addSubBit_10_I0;
  wire                addSubBit_10_I1;
  wire                addSubBit_10_I3;
  wire                addSubBit_11_I0;
  wire                addSubBit_11_I1;
  wire                addSubBit_11_I3;
  wire                addSubBit_12_I0;
  wire                addSubBit_12_I1;
  wire                addSubBit_12_I3;
  wire                addSubBit_13_I0;
  wire                addSubBit_13_I1;
  wire                addSubBit_13_I3;
  wire                addSubBit_14_I0;
  wire                addSubBit_14_I1;
  wire                addSubBit_14_I3;
  wire                addSubBit_15_I0;
  wire                addSubBit_15_I1;
  wire                addSubBit_15_I3;
  wire                addSubBit_16_I0;
  wire                addSubBit_16_I1;
  wire                addSubBit_16_I3;
  wire                addSubBit_17_I0;
  wire                addSubBit_17_I1;
  wire                addSubBit_17_I3;
  wire                addSubBit_18_I0;
  wire                addSubBit_18_I1;
  wire                addSubBit_18_I3;
  wire                addSubBit_19_I0;
  wire                addSubBit_19_I1;
  wire                addSubBit_19_I3;
  wire                addSubBit_20_I0;
  wire                addSubBit_20_I1;
  wire                addSubBit_20_I3;
  wire                addSubBit_21_I0;
  wire                addSubBit_21_I1;
  wire                addSubBit_21_I3;
  wire                addSubBit_22_I0;
  wire                addSubBit_22_I1;
  wire                addSubBit_22_I3;
  wire                addSubBit_23_I0;
  wire                addSubBit_23_I1;
  wire                addSubBit_23_I3;
  wire                addSubBit_24_I0;
  wire                addSubBit_24_I1;
  wire                addSubBit_24_I3;
  wire                addSubBit_25_I0;
  wire                addSubBit_25_I1;
  wire                addSubBit_25_I3;
  wire                addSubBit_26_I0;
  wire                addSubBit_26_I1;
  wire                addSubBit_26_I3;
  wire                addSubBit_27_I0;
  wire                addSubBit_27_I1;
  wire                addSubBit_27_I3;
  wire                addSubBit_28_I0;
  wire                addSubBit_28_I1;
  wire                addSubBit_28_I3;
  wire                addSubBit_29_I0;
  wire                addSubBit_29_I1;
  wire                addSubBit_29_I3;
  wire                addSubBit_30_I0;
  wire                addSubBit_30_I1;
  wire                addSubBit_30_I3;
  wire                addSubBit_31_I0;
  wire                addSubBit_31_I1;
  wire                addSubBit_31_I3;
  wire                gowinLut_91_I0;
  wire                gowinLut_91_I1;
  wire                gowinLut_91_I2;
  wire                gowinLut_91_I3;
  wire                gowinLut_92_I0;
  wire                gowinLut_92_I1;
  wire                gowinLut_92_I2;
  wire                gowinLut_92_I3;
  wire                gowinLut_93_I0;
  wire                gowinLut_93_I1;
  wire                gowinLut_94_I0;
  wire                gowinLut_94_I1;
  wire                gowinLut_95_I0;
  wire                gowinLut_95_I1;
  wire                gowinLut_96_I0;
  wire                gowinLut_96_I1;
  wire                gowinLut_97_I0;
  wire                gowinLut_97_I1;
  wire                gowinLut_98_I0;
  wire                gowinLut_98_I1;
  wire                gowinLut_99_I0;
  wire                gowinLut_99_I1;
  wire                gowinLut_100_I0;
  wire                gowinLut_100_I1;
  wire                gowinLut_101_I0;
  wire                gowinLut_101_I1;
  wire                gowinLut_102_I0;
  wire                gowinLut_102_I1;
  wire                gowinLut_103_I0;
  wire                gowinLut_103_I1;
  wire                gowinLut_104_I0;
  wire                gowinLut_104_I1;
  wire                gowinLut_105_I0;
  wire                gowinLut_105_I1;
  wire                gowinLut_106_I0;
  wire                gowinLut_106_I1;
  wire                gowinLut_107_I0;
  wire                gowinLut_107_I1;
  wire                gowinLut_108_I0;
  wire                gowinLut_108_I1;
  wire                gowinLut_109_I0;
  wire                gowinLut_109_I1;
  wire                gowinLut_110_I0;
  wire                gowinLut_110_I1;
  wire                gowinLut_111_I0;
  wire                gowinLut_111_I1;
  wire                gowinLut_112_I0;
  wire                gowinLut_112_I1;
  wire                gowinLut_113_I0;
  wire                gowinLut_113_I1;
  wire                gowinLut_114_I0;
  wire                gowinLut_114_I1;
  wire                gowinLut_115_I0;
  wire                gowinLut_115_I1;
  wire                gowinLut_116_I0;
  wire                gowinLut_116_I1;
  wire                gowinLut_117_I0;
  wire                gowinLut_117_I1;
  wire                gowinLut_118_I0;
  wire                gowinLut_118_I1;
  wire                gowinLut_119_I0;
  wire                gowinLut_119_I1;
  wire                gowinLut_120_I0;
  wire                gowinLut_120_I1;
  wire                gowinLut_121_I0;
  wire                gowinLut_121_I1;
  wire                gowinLut_122_I0;
  wire                gowinLut_122_I1;
  wire                gowinLut_123_I0;
  wire                gowinLut_123_I1;
  wire                gowinLut_124_I0;
  wire                gowinLut_124_I1;
  wire                gowinLut_125_I0;
  wire                gowinLut_125_I1;
  wire                gowinLut_125_I2;
  wire                gowinLut_125_I3;
  wire                gowinLut_126_I0;
  wire                gowinLut_126_I1;
  wire                gowinLut_126_I2;
  wire                gowinLut_126_I3;
  wire                gowinLut_127_I0;
  wire                gowinLut_127_I1;
  wire                gowinLut_128_I0;
  wire                gowinLut_128_I1;
  wire                gowinLut_129_I0;
  wire                gowinLut_129_I1;
  wire                gowinLut_130_I0;
  wire                gowinLut_130_I1;
  wire                gowinLut_131_I0;
  wire                gowinLut_131_I1;
  wire                gowinLut_132_I0;
  wire                gowinLut_132_I1;
  wire                gowinLut_133_I0;
  wire                gowinLut_133_I1;
  wire                gowinLut_134_I0;
  wire                gowinLut_134_I1;
  wire                gowinLut_135_I0;
  wire                gowinLut_135_I1;
  wire                gowinLut_136_I0;
  wire                gowinLut_136_I1;
  wire                gowinLut_137_I0;
  wire                gowinLut_137_I1;
  wire                gowinLut_138_I0;
  wire                gowinLut_138_I1;
  wire                gowinLut_139_I0;
  wire                gowinLut_139_I1;
  wire                gowinLut_140_I0;
  wire                gowinLut_140_I1;
  wire                gowinLut_141_I0;
  wire                gowinLut_141_I1;
  wire                gowinLut_142_I0;
  wire                gowinLut_142_I1;
  wire                gowinLut_143_I0;
  wire                gowinLut_143_I1;
  wire                gowinLut_144_I0;
  wire                gowinLut_144_I1;
  wire                gowinLut_145_I0;
  wire                gowinLut_145_I1;
  wire                gowinLut_146_I0;
  wire                gowinLut_146_I1;
  wire                gowinLut_147_I0;
  wire                gowinLut_147_I1;
  wire                gowinLut_148_I0;
  wire                gowinLut_148_I1;
  wire                gowinLut_149_I0;
  wire                gowinLut_149_I1;
  wire                gowinLut_150_I0;
  wire                gowinLut_150_I1;
  wire                gowinLut_151_I0;
  wire                gowinLut_151_I1;
  wire                gowinLut_152_I0;
  wire                gowinLut_152_I1;
  wire                gowinLut_153_I0;
  wire                gowinLut_153_I1;
  wire                gowinLut_154_I0;
  wire                gowinLut_154_I1;
  wire                gowinLut_155_I0;
  wire                gowinLut_155_I1;
  wire                gowinLut_156_I0;
  wire                gowinLut_156_I1;
  wire                gowinLut_157_I0;
  wire                gowinLut_157_I1;
  wire                gowinLut_158_I0;
  wire                gowinLut_158_I1;
  wire                gowinLut_159_I0;
  wire                gowinLut_159_I1;
  wire                gowinLut_159_I2;
  wire                gowinLut_159_I3;
  wire                gowinLut_160_I0;
  wire                gowinLut_160_I1;
  wire                gowinLut_160_I2;
  wire                gowinLut_160_I3;
  wire                gowinLut_161_I0;
  wire                gowinLut_161_I1;
  wire                gowinLut_161_I2;
  wire                gowinLut_161_I3;
  wire                gowinLut_162_I0;
  wire                gowinLut_162_I1;
  wire                gowinLut_162_I2;
  wire                gowinLut_162_I3;
  wire                gowinLut_163_I0;
  wire                gowinLut_163_I1;
  wire                gowinLut_163_I2;
  wire                gowinLut_163_I3;
  wire                gowinLut_164_I0;
  wire                gowinLut_164_I1;
  wire                gowinLut_164_I2;
  wire                gowinLut_164_I3;
  wire                gowinLut_165_I0;
  wire                gowinLut_165_I1;
  wire                gowinLut_165_I2;
  wire                gowinLut_165_I3;
  wire                gowinLut_166_I0;
  wire                gowinLut_166_I1;
  wire                gowinLut_166_I2;
  wire                gowinLut_166_I3;
  wire                gowinLut_167_I0;
  wire                gowinLut_167_I1;
  wire                gowinLut_167_I2;
  wire                gowinLut_167_I3;
  wire                gowinLut_168_I0;
  wire                gowinLut_168_I1;
  wire                gowinLut_168_I2;
  wire                gowinLut_168_I3;
  wire                gowinLut_169_I0;
  wire                gowinLut_169_I1;
  wire                gowinLut_169_I2;
  wire                gowinLut_169_I3;
  wire                gowinLut_170_I0;
  wire                gowinLut_170_I1;
  wire                gowinLut_170_I2;
  wire                gowinLut_170_I3;
  wire                gowinLut_171_I0;
  wire                gowinLut_171_I1;
  wire                gowinLut_171_I2;
  wire                gowinLut_171_I3;
  wire                gowinLut_172_I0;
  wire                gowinLut_172_I1;
  wire                gowinLut_172_I2;
  wire                gowinLut_172_I3;
  wire                gowinLut_173_I0;
  wire                gowinLut_173_I1;
  wire                gowinLut_173_I2;
  wire                gowinLut_173_I3;
  wire                gowinLut_174_I0;
  wire                gowinLut_174_I1;
  wire                gowinLut_174_I2;
  wire                gowinLut_174_I3;
  wire                gowinLut_175_I0;
  wire                gowinLut_175_I1;
  wire                gowinLut_175_I2;
  wire                gowinLut_175_I3;
  wire                gowinLut_176_I0;
  wire                gowinLut_176_I1;
  wire                gowinLut_176_I2;
  wire                gowinLut_176_I3;
  wire                gowinLut_177_I0;
  wire                gowinLut_177_I1;
  wire                gowinLut_177_I2;
  wire                gowinLut_177_I3;
  wire                gowinLut_178_I0;
  wire                gowinLut_178_I1;
  wire                gowinLut_178_I2;
  wire                gowinLut_178_I3;
  wire                gowinLut_179_I0;
  wire                gowinLut_179_I1;
  wire                gowinLut_179_I2;
  wire                gowinLut_179_I3;
  wire                gowinLut_180_I0;
  wire                gowinLut_180_I1;
  wire                gowinLut_180_I2;
  wire                gowinLut_180_I3;
  wire                gowinLut_181_I0;
  wire                gowinLut_181_I1;
  wire                gowinLut_181_I2;
  wire                gowinLut_181_I3;
  wire                gowinLut_182_I0;
  wire                gowinLut_182_I1;
  wire                gowinLut_182_I2;
  wire                gowinLut_182_I3;
  wire                gowinLut_183_I0;
  wire                gowinLut_183_I1;
  wire                gowinLut_183_I2;
  wire                gowinLut_183_I3;
  wire                gowinLut_184_I0;
  wire                gowinLut_184_I1;
  wire                gowinLut_184_I2;
  wire                gowinLut_184_I3;
  wire                gowinLut_185_I0;
  wire                gowinLut_185_I1;
  wire                gowinLut_185_I2;
  wire                gowinLut_185_I3;
  wire                gowinLut_186_I0;
  wire                gowinLut_186_I1;
  wire                gowinLut_186_I2;
  wire                gowinLut_186_I3;
  wire                gowinLut_187_I0;
  wire                gowinLut_187_I1;
  wire                gowinLut_187_I2;
  wire                gowinLut_187_I3;
  wire                gowinLut_188_I0;
  wire                gowinLut_188_I1;
  wire                gowinLut_188_I2;
  wire                gowinLut_188_I3;
  wire                gowinLut_189_I0;
  wire                gowinLut_189_I1;
  wire                gowinLut_189_I2;
  wire                gowinLut_189_I3;
  wire                gowinLut_190_I0;
  wire                gowinLut_190_I1;
  wire                gowinLut_190_I2;
  wire                gowinLut_190_I3;
  wire                gowinLut_191_I0;
  wire                gowinLut_191_I1;
  wire                gowinLut_191_I2;
  wire                gowinLut_191_I3;
  wire                gowinLut_192_I0;
  wire                gowinLut_192_I1;
  wire                gowinLut_192_I2;
  wire                gowinLut_192_I3;
  wire                gowinLut_193_I0;
  wire                gowinLut_193_I1;
  wire                gowinLut_193_I2;
  wire                gowinLut_193_I3;
  wire                gowinLut_194_I0;
  wire                gowinLut_194_I1;
  wire                gowinLut_194_I2;
  wire                gowinLut_194_I3;
  wire                gowinLut_195_I0;
  wire                gowinLut_195_I1;
  wire                gowinLut_195_I2;
  wire                gowinLut_195_I3;
  wire                execute_AreaMul_unit_arithmetic;
  wire                execute_AreaMul_unit_advance;
  reg        [31:0]   RegFilePlugin_regFile_spinal_port0;
  reg        [31:0]   RegFilePlugin_regFile_spinal_port1;
  wire                gowinLut_F;
  wire                gowinLut_1_F;
  wire                gowinLut_2_F;
  wire                gowinLut_3_F;
  wire                gowinLut_4_F;
  wire                gowinLut_5_F;
  wire                gowinLut_6_F;
  wire                gowinLut_7_F;
  wire                gowinLut_8_F;
  wire                gowinLut_9_F;
  wire                gowinLut_10_F;
  wire                gowinLut_11_F;
  wire                gowinLut_12_F;
  wire                gowinLut_13_F;
  wire                gowinLut_14_F;
  wire                gowinLut_15_F;
  wire                gowinLut_16_F;
  wire                gowinLut_17_F;
  wire                gowinLut_18_F;
  wire                gowinLut_19_F;
  wire                gowinLut_20_F;
  wire                gowinLut_21_F;
  wire                gowinLut_22_F;
  wire                gowinLut_23_F;
  wire                gowinLut_24_F;
  wire                wideMux_O;
  wire                wideMux_1_O;
  wire                wideMux_2_O;
  wire                wideMux_3_O;
  wire                wideMux_4_O;
  wire                wideMux_5_O;
  wire                wideMux_6_O;
  wire                wideMux_7_O;
  wire                wideMux_8_O;
  wire                wideMux_9_O;
  wire                wideMux_10_O;
  wire                wideMux_11_O;
  wire                wideMux_12_O;
  wire                wideMux_13_O;
  wire                wideMux_14_O;
  wire                wideMux_15_O;
  wire                wideMux_16_O;
  wire                wideMux_17_O;
  wire                wideMux_18_O;
  wire                wideMux_19_O;
  wire                wideMux_20_O;
  wire                wideMux_21_O;
  wire                gowinLut_25_F;
  wire                gowinLut_26_F;
  wire                wideMux_22_O;
  wire                wideMux_23_O;
  wire                wideMux_24_O;
  wire                wideMux_25_O;
  wire                wideMux_26_O;
  wire                wideMux_27_O;
  wire                wideMux_28_O;
  wire                wideMux_29_O;
  wire                wideMux_30_O;
  wire                wideMux_31_O;
  wire                wideMux_32_O;
  wire                wideMux_33_O;
  wire                wideMux_34_O;
  wire                wideMux_35_O;
  wire                wideMux_36_O;
  wire                wideMux_37_O;
  wire                wideMux_38_O;
  wire                wideMux_39_O;
  wire                wideMux_40_O;
  wire                wideMux_41_O;
  wire                wideMux_42_O;
  wire                wideMux_43_O;
  wire                wideMux_44_O;
  wire                wideMux_45_O;
  wire                wideMux_46_O;
  wire                wideMux_47_O;
  wire                wideMux_48_O;
  wire                wideMux_49_O;
  wire                wideMux_50_O;
  wire                wideMux_51_O;
  wire                wideMux_52_O;
  wire                wideMux_53_O;
  wire                gowinLut_27_F;
  wire                gowinLut_28_F;
  wire                gowinLut_29_F;
  wire                gowinLut_30_F;
  wire                gowinLut_31_F;
  wire                gowinLut_32_F;
  wire                gowinLut_33_F;
  wire                gowinLut_34_F;
  wire                gowinLut_35_F;
  wire                gowinLut_36_F;
  wire                gowinLut_37_F;
  wire                gowinLut_38_F;
  wire                gowinLut_39_F;
  wire                gowinLut_40_F;
  wire                gowinLut_41_F;
  wire                gowinLut_42_F;
  wire                gowinLut_43_F;
  wire                gowinLut_44_F;
  wire                gowinLut_45_F;
  wire                gowinLut_46_F;
  wire                gowinLut_47_F;
  wire                gowinLut_48_F;
  wire                gowinLut_49_F;
  wire                gowinLut_50_F;
  wire                gowinLut_51_F;
  wire                gowinLut_52_F;
  wire                gowinLut_53_F;
  wire                gowinLut_54_F;
  wire                gowinLut_55_F;
  wire                gowinLut_56_F;
  wire                gowinLut_57_F;
  wire                gowinLut_58_F;
  wire                wideMux_54_O;
  wire                wideMux_55_O;
  wire                wideMux_56_O;
  wire                wideMux_57_O;
  wire                wideMux_58_O;
  wire                wideMux_59_O;
  wire                wideMux_60_O;
  wire                gowinLut_59_F;
  wire                gowinLut_60_F;
  wire                gowinLut_61_F;
  wire                wideMux_61_O;
  wire                gowinLut_62_F;
  wire                wideMux_62_O;
  wire                gowinLut_63_F;
  wire                wideMux_63_O;
  wire                gowinLut_64_F;
  wire                wideMux_64_O;
  wire                gowinLut_65_F;
  wire                wideMux_65_O;
  wire                gowinLut_66_F;
  wire                wideMux_66_O;
  wire                gowinLut_67_F;
  wire                wideMux_67_O;
  wire                gowinLut_68_F;
  wire                wideMux_68_O;
  wire                gowinLut_69_F;
  wire                wideMux_69_O;
  wire                gowinLut_70_F;
  wire                gowinLut_71_F;
  wire                gowinLut_72_F;
  wire                gowinLut_73_F;
  wire                gowinLut_74_F;
  wire                gowinLut_75_F;
  wire                gowinLut_76_F;
  wire                gowinLut_77_F;
  wire                gowinLut_78_F;
  wire                gowinLut_79_F;
  wire                gowinLut_80_F;
  wire                gowinLut_81_F;
  wire                gowinLut_82_F;
  wire                gowinLut_83_F;
  wire                gowinLut_84_F;
  wire                gowinLut_85_F;
  wire                gowinLut_86_F;
  wire                gowinLut_87_F;
  wire                gowinLut_88_F;
  wire                gowinLut_89_F;
  wire                gowinLut_90_F;
  wire                addSubBit_SUM;
  wire                addSubBit_COUT;
  wire                addSubBit_1_SUM;
  wire                addSubBit_1_COUT;
  wire                addSubBit_2_SUM;
  wire                addSubBit_2_COUT;
  wire                addSubBit_3_SUM;
  wire                addSubBit_3_COUT;
  wire                addSubBit_4_SUM;
  wire                addSubBit_4_COUT;
  wire                addSubBit_5_SUM;
  wire                addSubBit_5_COUT;
  wire                addSubBit_6_SUM;
  wire                addSubBit_6_COUT;
  wire                addSubBit_7_SUM;
  wire                addSubBit_7_COUT;
  wire                addSubBit_8_SUM;
  wire                addSubBit_8_COUT;
  wire                addSubBit_9_SUM;
  wire                addSubBit_9_COUT;
  wire                addSubBit_10_SUM;
  wire                addSubBit_10_COUT;
  wire                addSubBit_11_SUM;
  wire                addSubBit_11_COUT;
  wire                addSubBit_12_SUM;
  wire                addSubBit_12_COUT;
  wire                addSubBit_13_SUM;
  wire                addSubBit_13_COUT;
  wire                addSubBit_14_SUM;
  wire                addSubBit_14_COUT;
  wire                addSubBit_15_SUM;
  wire                addSubBit_15_COUT;
  wire                addSubBit_16_SUM;
  wire                addSubBit_16_COUT;
  wire                addSubBit_17_SUM;
  wire                addSubBit_17_COUT;
  wire                addSubBit_18_SUM;
  wire                addSubBit_18_COUT;
  wire                addSubBit_19_SUM;
  wire                addSubBit_19_COUT;
  wire                addSubBit_20_SUM;
  wire                addSubBit_20_COUT;
  wire                addSubBit_21_SUM;
  wire                addSubBit_21_COUT;
  wire                addSubBit_22_SUM;
  wire                addSubBit_22_COUT;
  wire                addSubBit_23_SUM;
  wire                addSubBit_23_COUT;
  wire                addSubBit_24_SUM;
  wire                addSubBit_24_COUT;
  wire                addSubBit_25_SUM;
  wire                addSubBit_25_COUT;
  wire                addSubBit_26_SUM;
  wire                addSubBit_26_COUT;
  wire                addSubBit_27_SUM;
  wire                addSubBit_27_COUT;
  wire                addSubBit_28_SUM;
  wire                addSubBit_28_COUT;
  wire                addSubBit_29_SUM;
  wire                addSubBit_29_COUT;
  wire                addSubBit_30_SUM;
  wire                addSubBit_30_COUT;
  wire                addSubBit_31_SUM;
  wire                addSubBit_31_COUT;
  wire                gowinLut_91_F;
  wire                gowinLut_92_F;
  wire                gowinLut_93_F;
  wire                gowinLut_94_F;
  wire                gowinLut_95_F;
  wire                gowinLut_96_F;
  wire                gowinLut_97_F;
  wire                gowinLut_98_F;
  wire                gowinLut_99_F;
  wire                gowinLut_100_F;
  wire                gowinLut_101_F;
  wire                gowinLut_102_F;
  wire                gowinLut_103_F;
  wire                gowinLut_104_F;
  wire                gowinLut_105_F;
  wire                gowinLut_106_F;
  wire                gowinLut_107_F;
  wire                gowinLut_108_F;
  wire                gowinLut_109_F;
  wire                gowinLut_110_F;
  wire                gowinLut_111_F;
  wire                gowinLut_112_F;
  wire                gowinLut_113_F;
  wire                gowinLut_114_F;
  wire                gowinLut_115_F;
  wire                gowinLut_116_F;
  wire                gowinLut_117_F;
  wire                gowinLut_118_F;
  wire                gowinLut_119_F;
  wire                gowinLut_120_F;
  wire                gowinLut_121_F;
  wire                gowinLut_122_F;
  wire                gowinLut_123_F;
  wire                gowinLut_124_F;
  wire                gowinLut_125_F;
  wire                gowinLut_126_F;
  wire                gowinLut_127_F;
  wire                gowinLut_128_F;
  wire                gowinLut_129_F;
  wire                gowinLut_130_F;
  wire                gowinLut_131_F;
  wire                gowinLut_132_F;
  wire                gowinLut_133_F;
  wire                gowinLut_134_F;
  wire                gowinLut_135_F;
  wire                gowinLut_136_F;
  wire                gowinLut_137_F;
  wire                gowinLut_138_F;
  wire                gowinLut_139_F;
  wire                gowinLut_140_F;
  wire                gowinLut_141_F;
  wire                gowinLut_142_F;
  wire                gowinLut_143_F;
  wire                gowinLut_144_F;
  wire                gowinLut_145_F;
  wire                gowinLut_146_F;
  wire                gowinLut_147_F;
  wire                gowinLut_148_F;
  wire                gowinLut_149_F;
  wire                gowinLut_150_F;
  wire                gowinLut_151_F;
  wire                gowinLut_152_F;
  wire                gowinLut_153_F;
  wire                gowinLut_154_F;
  wire                gowinLut_155_F;
  wire                gowinLut_156_F;
  wire                gowinLut_157_F;
  wire                gowinLut_158_F;
  wire                gowinLut_159_F;
  wire                gowinLut_160_F;
  wire                gowinLut_161_F;
  wire                gowinLut_162_F;
  wire                gowinLut_163_F;
  wire                gowinLut_164_F;
  wire                gowinLut_165_F;
  wire                gowinLut_166_F;
  wire                gowinLut_167_F;
  wire                gowinLut_168_F;
  wire                gowinLut_169_F;
  wire                gowinLut_170_F;
  wire                gowinLut_171_F;
  wire                gowinLut_172_F;
  wire                gowinLut_173_F;
  wire                gowinLut_174_F;
  wire                gowinLut_175_F;
  wire                gowinLut_176_F;
  wire                gowinLut_177_F;
  wire                gowinLut_178_F;
  wire                gowinLut_179_F;
  wire                gowinLut_180_F;
  wire                gowinLut_181_F;
  wire                gowinLut_182_F;
  wire                gowinLut_183_F;
  wire                gowinLut_184_F;
  wire                gowinLut_185_F;
  wire                gowinLut_186_F;
  wire                gowinLut_187_F;
  wire                gowinLut_188_F;
  wire                gowinLut_189_F;
  wire                gowinLut_190_F;
  wire                gowinLut_191_F;
  wire                gowinLut_192_F;
  wire                gowinLut_193_F;
  wire                gowinLut_194_F;
  wire                gowinLut_195_F;
  wire       [31:0]   execute_AreaMul_unit_writeData;
  wire                execute_AreaMul_unit_readyInMem;
  wire       [0:0]    _zz_execute_REGFILE_WRITE_VALID;
  wire                _zz_execute_REGFILE_WRITE_VALID_1;
  wire                _zz_execute_REGFILE_WRITE_VALID_2;
  wire                _zz_execute_REGFILE_WRITE_VALID_3;
  wire                _zz_execute_REGFILE_WRITE_VALID_4;
  wire       [0:0]    _zz_execute_BYPASSABLE_MEMORY_STAGE;
  wire       [0:0]    _zz_execute_RS2_USE;
  wire       [0:0]    _zz_execute_RS1_USE;
  wire       [0:0]    _zz_memory_BYPASSABLE_MEMORY_STAGE;
  wire       [0:0]    _zz_execute_SRC_LESS_UNSIGNED;
  wire       [0:0]    _zz_execute_SRC_USE_SUB_LESS;
  wire       [0:0]    _zz_execute_SRC2_FORCE_ZERO;
  wire       [0:0]    _zz_execute_IS_MUL;
  wire       [0:0]    _zz_execute_CSR_READ_OPCODE;
  wire       [0:0]    _zz_execute_CSR_WRITE_OPCODE;
  wire       [0:0]    _zz_execute_IS_CSR_1;
  wire       [0:0]    _zz_memory_MEMORY_STORE;
  wire       [0:0]    _zz_memory_MEMORY_ENABLE_1;
  wire       [0:0]    _zz_execute_MEMORY_STORE;
  wire       [0:0]    _zz_execute_MEMORY_ENABLE_1;
  wire       [2:0]    _zz__zz_AreaFetch_jump_pcLoad_payload_1;
  reg        [31:0]   _zz_AreaFetch_jump_pcLoad_payload_4;
  wire       [1:0]    _zz_AreaFetch_jump_pcLoad_payload_5;
  wire       [19:0]   _zz__zz_AreaFetch_delta;
  wire       [11:0]   _zz__zz_AreaFetch_delta_2;
  wire       [8:0]    _zz_AreaFetch_delta_4;
  wire       [0:0]    _zz_AreaFetch_delta_5;
  wire       [1:0]    _zz_AreaFetch_delta_6;
  wire       [5:0]    _zz_AreaFetch_delta_7;
  wire       [31:0]   _zz_AreaFetch_delta_8;
  wire       [2:0]    _zz_AreaFetch_delta_9;
  wire       [19:0]   _zz__zz_AreaFetch_offset_4;
  wire       [11:0]   _zz__zz_AreaFetch_offset_6;
  wire       [31:0]   _zz_AreaFetch_offset_8;
  wire                _zz_AreaFetch_offset_9;
  wire                _zz_AreaFetch_offset_10;
  wire                _zz_AreaFetch_offset_11;
  wire       [10:0]   _zz_AreaFetch_sum_3;
  wire       [31:0]   _zz__zz_decode_IS_MUL;
  wire                _zz__zz_decode_IS_MUL_1;
  wire                _zz__zz_decode_IS_MUL_2;
  wire       [0:0]    _zz__zz_decode_IS_MUL_3;
  wire                _zz__zz_decode_IS_MUL_4;
  wire       [31:0]   _zz__zz_decode_IS_MUL_5;
  wire       [31:0]   _zz__zz_decode_IS_MUL_6;
  wire       [31:0]   _zz__zz_decode_IS_MUL_7;
  wire       [31:0]   _zz__zz_decode_IS_MUL_8;
  wire       [0:0]    _zz__zz_decode_IS_MUL_9;
  wire                _zz__zz_decode_IS_MUL_10;
  wire                _zz__zz_decode_IS_MUL_11;
  wire       [19:0]   _zz__zz_decode_IS_MUL_12;
  wire                _zz__zz_decode_IS_MUL_13;
  wire       [0:0]    _zz__zz_decode_IS_MUL_14;
  wire       [31:0]   _zz__zz_decode_IS_MUL_15;
  wire                _zz__zz_decode_IS_MUL_16;
  wire                _zz__zz_decode_IS_MUL_17;
  wire                _zz__zz_decode_IS_MUL_18;
  wire       [0:0]    _zz__zz_decode_IS_MUL_19;
  wire       [0:0]    _zz__zz_decode_IS_MUL_20;
  wire       [31:0]   _zz__zz_decode_IS_MUL_21;
  wire       [0:0]    _zz__zz_decode_IS_MUL_22;
  wire       [31:0]   _zz__zz_decode_IS_MUL_23;
  wire       [15:0]   _zz__zz_decode_IS_MUL_24;
  wire       [0:0]    _zz__zz_decode_IS_MUL_25;
  wire                _zz__zz_decode_IS_MUL_26;
  wire       [31:0]   _zz__zz_decode_IS_MUL_27;
  wire       [31:0]   _zz__zz_decode_IS_MUL_28;
  wire       [0:0]    _zz__zz_decode_IS_MUL_29;
  wire       [0:0]    _zz__zz_decode_IS_MUL_30;
  wire       [31:0]   _zz__zz_decode_IS_MUL_31;
  wire       [0:0]    _zz__zz_decode_IS_MUL_32;
  wire       [31:0]   _zz__zz_decode_IS_MUL_33;
  wire       [12:0]   _zz__zz_decode_IS_MUL_34;
  wire       [1:0]    _zz__zz_decode_IS_MUL_35;
  wire       [31:0]   _zz__zz_decode_IS_MUL_36;
  wire       [31:0]   _zz__zz_decode_IS_MUL_37;
  wire       [31:0]   _zz__zz_decode_IS_MUL_38;
  wire       [31:0]   _zz__zz_decode_IS_MUL_39;
  wire                _zz__zz_decode_IS_MUL_40;
  wire                _zz__zz_decode_IS_MUL_41;
  wire       [0:0]    _zz__zz_decode_IS_MUL_42;
  wire       [0:0]    _zz__zz_decode_IS_MUL_43;
  wire       [31:0]   _zz__zz_decode_IS_MUL_44;
  wire       [0:0]    _zz__zz_decode_IS_MUL_45;
  wire                _zz__zz_decode_IS_MUL_46;
  wire       [9:0]    _zz__zz_decode_IS_MUL_47;
  wire       [0:0]    _zz__zz_decode_IS_MUL_48;
  wire       [31:0]   _zz__zz_decode_IS_MUL_49;
  wire                _zz__zz_decode_IS_MUL_50;
  wire       [0:0]    _zz__zz_decode_IS_MUL_51;
  wire       [31:0]   _zz__zz_decode_IS_MUL_52;
  wire       [0:0]    _zz__zz_decode_IS_MUL_53;
  wire       [31:0]   _zz__zz_decode_IS_MUL_54;
  wire       [0:0]    _zz__zz_decode_IS_MUL_55;
  wire       [0:0]    _zz__zz_decode_IS_MUL_56;
  wire       [4:0]    _zz__zz_decode_IS_MUL_57;
  wire       [31:0]   _zz__zz_decode_IS_MUL_58;
  wire       [31:0]   _zz__zz_decode_IS_MUL_59;
  wire                _zz__zz_decode_IS_MUL_60;
  wire       [31:0]   _zz__zz_decode_IS_MUL_61;
  wire       [0:0]    _zz__zz_decode_IS_MUL_62;
  wire       [31:0]   _zz__zz_decode_IS_MUL_63;
  wire       [31:0]   _zz__zz_decode_IS_MUL_64;
  wire       [1:0]    _zz__zz_decode_IS_MUL_65;
  wire                _zz__zz_decode_IS_MUL_66;
  wire                _zz__zz_decode_IS_MUL_67;
  wire       [6:0]    _zz__zz_decode_IS_MUL_68;
  wire       [1:0]    _zz__zz_decode_IS_MUL_69;
  wire       [31:0]   _zz__zz_decode_IS_MUL_70;
  wire       [31:0]   _zz__zz_decode_IS_MUL_71;
  wire                _zz__zz_decode_IS_MUL_72;
  wire                _zz__zz_decode_IS_MUL_73;
  wire       [31:0]   _zz__zz_decode_IS_MUL_74;
  wire       [0:0]    _zz__zz_decode_IS_MUL_75;
  wire       [0:0]    _zz__zz_decode_IS_MUL_76;
  wire       [31:0]   _zz__zz_decode_IS_MUL_77;
  wire       [31:0]   _zz__zz_decode_IS_MUL_78;
  wire       [2:0]    _zz__zz_decode_IS_MUL_79;
  wire       [0:0]    _zz__zz_decode_IS_MUL_80;
  wire       [0:0]    _zz__zz_decode_IS_MUL_81;
  wire       [31:0]   _zz__zz_decode_IS_MUL_82;
  wire       [3:0]    _zz__zz_decode_IS_MUL_83;
  wire       [0:0]    _zz__zz_decode_IS_MUL_84;
  wire       [31:0]   _zz__zz_decode_IS_MUL_85;
  wire       [31:0]   _zz__zz_decode_IS_MUL_86;
  wire                _zz__zz_decode_IS_MUL_87;
  wire       [0:0]    _zz__zz_decode_IS_MUL_88;
  wire       [31:0]   _zz__zz_decode_IS_MUL_89;
  wire       [1:0]    _zz__zz_decode_IS_MUL_90;
  wire       [31:0]   _zz__zz_decode_IS_MUL_91;
  wire       [31:0]   _zz__zz_decode_IS_MUL_92;
  wire       [31:0]   _zz__zz_decode_IS_MUL_93;
  wire       [31:0]   _zz__zz_decode_IS_MUL_94;
  wire       [0:0]    _zz__zz_decode_IS_MUL_95;
  wire       [1:0]    _zz__zz_decode_IS_MUL_96;
  wire       [31:0]   _zz__zz_decode_IS_MUL_97;
  wire       [31:0]   _zz__zz_decode_IS_MUL_98;
  wire       [0:0]    _zz__zz_decode_IS_MUL_99;
  wire       [1:0]    _zz__zz_decode_IS_MUL_100;
  wire       [31:0]   _zz__zz_decode_IS_MUL_101;
  wire       [31:0]   _zz__zz_decode_IS_MUL_102;
  wire                _zz_RegFilePlugin_regFile_port;
  wire                _zz__zz_I0_1;
  wire                _zz_RegFilePlugin_regFile_port_1;
  wire                _zz__zz_I0;
  wire       [31:0]   _zz__zz_execute_AreaSrc_a;
  wire       [4:0]    _zz__zz_execute_AreaSrc_a_1;
  wire       [4:0]    _zz_execute_AreaMul_index;
  wire       [31:0]   _zz__zz_io_debugPc;
  wire                execute_SUBTYPE;
  wire       [31:0]   execute_REGFILE_WRITE_DATA;
  wire       [1:0]    execute_MEMORY_ADDRESS_LOW;
  wire                decode_DO_EBREAK;
  wire                decode_SRC2_FORCE_ZERO;
  wire                decode_IS_MUL;
  wire       [1:0]    decode_SHIFT_CTRL;
  wire       [1:0]    _zz_decode_SHIFT_CTRL;
  wire       [1:0]    decode_ALU_BITWISE_CTRL;
  wire       [1:0]    _zz_decode_ALU_BITWISE_CTRL;
  wire                decode_SRC_LESS_UNSIGNED;
  wire       [1:0]    decode_ALU_CTRL;
  wire       [1:0]    _zz_decode_ALU_CTRL;
  wire       [0:0]    decode_ENV_CTRL;
  wire       [0:0]    _zz_decode_ENV_CTRL;
  wire                decode_IS_CSR;
  wire                decode_RS2_USE;
  wire                decode_MEMORY_STORE;
  wire                decode_BYPASSABLE_MEMORY_STAGE;
  wire                decode_REGFILE_WRITE_VALID;
  wire       [1:0]    decode_SRC2_CTRL;
  wire       [1:0]    _zz_decode_SRC2_CTRL;
  wire                decode_RS1_USE;
  wire                decode_MEMORY_ENABLE;
  wire       [1:0]    decode_SRC1_CTRL;
  wire       [1:0]    _zz_decode_SRC1_CTRL;
  wire                decode_CSR_READ_OPCODE;
  wire                decode_CSR_WRITE_OPCODE;
  wire       [31:0]   memory_FORMAL_PC_NEXT;
  wire       [31:0]   execute_FORMAL_PC_NEXT;
  wire       [31:0]   decode_FORMAL_PC_NEXT;
  wire                execute_DO_EBREAK;
  wire                decode_IS_EBREAK;
  wire       [31:0]   execute_EX_RESULT;
  wire                execute_REGFILE_WRITE_VALID;
  wire       [1:0]    execute_SRC2_CTRL;
  wire       [1:0]    _zz_execute_SRC2_CTRL;
  wire       [31:0]   AreaPipeline_di;
  wire                execute_BYPASSABLE_MEMORY_STAGE;
  wire                execute_IS_SLT;
  wire                execute_USE_LOGIC;
  wire                memory_SIGN;
  wire                memory_FILL;
  wire       [31:0]   execute_BRANCH_CALC;
  wire                execute_BRANCH_DO;
  wire                execute_SRC_LESS;
  wire       [31:0]   execute_LOGIC_DATA;
  wire       [31:0]   execute_SRC_ADD_SUB;
  wire                execute_RS2_USE;
  wire                execute_RS1_USE;
  wire                memory_BYPASSABLE_MEMORY_STAGE;
  wire                memory_REGFILE_WRITE_VALID;
  wire                decode_SRC_USE_SUB_LESS;
  wire                decode_SRC_ADD_ZERO;
  wire                execute_SRC_LESS_UNSIGNED;
  wire                execute_SRC_USE_SUB_LESS;
  wire                execute_SRC2_FORCE_ZERO;
  reg        [31:0]   execute_AreaSrc_b;
  reg        [31:0]   execute_AreaSrc_a;
  wire       [1:0]    execute_SRC1_CTRL;
  wire       [1:0]    _zz_execute_SRC1_CTRL;
  wire       [1:0]    execute_ALU_BITWISE_CTRL;
  wire       [1:0]    _zz_execute_ALU_BITWISE_CTRL;
  wire       [1:0]    execute_ALU_CTRL;
  wire       [1:0]    _zz_execute_ALU_CTRL;
  wire       [1:0]    execute_SHIFT_CTRL;
  wire       [1:0]    _zz_execute_SHIFT_CTRL;
  wire                execute_IS_MUL;
  wire       [31:0]   execute_SRC2;
  reg                 _zz_1;
  wire       [31:0]   _zz_I0;
  wire       [31:0]   _zz_I0_1;
  wire       [1:0]    _zz_decode_BRANCH_CTRL;
  wire       [1:0]    _zz_decode_SHIFT_CTRL_1;
  wire       [1:0]    _zz_decode_ALU_BITWISE_CTRL_1;
  wire       [1:0]    _zz_decode_ALU_CTRL_1;
  wire       [0:0]    _zz_decode_ENV_CTRL_1;
  wire       [1:0]    _zz_decode_SRC2_CTRL_1;
  wire       [1:0]    _zz_decode_SRC1_CTRL_1;
  reg        [31:0]   _zz_csrData;
  wire       [31:0]   execute_SRC1;
  wire                execute_CSR_READ_OPCODE;
  wire                execute_CSR_WRITE_OPCODE;
  wire                execute_IS_CSR;
  wire       [0:0]    execute_ENV_CTRL;
  wire       [0:0]    _zz_execute_ENV_CTRL;
  wire       [0:0]    memory_ENV_CTRL;
  wire       [0:0]    _zz_memory_ENV_CTRL;
  wire                memory_SUBTYPE;
  wire       [31:0]   memory_REGFILE_WRITE_DATA;
  wire       [31:0]   AreaHazard_forward;
  wire       [1:0]    memory_MEMORY_ADDRESS_LOW;
  wire       [31:0]   memory_MEMORY_READ_DATA;
  wire                memory_MEMORY_STORE;
  wire                memory_MEMORY_ENABLE;
  wire       [31:0]   execute_SRC_ADD;
  wire       [31:0]   execute_RS2;
  wire                execute_MEMORY_STORE;
  wire                execute_MEMORY_ENABLE;
  wire                execute_ALIGNEMENT_FAULT;
  wire       [31:0]   execute_PC;
  wire       [31:0]   execute_RS1;
  wire       [1:0]    execute_BRANCH_CTRL;
  wire       [1:0]    _zz_execute_BRANCH_CTRL;
  wire       [31:0]   execute_INSTRUCTION;
  wire       [1:0]    decode_BRANCH_CTRL;
  wire       [1:0]    _zz_decode_BRANCH_CTRL_1;
  wire       [31:0]   decode_INSTRUCTION;
  reg        [31:0]   _zz_execute_to_memory_FORMAL_PC_NEXT;
  reg        [31:0]   _zz_decode_to_execute_FORMAL_PC_NEXT;
  wire       [31:0]   decode_PC;
  wire       [31:0]   memory_PC;
  wire       [31:0]   memory_INSTRUCTION;
  wire                decode_arbitration_haltItself;
  reg                 decode_arbitration_haltByOther;
  reg                 decode_arbitration_removeIt;
  wire                decode_arbitration_flushIt;
  reg                 decode_arbitration_flushNext;
  reg                 decode_arbitration_isValid;
  wire                decode_arbitration_isStuck;
  wire                decode_arbitration_isStuckByOthers;
  wire                decode_arbitration_isFlushed;
  wire                decode_arbitration_isMoving;
  wire                decode_arbitration_isFiring;
  reg                 execute_arbitration_haltItself;
  reg                 execute_arbitration_haltByOther;
  reg                 execute_arbitration_removeIt;
  reg                 execute_arbitration_flushIt;
  reg                 execute_arbitration_flushNext;
  reg                 execute_arbitration_isValid;
  wire                execute_arbitration_isStuck;
  wire                execute_arbitration_isStuckByOthers;
  wire                execute_arbitration_isFlushed;
  wire                execute_arbitration_isMoving;
  wire                execute_arbitration_isFiring;
  reg                 memory_arbitration_haltItself;
  wire                memory_arbitration_haltByOther;
  reg                 memory_arbitration_removeIt;
  wire                memory_arbitration_flushIt;
  reg                 memory_arbitration_flushNext;
  reg                 memory_arbitration_isValid;
  wire                memory_arbitration_isStuck;
  wire                memory_arbitration_isStuckByOthers;
  wire                memory_arbitration_isFlushed;
  wire                memory_arbitration_isMoving;
  wire                memory_arbitration_isFiring;
  wire       [31:0]   lastStageInstruction /* verilator public */ ;
  wire       [31:0]   lastStagePc /* verilator public */ ;
  wire                lastStageIsValid /* verilator public */ ;
  wire                lastStageIsFiring /* verilator public */ ;
  reg                 AreaFetch_fetcherHalt;
  wire                AreaFetch_forceNoDecodeCond;
  reg                 AreaFetch_incomingInstruction;
  wire                AreaFetch_predictionJumpInterface_valid;
  wire       [31:0]   AreaFetch_predictionJumpInterface_payload;
  wire                AreaFetch_decodePrediction_cmd_hadBranch;
  wire                AreaFetch_decodePrediction_rsp_wasWrong;
  wire                AreaFetch_pcValids_0;
  wire                AreaFetch_pcValids_1;
  wire                AreaFetch_pcValids_2;
  wire       [31:0]   AreaCsr_csrMapping_readDataSignal;
  reg        [31:0]   AreaCsr_csrMapping_readDataInit;
  wire       [31:0]   AreaCsr_csrMapping_writeDataSignal;
  reg                 AreaCsr_csrMapping_allowCsrSignal;
  wire                AreaCsr_csrMapping_hazardFree;
  wire                AreaCsr_csrMapping_doForceFailCsr;
  wire                AreaCsr_inWfi /* verilator public */ ;
  reg                 AreaCsr_thirdPartyWake;
  reg                 AreaCsr_jumpInterface_valid;
  reg        [31:0]   AreaCsr_jumpInterface_payload;
  wire                AreaCsr_exceptionPendings_0;
  wire                AreaCsr_exceptionPendings_1;
  wire                AreaCsr_exceptionPendings_2;
  wire                contextSwitching;
  reg        [1:0]    CsrPlugin_privilege;
  reg                 AreaCsr_forceMachineWire;
  reg                 AreaCsr_allowInterrupts;
  reg                 AreaCsr_allowException;
  reg                 AreaCsr_allowEbreakException;
  wire                AreaCsr_xretAwayFromMachine;
  wire                AreaBranch_jumpInterface_valid;
  wire       [31:0]   AreaBranch_jumpInterface_payload;
  reg                 AreaBranch_inDebugNoFetchFlag;
  reg                 DebugPlugin_injectionPort_valid;
  wire                DebugPlugin_injectionPort_ready;
  wire       [31:0]   DebugPlugin_injectionPort_payload;
  wire                AreaFetch_externalFlush;
  wire                AreaFetch_jump_pcLoad_valid;
  wire       [31:0]   AreaFetch_jump_pcLoad_payload;
  wire       [2:0]    _zz_AreaFetch_jump_pcLoad_payload;
  wire       [2:0]    _zz_AreaFetch_jump_pcLoad_payload_1;
  wire                _zz_AreaFetch_jump_pcLoad_payload_2;
  wire                _zz_AreaFetch_jump_pcLoad_payload_3;
  wire                AreaFetch_fetchPc_output_valid;
  wire                AreaFetch_fetchPc_output_ready;
  wire       [31:0]   AreaFetch_fetchPc_output_payload;
  reg        [31:0]   AreaFetch_fetchPc_pcReg /* verilator public */ ;
  reg                 AreaFetch_fetchPc_correction;
  reg                 AreaFetch_fetchPc_correctionReg;
  wire                AreaFetch_fetchPc_output_fire;
  wire                AreaFetch_fetchPc_corrected;
  reg                 AreaFetch_fetchPc_pcRegPropagate;
  reg                 AreaFetch_fetchPc_booted;
  reg                 AreaFetch_fetchPc_inc;
  wire                when_Fetcher_l133;
  wire                when_Fetcher_l133_1;
  wire       [31:0]   AreaFetch_fetchPc_pc;
  reg                 AreaFetch_fetchPc_flushed;
  wire                when_Fetcher_l160;
  wire                AreaFetch_iBusRsp_redoFetch;
  wire                AreaFetch_iBusRsp_stages_0_input_valid;
  wire                AreaFetch_iBusRsp_stages_0_input_ready;
  wire       [31:0]   AreaFetch_iBusRsp_stages_0_input_payload;
  wire                AreaFetch_iBusRsp_stages_0_output_valid;
  wire                AreaFetch_iBusRsp_stages_0_output_ready;
  wire       [31:0]   AreaFetch_iBusRsp_stages_0_output_payload;
  reg                 AreaFetch_iBusRsp_stages_0_halt;
  wire                AreaFetch_iBusRsp_stages_1_input_valid;
  wire                AreaFetch_iBusRsp_stages_1_input_ready;
  wire       [31:0]   AreaFetch_iBusRsp_stages_1_input_payload;
  wire                AreaFetch_iBusRsp_stages_1_output_valid;
  wire                AreaFetch_iBusRsp_stages_1_output_ready;
  wire       [31:0]   AreaFetch_iBusRsp_stages_1_output_payload;
  wire                AreaFetch_iBusRsp_stages_1_halt;
  wire                _zz_AreaFetch_iBusRsp_stages_0_input_ready;
  wire                AreaFetch_iBusRsp_stages_0_input_haltWhen_valid;
  wire                AreaFetch_iBusRsp_stages_0_input_haltWhen_ready;
  wire       [31:0]   AreaFetch_iBusRsp_stages_0_input_haltWhen_payload;
  wire                _zz_AreaFetch_iBusRsp_stages_1_input_ready;
  wire                AreaFetch_iBusRsp_stages_1_input_haltWhen_valid;
  wire                AreaFetch_iBusRsp_stages_1_input_haltWhen_ready;
  wire       [31:0]   AreaFetch_iBusRsp_stages_1_input_haltWhen_payload;
  wire                AreaFetch_iBusRsp_flush;
  wire                AreaFetch_iBusRsp_stages_0_output_toEvent_valid;
  wire                AreaFetch_iBusRsp_stages_0_output_toEvent_ready;
  wire                AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_valid;
  wire                AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_ready;
  reg                 _zz_AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_valid;
  reg                 AreaFetch_iBusRsp_readyForError;
  wire                AreaFetch_iBusRsp_output_valid;
  wire                AreaFetch_iBusRsp_output_ready;
  wire       [31:0]   AreaFetch_iBusRsp_output_payload_pc;
  wire                AreaFetch_iBusRsp_output_payload_rsp_error;
  wire       [31:0]   AreaFetch_iBusRsp_output_payload_rsp_inst;
  wire                AreaFetch_iBusRsp_output_payload_isRvc;
  wire                when_Fetcher_l322;
  reg                 AreaFetch_injector_nextPcCalc_valids_0;
  wire                when_Fetcher_l331;
  reg                 AreaFetch_injector_nextPcCalc_valids_1;
  wire                when_Fetcher_l331_1;
  reg                 AreaFetch_injector_nextPcCalc_valids_2;
  wire                when_Fetcher_l331_2;
  wire                when_AreaFetch_l112;
  wire                _zz_AreaFetch_decodePrediction_cmd_hadBranch;
  wire                AreaFetch_firePrediction;
  wire                AreaFetch_predict;
  wire                AreaFetch_jal;
  reg        [12:0]   _zz_AreaFetch_rasOrTrap;
  wire       [12:0]   AreaFetch_rasOrTrap;
  wire                _zz_AreaFetch_delta;
  reg        [10:0]   _zz_AreaFetch_delta_1;
  wire                _zz_AreaFetch_delta_2;
  reg        [18:0]   _zz_AreaFetch_delta_3;
  wire       [31:0]   AreaFetch_delta;
  wire                AreaFetch_indirect;
  reg        [31:0]   AreaFetch_targetBase;
  wire                _zz_AreaFetch_offset;
  wire                _zz_AreaFetch_offset_1;
  wire                _zz_AreaFetch_offset_2;
  reg        [19:0]   _zz_AreaFetch_offset_3;
  wire                _zz_AreaFetch_offset_4;
  reg        [10:0]   _zz_AreaFetch_offset_5;
  wire                _zz_AreaFetch_offset_6;
  reg        [18:0]   _zz_AreaFetch_offset_7;
  wire       [31:0]   AreaFetch_offset;
  wire                AreaFetch_redirect;
  wire                AreaFetch_useSavedPc;
  reg        [12:0]   AreaFetch_predictedBase;
  wire       [3:0]    _zz_I0_2;
  reg        [3:0]    _zz_I1;
  reg        [3:0]    _zz_AreaFetch_sum;
  reg        [9:0]    _zz_AreaFetch_sum_1;
  reg        [9:0]    _zz_AreaFetch_sum_2;
  wire       [12:0]   AreaFetch_sum;
  wire                _zz_dBus_cmd_valid;
  reg                 execute_AreaDBus_skipCmd;
  wire                when_DBusSimplePlugin_l435;
  reg        [3:0]    _zz_execute_AreaDBus_formalMask;
  wire       [3:0]    execute_AreaDBus_formalMask;
  wire                when_DBusSimplePlugin_l490;
  reg        [31:0]   memory_AreaDBus_rspShifted;
  wire       [1:0]    switch_Misc_l245;
  wire                _zz_memory_AreaDBus_rspFormated;
  reg        [31:0]   _zz_memory_AreaDBus_rspFormated_1;
  wire                _zz_memory_AreaDBus_rspFormated_2;
  reg        [31:0]   _zz_memory_AreaDBus_rspFormated_3;
  reg        [31:0]   memory_AreaDBus_rspFormated;
  wire       [15:0]   _zz_dBus_cmd_payload_data;
  wire       [7:0]    memory_AreaDBus_loadLo;
  wire       [7:0]    memory_AreaDBus_loadHi;
  reg        [7:0]    memory_AreaDBus_byte;
  wire       [7:0]    memory_AreaDBus_upper;
  wire                memory_AreaDBus_lb;
  wire                memory_AreaDBus_odd;
  wire                memory_AreaDBus_sign;
  reg        [31:0]   memory_AreaDBus_writeData;
  wire                memory_AreaDBus_takeUpper;
  wire                memory_AreaDBus_takeWord;
  reg        [31:0]   _zz_switch_CsrPlugin_l1460;
  wire       [1:0]    AreaCsr_misa_base;
  wire       [25:0]   AreaCsr_misa_extensions;
  wire       [1:0]    AreaCsr_mtvec_mode;
  wire       [29:0]   AreaCsr_mtvec_base;
  reg        [31:0]   AreaCsr_mepc;
  reg                 AreaCsr_mstatus_MIE;
  reg                 AreaCsr_mstatus_MPIE;
  reg        [1:0]    AreaCsr_mstatus_MPP;
  reg                 AreaCsr_mip_MEIP;
  reg                 AreaCsr_mip_MTIP;
  reg                 AreaCsr_mip_MSIP;
  reg                 AreaCsr_mie_MEIE;
  reg                 AreaCsr_mie_MTIE;
  reg                 AreaCsr_mie_MSIE;
  reg                 AreaCsr_mcause_interrupt;
  reg        [3:0]    AreaCsr_mcause_exceptionCode;
  reg        [31:0]   AreaCsr_mtval;
  reg        [63:0]   AreaCsr_mcycle;
  reg        [63:0]   AreaCsr_minstret;
  wire                _zz_when_CsrPlugin_l1302;
  wire                _zz_when_CsrPlugin_l1302_1;
  wire                _zz_when_CsrPlugin_l1302_2;
  reg                 AreaCsr_interrupt_valid;
  reg        [3:0]    AreaCsr_interrupt_code /* verilator public */ ;
  reg        [1:0]    AreaCsr_interrupt_targetPrivilege;
  wire                when_CsrPlugin_l1296;
  wire                when_CsrPlugin_l1302;
  wire                when_CsrPlugin_l1302_1;
  wire                when_CsrPlugin_l1302_2;
  wire                AreaCsr_exception;
  wire                AreaCsr_lastStageWasWfi;
  reg                 AreaCsr_pipelineLiberator_pcValids_0;
  reg                 AreaCsr_pipelineLiberator_pcValids_1;
  wire                AreaCsr_pipelineLiberator_active;
  wire                when_CsrPlugin_l1335;
  wire                when_CsrPlugin_l1335_1;
  wire                when_CsrPlugin_l1340;
  reg                 AreaCsr_pipelineLiberator_done;
  wire                AreaCsr_interruptJump /* verilator public */ ;
  reg                 AreaCsr_hadException /* verilator public */ ;
  wire       [1:0]    AreaCsr_targetPrivilege;
  wire       [3:0]    AreaCsr_trapCause;
  wire                AreaCsr_trapCauseEbreakDebug;
  reg        [1:0]    AreaCsr_xtvec_mode;
  reg        [29:0]   AreaCsr_xtvec_base;
  wire                AreaCsr_trapEnterDebug;
  wire                when_CsrPlugin_l1390;
  wire                when_CsrPlugin_l1398;
  wire                when_CsrPlugin_l1456;
  wire       [1:0]    switch_CsrPlugin_l1460;
  reg                 execute_AreaCsr_wfiWake;
  wire                when_CsrPlugin_l1527;
  wire                execute_AreaCsr_blockedBySideEffects;
  reg                 execute_AreaCsr_illegalAccess;
  reg                 execute_AreaCsr_illegalInstruction;
  wire                when_CsrPlugin_l1547;
  wire                when_CsrPlugin_l1548;
  reg                 execute_AreaCsr_writeInstruction;
  reg                 execute_AreaCsr_readInstruction;
  wire                execute_AreaCsr_writeEnable;
  wire                execute_AreaCsr_readEnable;
  wire       [31:0]   execute_AreaCsr_readToWriteData;
  wire                switch_Misc_l245_1;
  reg        [31:0]   _zz_AreaCsr_csrMapping_writeDataSignal;
  wire                when_CsrPlugin_l1587;
  wire                when_CsrPlugin_l1591;
  wire       [11:0]   execute_AreaCsr_csrAddress;
  wire       [26:0]   _zz_decode_IS_MUL;
  wire                _zz_decode_IS_MUL_1;
  wire                _zz_decode_IS_MUL_2;
  wire                _zz_decode_IS_MUL_3;
  wire                _zz_decode_IS_MUL_4;
  wire                _zz_decode_IS_MUL_5;
  wire       [1:0]    _zz_decode_SRC1_CTRL_2;
  wire       [1:0]    _zz_decode_SRC2_CTRL_2;
  wire       [0:0]    _zz_decode_ENV_CTRL_2;
  wire       [1:0]    _zz_decode_ALU_CTRL_2;
  wire       [1:0]    _zz_decode_ALU_BITWISE_CTRL_2;
  wire       [1:0]    _zz_decode_SHIFT_CTRL_2;
  wire       [1:0]    _zz_decode_BRANCH_CTRL_2;
  wire       [31:0]   AreaRegFile_src;
  wire       [4:0]    _zz_I0_3;
  wire       [4:0]    _zz_I0_4;
  wire                lastStageRegFileWrite_valid;
  wire       [4:0]    lastStageRegFileWrite_payload_address;
  wire       [31:0]   lastStageRegFileWrite_payload_data;
  wire                execute_AreaAlu_dsp;
  wire                execute_AreaAlu_ordinary;
  wire                execute_AreaAlu_bitOp;
  wire                execute_AreaAlu_slt;
  wire                execute_AreaAlu_useAnd;
  wire                execute_AreaAlu_useOr;
  wire                execute_AreaAlu_codeLo;
  wire                execute_AreaAlu_codeHi;
  reg        [31:0]   execute_AreaAlu_logic;
  wire       [31:0]   _zz_execute_AreaSrc_a;
  wire                execute_AreaSrc_rs;
  wire                execute_AreaSrc_pc;
  wire                execute_AreaSrc_im;
  wire       [4:0]    execute_AreaSrc_lowImm;
  wire       [4:0]    execute_AreaSrc_altLow;
  wire                execute_AreaSrc_fill;
  wire                execute_AreaSrc_pick;
  wire                execute_AreaSrc_upperFill;
  reg        [31:0]   execute_AreaSrc_sum;
  wire       [4:0]    AreaHazard_rd;
  wire                AreaHazard_valid;
  wire                AreaHazard_ready;
  wire       [4:0]    _zz_I2;
  wire                _zz_memHit0;
  reg        [31:0]   _zz_execute_RS1;
  wire                memHit0;
  wire                _zz_I3;
  wire                AreaHazard_block1;
  wire       [4:0]    _zz_I2_1;
  wire                _zz_memHit1;
  reg        [31:0]   _zz_execute_RS2;
  wire                memHit1;
  wire                AreaHazard_block2;
  wire                rawStall;
  wire                execute_AreaBranch_push;
  wire                execute_AreaBranch_decRet;
  wire                when_AreaFetch_l40;
  reg                 execute_AreaBranch_exRet;
  wire                execute_AreaBranch_pop;
  reg                 _zz_AreaFetch_decodePrediction_cmd_hadBranch_1;
  wire                when_AreaFetch_l56;
  reg                 execute_AreaBranch_rasPred;
  wire       [2:0]    execute_AreaBranch_f;
  wire                execute_AreaBranch_equal;
  wire                execute_AreaBranch_compare;
  wire                execute_AreaBranch_taken;
  wire                execute_AreaBranch_misaligned;
  wire                execute_AreaBranch_rasCorrect;
  wire       [1:0]    execute_AreaMul_op;
  wire                execute_AreaMul_active;
  wire                execute_AreaMul_left;
  wire       [4:0]    execute_AreaMul_amount;
  wire       [4:0]    execute_AreaMul_index;
  wire       [7:0]    execute_AreaMul_row;
  wire       [3:0]    execute_AreaMul_col;
  reg        [31:0]   execute_AreaMul_factor;
  wire       [3:0]    execute_AreaMul_enabledCol;
  wire                execute_AreaMul_zeroShift;
  wire                when_AreaPipeline_l42;
  reg        [29:0]   AreaPipeline_saved;
  wire                AreaPipeline_zimm;
  wire       [1:0]    _zz_execute_SRC1_CTRL_1;
  wire       [1:0]    _zz_execute_SRC2_CTRL_1;
  wire                AreaPipeline_sub;
  wire       [1:0]    _zz_execute_ALU_CTRL_1;
  wire       [1:0]    _zz_execute_ALU_BITWISE_CTRL_1;
  wire       [1:0]    _zz_execute_BRANCH_CTRL_1;
  wire       [1:0]    _zz_execute_SHIFT_CTRL_1;
  wire                AreaPipeline_accept;
  reg                 _zz_execute_MEMORY_ENABLE;
  reg                 _zz_execute_ENV_CTRL_1;
  wire       [0:0]    _zz_execute_ENV_CTRL_2;
  reg                 _zz_execute_IS_CSR;
  wire       [6:0]    AreaPipeline_opcode;
  wire                AreaPipeline_integer;
  wire                AreaPipeline_advance;
  wire                AreaPipeline_ret;
  reg                 AreaPipeline_ret_regNextWhen;
  wire       [0:0]    _zz_memory_ENV_CTRL_1;
  reg                 _zz_memory_MEMORY_ENABLE;
  reg                 DebugPlugin_firstCycle;
  reg                 DebugPlugin_secondCycle;
  reg                 DebugPlugin_resetIt;
  reg                 DebugPlugin_haltIt;
  reg                 DebugPlugin_stepIt;
  reg                 DebugPlugin_isPipBusy;
  reg                 DebugPlugin_godmode;
  wire                when_DebugPlugin_l238;
  reg                 DebugPlugin_haltedByBreak;
  reg                 DebugPlugin_debugUsed /* verilator public */ ;
  reg                 DebugPlugin_disableEbreak;
  wire                DebugPlugin_allowEBreak;
  reg        [31:0]   DebugPlugin_busReadDataReg;
  reg                 _zz_when_DebugPlugin_l257;
  wire                when_DebugPlugin_l257;
  wire       [5:0]    switch_DebugPlugin_l280;
  wire                when_DebugPlugin_l284;
  wire                when_DebugPlugin_l284_1;
  wire                when_DebugPlugin_l285;
  wire                when_DebugPlugin_l285_1;
  wire                when_DebugPlugin_l286;
  wire                when_DebugPlugin_l287;
  wire                when_DebugPlugin_l288;
  wire                when_DebugPlugin_l288_1;
  wire                when_DebugPlugin_l308;
  wire                when_DebugPlugin_l311;
  wire                when_DebugPlugin_l324;
  reg                 DebugPlugin_resetIt_regNext;
  wire                when_DebugPlugin_l344;
  wire                when_Pipeline_l124;
  reg        [31:0]   decode_to_execute_PC;
  wire                when_Pipeline_l124_1;
  reg        [31:0]   execute_to_memory_PC;
  wire                when_Pipeline_l124_2;
  reg        [31:0]   execute_to_memory_INSTRUCTION;
  wire                when_Pipeline_l124_3;
  reg        [31:0]   decode_to_execute_FORMAL_PC_NEXT;
  wire                when_Pipeline_l124_4;
  reg        [31:0]   execute_to_memory_FORMAL_PC_NEXT;
  wire                when_Pipeline_l124_5;
  reg                 execute_to_memory_REGFILE_WRITE_VALID;
  wire                when_Pipeline_l124_6;
  reg                 decode_to_execute_DO_EBREAK;
  wire                when_Pipeline_l124_7;
  reg                 execute_to_memory_SUBTYPE;
  wire                when_Pipeline_l151;
  wire                when_Pipeline_l154;
  wire                when_Pipeline_l151_1;
  wire                when_Pipeline_l154_1;
  wire       [1:0]    switch_CsrPlugin_l1031;
  wire                when_CsrPlugin_l1702;
  wire       [11:0]   _zz_when_CsrPlugin_l1709;
  wire                when_CsrPlugin_l1709;
  reg                 when_CsrPlugin_l1719;
  wire                when_CsrPlugin_l1717;
  wire                when_CsrPlugin_l1725;
  `ifndef SYNTHESIS
  reg [71:0] decode_SHIFT_CTRL_string;
  reg [71:0] _zz_decode_SHIFT_CTRL_string;
  reg [39:0] decode_ALU_BITWISE_CTRL_string;
  reg [39:0] _zz_decode_ALU_BITWISE_CTRL_string;
  reg [63:0] decode_ALU_CTRL_string;
  reg [63:0] _zz_decode_ALU_CTRL_string;
  reg [31:0] decode_ENV_CTRL_string;
  reg [31:0] _zz_decode_ENV_CTRL_string;
  reg [23:0] decode_SRC2_CTRL_string;
  reg [23:0] _zz_decode_SRC2_CTRL_string;
  reg [95:0] decode_SRC1_CTRL_string;
  reg [95:0] _zz_decode_SRC1_CTRL_string;
  reg [23:0] execute_SRC2_CTRL_string;
  reg [23:0] _zz_execute_SRC2_CTRL_string;
  reg [95:0] execute_SRC1_CTRL_string;
  reg [95:0] _zz_execute_SRC1_CTRL_string;
  reg [39:0] execute_ALU_BITWISE_CTRL_string;
  reg [39:0] _zz_execute_ALU_BITWISE_CTRL_string;
  reg [63:0] execute_ALU_CTRL_string;
  reg [63:0] _zz_execute_ALU_CTRL_string;
  reg [71:0] execute_SHIFT_CTRL_string;
  reg [71:0] _zz_execute_SHIFT_CTRL_string;
  reg [31:0] _zz_decode_BRANCH_CTRL_string;
  reg [71:0] _zz_decode_SHIFT_CTRL_1_string;
  reg [39:0] _zz_decode_ALU_BITWISE_CTRL_1_string;
  reg [63:0] _zz_decode_ALU_CTRL_1_string;
  reg [31:0] _zz_decode_ENV_CTRL_1_string;
  reg [23:0] _zz_decode_SRC2_CTRL_1_string;
  reg [95:0] _zz_decode_SRC1_CTRL_1_string;
  reg [31:0] execute_ENV_CTRL_string;
  reg [31:0] _zz_execute_ENV_CTRL_string;
  reg [31:0] memory_ENV_CTRL_string;
  reg [31:0] _zz_memory_ENV_CTRL_string;
  reg [31:0] execute_BRANCH_CTRL_string;
  reg [31:0] _zz_execute_BRANCH_CTRL_string;
  reg [31:0] decode_BRANCH_CTRL_string;
  reg [31:0] _zz_decode_BRANCH_CTRL_1_string;
  reg [95:0] _zz_decode_SRC1_CTRL_2_string;
  reg [23:0] _zz_decode_SRC2_CTRL_2_string;
  reg [31:0] _zz_decode_ENV_CTRL_2_string;
  reg [63:0] _zz_decode_ALU_CTRL_2_string;
  reg [39:0] _zz_decode_ALU_BITWISE_CTRL_2_string;
  reg [71:0] _zz_decode_SHIFT_CTRL_2_string;
  reg [31:0] _zz_decode_BRANCH_CTRL_2_string;
  reg [95:0] _zz_execute_SRC1_CTRL_1_string;
  reg [23:0] _zz_execute_SRC2_CTRL_1_string;
  reg [63:0] _zz_execute_ALU_CTRL_1_string;
  reg [39:0] _zz_execute_ALU_BITWISE_CTRL_1_string;
  reg [31:0] _zz_execute_BRANCH_CTRL_1_string;
  reg [71:0] _zz_execute_SHIFT_CTRL_1_string;
  reg [31:0] _zz_execute_ENV_CTRL_2_string;
  reg [31:0] _zz_memory_ENV_CTRL_1_string;
  `endif

  reg [31:0] RegFilePlugin_regFile [0:31] /* verilator public */ ;

  assign _zz_execute_REGFILE_WRITE_VALID = ((|execute_INSTRUCTION[11 : 7]) && ((((((_zz_execute_REGFILE_WRITE_VALID_1 && _zz_execute_REGFILE_WRITE_VALID_2) || (_zz_execute_REGFILE_WRITE_VALID_3 && _zz_execute_REGFILE_WRITE_VALID_4)) || (execute_INSTRUCTION[13] && execute_INSTRUCTION[4])) || ((execute_INSTRUCTION & 32'h00000050) == 32'h00000010)) || (execute_INSTRUCTION[3 : 2] == 2'b01)) || ((execute_INSTRUCTION & 32'h00000028) == 32'h0)));
  assign _zz_execute_BYPASSABLE_MEMORY_STAGE = (AreaPipeline_integer || (AreaPipeline_opcode == 7'h03));
  assign _zz_execute_RS2_USE = (((execute_INSTRUCTION & 32'h00000034) == 32'h00000020) || ((execute_INSTRUCTION & 32'h00000064) == 32'h00000020));
  assign _zz_execute_RS1_USE = (((((execute_INSTRUCTION & 32'h00000044) == 32'h0) || ((execute_INSTRUCTION & 32'h00000018) == 32'h0)) || ((execute_INSTRUCTION & 32'h00006004) == 32'h00002000)) || ((execute_INSTRUCTION & 32'h00005004) == 32'h00001000));
  assign _zz_memory_BYPASSABLE_MEMORY_STAGE = 1'b1;
  assign _zz_execute_SRC_LESS_UNSIGNED = (((execute_INSTRUCTION & 32'h00002010) == 32'h00002000) || ((execute_INSTRUCTION & 32'h00005000) == 32'h00001000));
  assign _zz_execute_SRC_USE_SUB_LESS = AreaPipeline_sub;
  assign _zz_execute_SRC2_FORCE_ZERO = (((execute_INSTRUCTION[2] && execute_INSTRUCTION[5]) && (! execute_INSTRUCTION[6])) || (execute_INSTRUCTION[6] && execute_INSTRUCTION[4]));
  assign _zz_execute_IS_MUL = ((execute_INSTRUCTION & 32'h02000074) == 32'h02000030);
  assign _zz_execute_CSR_READ_OPCODE = (execute_INSTRUCTION[13 : 7] != 7'h20);
  assign _zz_execute_CSR_WRITE_OPCODE = (! (execute_INSTRUCTION[13] && (! (|execute_INSTRUCTION[19 : 15]))));
  assign _zz_execute_IS_CSR_1 = _zz_execute_IS_CSR;
  assign _zz_memory_MEMORY_STORE = 1'b0;
  assign _zz_memory_MEMORY_ENABLE_1 = _zz_memory_MEMORY_ENABLE;
  assign _zz_execute_MEMORY_STORE = execute_INSTRUCTION[5];
  assign _zz_execute_MEMORY_ENABLE_1 = _zz_execute_MEMORY_ENABLE;
  assign _zz__zz_AreaFetch_jump_pcLoad_payload_1 = (_zz_AreaFetch_jump_pcLoad_payload - 3'b001);
  assign _zz__zz_AreaFetch_delta = {{{decode_INSTRUCTION[31],decode_INSTRUCTION[19 : 12]},decode_INSTRUCTION[20]},decode_INSTRUCTION[30 : 21]};
  assign _zz__zz_AreaFetch_delta_2 = {{{decode_INSTRUCTION[31],decode_INSTRUCTION[7]},decode_INSTRUCTION[30 : 25]},decode_INSTRUCTION[11 : 8]};
  assign _zz_AreaFetch_delta_9 = {(((! AreaFetch_predict) && AreaFetch_fetchPc_inc) && (! AreaCsr_jumpInterface_valid)),2'b00};
  assign _zz_AreaFetch_delta_8 = {29'd0, _zz_AreaFetch_delta_9};
  assign _zz__zz_AreaFetch_offset_4 = {{{execute_INSTRUCTION[31],execute_INSTRUCTION[19 : 12]},execute_INSTRUCTION[20]},execute_INSTRUCTION[30 : 21]};
  assign _zz__zz_AreaFetch_offset_6 = {{{execute_INSTRUCTION[31],execute_INSTRUCTION[7]},execute_INSTRUCTION[30 : 25]},execute_INSTRUCTION[11 : 8]};
  assign _zz_AreaFetch_offset_8 = (AreaFetch_indirect ? {_zz_AreaFetch_offset_3,execute_INSTRUCTION[31 : 20]} : (_zz_AreaFetch_offset_1 ? {{_zz_AreaFetch_offset_5,{{{_zz_AreaFetch_offset_9,execute_INSTRUCTION[19 : 12]},execute_INSTRUCTION[20]},execute_INSTRUCTION[30 : 21]}},1'b0} : {{_zz_AreaFetch_offset_7,{{{_zz_AreaFetch_offset_10,_zz_AreaFetch_offset_11},execute_INSTRUCTION[30 : 25]},execute_INSTRUCTION[11 : 8]}},1'b0}));
  assign _zz_AreaFetch_sum_3 = ({_zz_AreaFetch_sum_1,_zz_AreaFetch_sum[3]} + {_zz_AreaFetch_sum_2,1'b1});
  assign _zz__zz_execute_AreaSrc_a_1 = execute_INSTRUCTION[19 : 15];
  assign _zz__zz_execute_AreaSrc_a = {27'd0, _zz__zz_execute_AreaSrc_a_1};
  assign _zz_execute_AreaMul_index = (5'h0 - execute_AreaMul_amount);
  assign _zz__zz_io_debugPc = lastStagePc;
  assign _zz__zz_I0_1 = 1'b1;
  assign _zz__zz_I0 = 1'b1;
  assign _zz_AreaFetch_jump_pcLoad_payload_5 = {_zz_AreaFetch_jump_pcLoad_payload_3,_zz_AreaFetch_jump_pcLoad_payload_2};
  assign _zz_execute_REGFILE_WRITE_VALID_1 = execute_INSTRUCTION[6];
  assign _zz_execute_REGFILE_WRITE_VALID_2 = execute_INSTRUCTION[3];
  assign _zz_execute_REGFILE_WRITE_VALID_3 = execute_INSTRUCTION[12];
  assign _zz_execute_REGFILE_WRITE_VALID_4 = execute_INSTRUCTION[4];
  assign _zz_AreaFetch_delta_4 = {decode_INSTRUCTION[31],decode_INSTRUCTION[19 : 12]};
  assign _zz_AreaFetch_delta_5 = decode_INSTRUCTION[20];
  assign _zz_AreaFetch_delta_6 = {decode_INSTRUCTION[31],decode_INSTRUCTION[7]};
  assign _zz_AreaFetch_delta_7 = decode_INSTRUCTION[30 : 25];
  assign _zz_AreaFetch_offset_9 = execute_INSTRUCTION[31];
  assign _zz_AreaFetch_offset_10 = execute_INSTRUCTION[31];
  assign _zz_AreaFetch_offset_11 = execute_INSTRUCTION[7];
  assign _zz__zz_decode_IS_MUL = 32'h02000074;
  assign _zz__zz_decode_IS_MUL_1 = ((decode_INSTRUCTION & 32'h0000001c) == 32'h00000004);
  assign _zz__zz_decode_IS_MUL_2 = ((decode_INSTRUCTION & 32'h00000058) == 32'h00000040);
  assign _zz__zz_decode_IS_MUL_3 = ((decode_INSTRUCTION & 32'h00007054) == 32'h00005010);
  assign _zz__zz_decode_IS_MUL_4 = (|{(_zz__zz_decode_IS_MUL_5 == _zz__zz_decode_IS_MUL_6),(_zz__zz_decode_IS_MUL_7 == _zz__zz_decode_IS_MUL_8)});
  assign _zz__zz_decode_IS_MUL_9 = (|{_zz__zz_decode_IS_MUL_10,_zz__zz_decode_IS_MUL_11});
  assign _zz__zz_decode_IS_MUL_12 = {(|_zz__zz_decode_IS_MUL_13),{(|_zz__zz_decode_IS_MUL_14),{_zz__zz_decode_IS_MUL_16,{_zz__zz_decode_IS_MUL_19,_zz__zz_decode_IS_MUL_24}}}};
  assign _zz__zz_decode_IS_MUL_5 = (decode_INSTRUCTION & 32'h40003054);
  assign _zz__zz_decode_IS_MUL_6 = 32'h40001010;
  assign _zz__zz_decode_IS_MUL_7 = (decode_INSTRUCTION & 32'h02007054);
  assign _zz__zz_decode_IS_MUL_8 = 32'h00001010;
  assign _zz__zz_decode_IS_MUL_10 = ((decode_INSTRUCTION & 32'h00000064) == 32'h00000024);
  assign _zz__zz_decode_IS_MUL_11 = ((decode_INSTRUCTION & 32'h02003054) == 32'h00001010);
  assign _zz__zz_decode_IS_MUL_13 = ((decode_INSTRUCTION & 32'h00001000) == 32'h00001000);
  assign _zz__zz_decode_IS_MUL_14 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_15) == 32'h00002000);
  assign _zz__zz_decode_IS_MUL_16 = (|{_zz__zz_decode_IS_MUL_17,_zz__zz_decode_IS_MUL_18});
  assign _zz__zz_decode_IS_MUL_19 = (|{_zz__zz_decode_IS_MUL_20,_zz__zz_decode_IS_MUL_22});
  assign _zz__zz_decode_IS_MUL_24 = {(|_zz__zz_decode_IS_MUL_25),{_zz__zz_decode_IS_MUL_26,{_zz__zz_decode_IS_MUL_29,_zz__zz_decode_IS_MUL_34}}};
  assign _zz__zz_decode_IS_MUL_15 = 32'h00003000;
  assign _zz__zz_decode_IS_MUL_17 = ((decode_INSTRUCTION & 32'h00002010) == 32'h00002000);
  assign _zz__zz_decode_IS_MUL_18 = ((decode_INSTRUCTION & 32'h00005000) == 32'h00001000);
  assign _zz__zz_decode_IS_MUL_20 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_21) == 32'h00006000);
  assign _zz__zz_decode_IS_MUL_22 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_23) == 32'h00004000);
  assign _zz__zz_decode_IS_MUL_25 = _zz_decode_IS_MUL_2;
  assign _zz__zz_decode_IS_MUL_26 = (|(_zz__zz_decode_IS_MUL_27 == _zz__zz_decode_IS_MUL_28));
  assign _zz__zz_decode_IS_MUL_29 = (|{_zz__zz_decode_IS_MUL_30,_zz__zz_decode_IS_MUL_32});
  assign _zz__zz_decode_IS_MUL_34 = {(|_zz__zz_decode_IS_MUL_35),{_zz__zz_decode_IS_MUL_40,{_zz__zz_decode_IS_MUL_45,_zz__zz_decode_IS_MUL_47}}};
  assign _zz__zz_decode_IS_MUL_21 = 32'h00006004;
  assign _zz__zz_decode_IS_MUL_23 = 32'h00005004;
  assign _zz__zz_decode_IS_MUL_27 = (decode_INSTRUCTION & 32'h00103050);
  assign _zz__zz_decode_IS_MUL_28 = 32'h00000050;
  assign _zz__zz_decode_IS_MUL_30 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_31) == 32'h00001050);
  assign _zz__zz_decode_IS_MUL_32 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_33) == 32'h00002050);
  assign _zz__zz_decode_IS_MUL_35 = {(_zz__zz_decode_IS_MUL_36 == _zz__zz_decode_IS_MUL_37),(_zz__zz_decode_IS_MUL_38 == _zz__zz_decode_IS_MUL_39)};
  assign _zz__zz_decode_IS_MUL_40 = (|{_zz__zz_decode_IS_MUL_41,{_zz__zz_decode_IS_MUL_42,_zz__zz_decode_IS_MUL_43}});
  assign _zz__zz_decode_IS_MUL_45 = (|_zz__zz_decode_IS_MUL_46);
  assign _zz__zz_decode_IS_MUL_47 = {(|_zz__zz_decode_IS_MUL_48),{_zz__zz_decode_IS_MUL_50,{_zz__zz_decode_IS_MUL_55,_zz__zz_decode_IS_MUL_68}}};
  assign _zz__zz_decode_IS_MUL_31 = 32'h00001050;
  assign _zz__zz_decode_IS_MUL_33 = 32'h00002050;
  assign _zz__zz_decode_IS_MUL_36 = (decode_INSTRUCTION & 32'h00000034);
  assign _zz__zz_decode_IS_MUL_37 = 32'h00000020;
  assign _zz__zz_decode_IS_MUL_38 = (decode_INSTRUCTION & 32'h00000064);
  assign _zz__zz_decode_IS_MUL_39 = 32'h00000020;
  assign _zz__zz_decode_IS_MUL_41 = ((decode_INSTRUCTION & 32'h00000050) == 32'h00000040);
  assign _zz__zz_decode_IS_MUL_42 = _zz_decode_IS_MUL_3;
  assign _zz__zz_decode_IS_MUL_43 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_44) == 32'h00000040);
  assign _zz__zz_decode_IS_MUL_46 = ((decode_INSTRUCTION & 32'h00000020) == 32'h00000020);
  assign _zz__zz_decode_IS_MUL_48 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_49) == 32'h00000010);
  assign _zz__zz_decode_IS_MUL_50 = (|{_zz_decode_IS_MUL_4,{_zz__zz_decode_IS_MUL_51,_zz__zz_decode_IS_MUL_53}});
  assign _zz__zz_decode_IS_MUL_55 = (|{_zz__zz_decode_IS_MUL_56,_zz__zz_decode_IS_MUL_57});
  assign _zz__zz_decode_IS_MUL_68 = {(|_zz__zz_decode_IS_MUL_69),{_zz__zz_decode_IS_MUL_72,{_zz__zz_decode_IS_MUL_75,_zz__zz_decode_IS_MUL_83}}};
  assign _zz__zz_decode_IS_MUL_44 = 32'h00103040;
  assign _zz__zz_decode_IS_MUL_49 = 32'h00000010;
  assign _zz__zz_decode_IS_MUL_51 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_52) == 32'h00000010);
  assign _zz__zz_decode_IS_MUL_53 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_54) == 32'h00000020);
  assign _zz__zz_decode_IS_MUL_56 = _zz_decode_IS_MUL_5;
  assign _zz__zz_decode_IS_MUL_57 = {(_zz__zz_decode_IS_MUL_58 == _zz__zz_decode_IS_MUL_59),{_zz__zz_decode_IS_MUL_60,{_zz__zz_decode_IS_MUL_62,_zz__zz_decode_IS_MUL_65}}};
  assign _zz__zz_decode_IS_MUL_69 = {_zz_decode_IS_MUL_4,(_zz__zz_decode_IS_MUL_70 == _zz__zz_decode_IS_MUL_71)};
  assign _zz__zz_decode_IS_MUL_72 = (|{_zz_decode_IS_MUL_4,_zz__zz_decode_IS_MUL_73});
  assign _zz__zz_decode_IS_MUL_75 = (|{_zz__zz_decode_IS_MUL_76,_zz__zz_decode_IS_MUL_79});
  assign _zz__zz_decode_IS_MUL_83 = {(|_zz__zz_decode_IS_MUL_84),{_zz__zz_decode_IS_MUL_87,{_zz__zz_decode_IS_MUL_95,_zz__zz_decode_IS_MUL_99}}};
  assign _zz__zz_decode_IS_MUL_52 = 32'h00000030;
  assign _zz__zz_decode_IS_MUL_54 = 32'h02000060;
  assign _zz__zz_decode_IS_MUL_58 = (decode_INSTRUCTION & 32'h00001010);
  assign _zz__zz_decode_IS_MUL_59 = 32'h00001010;
  assign _zz__zz_decode_IS_MUL_60 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_61) == 32'h00002010);
  assign _zz__zz_decode_IS_MUL_62 = (_zz__zz_decode_IS_MUL_63 == _zz__zz_decode_IS_MUL_64);
  assign _zz__zz_decode_IS_MUL_65 = {_zz__zz_decode_IS_MUL_66,_zz__zz_decode_IS_MUL_67};
  assign _zz__zz_decode_IS_MUL_70 = (decode_INSTRUCTION & 32'h00000070);
  assign _zz__zz_decode_IS_MUL_71 = 32'h00000020;
  assign _zz__zz_decode_IS_MUL_73 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_74) == 32'h0);
  assign _zz__zz_decode_IS_MUL_76 = (_zz__zz_decode_IS_MUL_77 == _zz__zz_decode_IS_MUL_78);
  assign _zz__zz_decode_IS_MUL_79 = {_zz_decode_IS_MUL_3,{_zz__zz_decode_IS_MUL_80,_zz__zz_decode_IS_MUL_81}};
  assign _zz__zz_decode_IS_MUL_84 = (_zz__zz_decode_IS_MUL_85 == _zz__zz_decode_IS_MUL_86);
  assign _zz__zz_decode_IS_MUL_87 = (|{_zz__zz_decode_IS_MUL_88,_zz__zz_decode_IS_MUL_90});
  assign _zz__zz_decode_IS_MUL_95 = (|_zz__zz_decode_IS_MUL_96);
  assign _zz__zz_decode_IS_MUL_99 = (|_zz__zz_decode_IS_MUL_100);
  assign _zz__zz_decode_IS_MUL_61 = 32'h00002010;
  assign _zz__zz_decode_IS_MUL_63 = (decode_INSTRUCTION & 32'h00000050);
  assign _zz__zz_decode_IS_MUL_64 = 32'h00000010;
  assign _zz__zz_decode_IS_MUL_66 = ((decode_INSTRUCTION & 32'h0000000c) == 32'h00000004);
  assign _zz__zz_decode_IS_MUL_67 = ((decode_INSTRUCTION & 32'h00000028) == 32'h0);
  assign _zz__zz_decode_IS_MUL_74 = 32'h00000020;
  assign _zz__zz_decode_IS_MUL_77 = (decode_INSTRUCTION & 32'h00000044);
  assign _zz__zz_decode_IS_MUL_78 = 32'h0;
  assign _zz__zz_decode_IS_MUL_80 = _zz_decode_IS_MUL_2;
  assign _zz__zz_decode_IS_MUL_81 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_82) == 32'h00001000);
  assign _zz__zz_decode_IS_MUL_85 = (decode_INSTRUCTION & 32'h00000058);
  assign _zz__zz_decode_IS_MUL_86 = 32'h0;
  assign _zz__zz_decode_IS_MUL_88 = ((decode_INSTRUCTION & _zz__zz_decode_IS_MUL_89) == 32'h00000040);
  assign _zz__zz_decode_IS_MUL_90 = {(_zz__zz_decode_IS_MUL_91 == _zz__zz_decode_IS_MUL_92),(_zz__zz_decode_IS_MUL_93 == _zz__zz_decode_IS_MUL_94)};
  assign _zz__zz_decode_IS_MUL_96 = {(_zz__zz_decode_IS_MUL_97 == _zz__zz_decode_IS_MUL_98),_zz_decode_IS_MUL_1};
  assign _zz__zz_decode_IS_MUL_100 = {(_zz__zz_decode_IS_MUL_101 == _zz__zz_decode_IS_MUL_102),_zz_decode_IS_MUL_1};
  assign _zz__zz_decode_IS_MUL_82 = 32'h00005004;
  assign _zz__zz_decode_IS_MUL_89 = 32'h00000044;
  assign _zz__zz_decode_IS_MUL_91 = (decode_INSTRUCTION & 32'h00002014);
  assign _zz__zz_decode_IS_MUL_92 = 32'h00002010;
  assign _zz__zz_decode_IS_MUL_93 = (decode_INSTRUCTION & 32'h40004034);
  assign _zz__zz_decode_IS_MUL_94 = 32'h40000030;
  assign _zz__zz_decode_IS_MUL_97 = (decode_INSTRUCTION & 32'h00000014);
  assign _zz__zz_decode_IS_MUL_98 = 32'h00000004;
  assign _zz__zz_decode_IS_MUL_101 = (decode_INSTRUCTION & 32'h00000044);
  assign _zz__zz_decode_IS_MUL_102 = 32'h00000004;
  initial begin
    $readmemb("MuraxJtag.v_toplevel_system_cpu_RegFilePlugin_regFile.bin",RegFilePlugin_regFile);
  end
  always @(posedge io_mainClk) begin
    if(_zz__zz_I0_1) begin
      RegFilePlugin_regFile_spinal_port0 <= RegFilePlugin_regFile[_zz_I0_3];
    end
  end

  always @(posedge io_mainClk) begin
    if(_zz__zz_I0) begin
      RegFilePlugin_regFile_spinal_port1 <= RegFilePlugin_regFile[_zz_I0_4];
    end
  end

  always @(negedge io_mainClk) begin
    if(_zz_1) begin
      RegFilePlugin_regFile[lastStageRegFileWrite_payload_address] <= lastStageRegFileWrite_payload_data;
    end
  end

  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut (
    .I0 (gowinLut_I0       ), //i
    .I1 (gowinLut_I1       ), //i
    .I2 (AreaFetch_indirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_F        )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_1 (
    .I0 (gowinLut_1_I0     ), //i
    .I1 (gowinLut_1_I1     ), //i
    .I2 (AreaFetch_indirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_1_F      )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_2 (
    .I0 (gowinLut_2_I0     ), //i
    .I1 (gowinLut_2_I1     ), //i
    .I2 (AreaFetch_indirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_2_F      )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_3 (
    .I0 (gowinLut_3_I0     ), //i
    .I1 (gowinLut_3_I1     ), //i
    .I2 (AreaFetch_indirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_3_F      )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_4 (
    .I0 (gowinLut_4_I0     ), //i
    .I1 (gowinLut_4_I1     ), //i
    .I2 (AreaFetch_indirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_4_F      )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_5 (
    .I0 (gowinLut_5_I0     ), //i
    .I1 (gowinLut_5_I1     ), //i
    .I2 (AreaFetch_indirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_5_F      )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_6 (
    .I0 (gowinLut_6_I0     ), //i
    .I1 (gowinLut_6_I1     ), //i
    .I2 (AreaFetch_indirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_6_F      )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_7 (
    .I0 (gowinLut_7_I0     ), //i
    .I1 (gowinLut_7_I1     ), //i
    .I2 (AreaFetch_indirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_7_F      )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_8 (
    .I0 (gowinLut_8_I0     ), //i
    .I1 (gowinLut_8_I1     ), //i
    .I2 (AreaFetch_indirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_8_F      )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_9 (
    .I0 (gowinLut_9_I0     ), //i
    .I1 (gowinLut_9_I1     ), //i
    .I2 (AreaFetch_indirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_9_F      )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_10 (
    .I0 (gowinLut_10_I0      ), //i
    .I1 (gowinLut_10_I1      ), //i
    .I2 (AreaFetch_useSavedPc), //i
    .I3 (1'b0                ), //i
    .F  (gowinLut_10_F       )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_11 (
    .I0 (gowinLut_11_I0      ), //i
    .I1 (gowinLut_11_I1      ), //i
    .I2 (AreaFetch_useSavedPc), //i
    .I3 (1'b0                ), //i
    .F  (gowinLut_11_F       )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_12 (
    .I0 (gowinLut_12_I0      ), //i
    .I1 (gowinLut_12_I1      ), //i
    .I2 (AreaFetch_useSavedPc), //i
    .I3 (1'b0                ), //i
    .F  (gowinLut_12_F       )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_13 (
    .I0 (gowinLut_13_I0      ), //i
    .I1 (gowinLut_13_I1      ), //i
    .I2 (AreaFetch_useSavedPc), //i
    .I3 (1'b0                ), //i
    .F  (gowinLut_13_F       )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_14 (
    .I0 (gowinLut_14_I0      ), //i
    .I1 (gowinLut_14_I1      ), //i
    .I2 (AreaFetch_useSavedPc), //i
    .I3 (1'b0                ), //i
    .F  (gowinLut_14_F       )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_15 (
    .I0 (gowinLut_15_I0      ), //i
    .I1 (gowinLut_15_I1      ), //i
    .I2 (AreaFetch_useSavedPc), //i
    .I3 (1'b0                ), //i
    .F  (gowinLut_15_F       )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_16 (
    .I0 (gowinLut_16_I0      ), //i
    .I1 (gowinLut_16_I1      ), //i
    .I2 (AreaFetch_useSavedPc), //i
    .I3 (1'b0                ), //i
    .F  (gowinLut_16_F       )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_17 (
    .I0 (gowinLut_17_I0      ), //i
    .I1 (gowinLut_17_I1      ), //i
    .I2 (AreaFetch_useSavedPc), //i
    .I3 (1'b0                ), //i
    .F  (gowinLut_17_F       )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_18 (
    .I0 (gowinLut_18_I0      ), //i
    .I1 (gowinLut_18_I1      ), //i
    .I2 (AreaFetch_useSavedPc), //i
    .I3 (1'b0                ), //i
    .F  (gowinLut_18_F       )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_19 (
    .I0 (gowinLut_19_I0      ), //i
    .I1 (gowinLut_19_I1      ), //i
    .I2 (AreaFetch_useSavedPc), //i
    .I3 (1'b0                ), //i
    .F  (gowinLut_19_F       )  //o
  );
  LUT4 #(
    .INIT (16'hec80)
  ) gowinLut_20 (
    .I0 (gowinLut_20_I0), //i
    .I1 (gowinLut_20_I1), //i
    .I2 (gowinLut_20_I2), //i
    .I3 (gowinLut_20_I3), //i
    .F  (gowinLut_20_F )  //o
  );
  LUT4 #(
    .INIT (16'h9696)
  ) gowinLut_21 (
    .I0 (gowinLut_21_I0), //i
    .I1 (gowinLut_21_I1), //i
    .I2 (gowinLut_20_F ), //i
    .I3 (1'b0          ), //i
    .F  (gowinLut_21_F )  //o
  );
  LUT4 #(
    .INIT (16'he8e8)
  ) gowinLut_22 (
    .I0 (gowinLut_22_I0), //i
    .I1 (gowinLut_22_I1), //i
    .I2 (gowinLut_20_F ), //i
    .I3 (1'b0          ), //i
    .F  (gowinLut_22_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_23 (
    .I0 (gowinLut_23_I0    ), //i
    .I1 (gowinLut_23_I1    ), //i
    .I2 (AreaFetch_redirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_23_F     )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_24 (
    .I0 (gowinLut_24_I0    ), //i
    .I1 (gowinLut_24_I1    ), //i
    .I2 (AreaFetch_redirect), //i
    .I3 (1'b0              ), //i
    .F  (gowinLut_24_F     )  //o
  );
  MUX2_LUT5 wideMux (
    .I0 (wideMux_I0        ), //i
    .I1 (wideMux_I1        ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_O         )  //o
  );
  MUX2_LUT5 wideMux_1 (
    .I0 (wideMux_1_I0      ), //i
    .I1 (wideMux_1_I1      ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_1_O       )  //o
  );
  MUX2_LUT5 wideMux_2 (
    .I0 (wideMux_2_I0      ), //i
    .I1 (wideMux_2_I1      ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_2_O       )  //o
  );
  MUX2_LUT5 wideMux_3 (
    .I0 (wideMux_3_I0      ), //i
    .I1 (wideMux_3_I1      ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_3_O       )  //o
  );
  MUX2_LUT5 wideMux_4 (
    .I0 (wideMux_4_I0      ), //i
    .I1 (wideMux_4_I1      ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_4_O       )  //o
  );
  MUX2_LUT5 wideMux_5 (
    .I0 (wideMux_5_I0      ), //i
    .I1 (wideMux_5_I1      ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_5_O       )  //o
  );
  MUX2_LUT5 wideMux_6 (
    .I0 (wideMux_6_I0      ), //i
    .I1 (wideMux_6_I1      ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_6_O       )  //o
  );
  MUX2_LUT5 wideMux_7 (
    .I0 (wideMux_7_I0      ), //i
    .I1 (wideMux_7_I1      ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_7_O       )  //o
  );
  MUX2_LUT5 wideMux_8 (
    .I0 (wideMux_8_I0      ), //i
    .I1 (wideMux_8_I1      ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_8_O       )  //o
  );
  MUX2_LUT5 wideMux_9 (
    .I0 (wideMux_9_I0      ), //i
    .I1 (wideMux_9_I1      ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_9_O       )  //o
  );
  MUX2_LUT5 wideMux_10 (
    .I0 (wideMux_10_I0     ), //i
    .I1 (wideMux_10_I1     ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_10_O      )  //o
  );
  MUX2_LUT5 wideMux_11 (
    .I0 (wideMux_11_I0     ), //i
    .I1 (wideMux_11_I1     ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_11_O      )  //o
  );
  MUX2_LUT5 wideMux_12 (
    .I0 (wideMux_12_I0     ), //i
    .I1 (wideMux_12_I1     ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_12_O      )  //o
  );
  MUX2_LUT5 wideMux_13 (
    .I0 (wideMux_13_I0     ), //i
    .I1 (wideMux_13_I1     ), //i
    .S0 (AreaFetch_redirect), //i
    .O  (wideMux_13_O      )  //o
  );
  MUX2_LUT5 wideMux_14 (
    .I0 (wideMux_14_I0), //i
    .I1 (wideMux_14_I1), //i
    .S0 (wideMux_14_S0), //i
    .O  (wideMux_14_O )  //o
  );
  MUX2_LUT5 wideMux_15 (
    .I0 (wideMux_15_I0), //i
    .I1 (wideMux_15_I1), //i
    .S0 (wideMux_15_S0), //i
    .O  (wideMux_15_O )  //o
  );
  MUX2_LUT5 wideMux_16 (
    .I0 (wideMux_16_I0), //i
    .I1 (wideMux_16_I1), //i
    .S0 (wideMux_16_S0), //i
    .O  (wideMux_16_O )  //o
  );
  MUX2_LUT5 wideMux_17 (
    .I0 (wideMux_17_I0), //i
    .I1 (wideMux_17_I1), //i
    .S0 (wideMux_17_S0), //i
    .O  (wideMux_17_O )  //o
  );
  MUX2_LUT5 wideMux_18 (
    .I0 (wideMux_18_I0), //i
    .I1 (wideMux_18_I1), //i
    .S0 (wideMux_18_S0), //i
    .O  (wideMux_18_O )  //o
  );
  MUX2_LUT5 wideMux_19 (
    .I0 (wideMux_19_I0), //i
    .I1 (wideMux_19_I1), //i
    .S0 (wideMux_19_S0), //i
    .O  (wideMux_19_O )  //o
  );
  MUX2_LUT5 wideMux_20 (
    .I0 (wideMux_20_I0), //i
    .I1 (wideMux_20_I1), //i
    .S0 (wideMux_20_S0), //i
    .O  (wideMux_20_O )  //o
  );
  MUX2_LUT5 wideMux_21 (
    .I0 (wideMux_21_I0), //i
    .I1 (wideMux_21_I1), //i
    .S0 (wideMux_21_S0), //i
    .O  (wideMux_21_O )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_25 (
    .I0 (gowinLut_25_I0     ), //i
    .I1 (gowinLut_25_I1     ), //i
    .I2 (memory_AreaDBus_odd), //i
    .I3 (gowinLut_25_I3     ), //i
    .F  (gowinLut_25_F      )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_26 (
    .I0 (gowinLut_26_I0     ), //i
    .I1 (gowinLut_26_I1     ), //i
    .I2 (memory_AreaDBus_odd), //i
    .I3 (gowinLut_26_I3     ), //i
    .F  (gowinLut_26_F      )  //o
  );
  MUX2_LUT5 wideMux_22 (
    .I0 (wideMux_22_I0       ), //i
    .I1 (wideMux_22_I1       ), //i
    .S0 (memory_MEMORY_ENABLE), //i
    .O  (wideMux_22_O        )  //o
  );
  MUX2_LUT5 wideMux_23 (
    .I0 (wideMux_23_I0       ), //i
    .I1 (wideMux_23_I1       ), //i
    .S0 (memory_MEMORY_ENABLE), //i
    .O  (wideMux_23_O        )  //o
  );
  MUX2_LUT5 wideMux_24 (
    .I0 (wideMux_24_I0       ), //i
    .I1 (wideMux_24_I1       ), //i
    .S0 (memory_MEMORY_ENABLE), //i
    .O  (wideMux_24_O        )  //o
  );
  MUX2_LUT5 wideMux_25 (
    .I0 (wideMux_25_I0       ), //i
    .I1 (wideMux_25_I1       ), //i
    .S0 (memory_MEMORY_ENABLE), //i
    .O  (wideMux_25_O        )  //o
  );
  MUX2_LUT5 wideMux_26 (
    .I0 (wideMux_26_I0       ), //i
    .I1 (wideMux_26_I1       ), //i
    .S0 (memory_MEMORY_ENABLE), //i
    .O  (wideMux_26_O        )  //o
  );
  MUX2_LUT5 wideMux_27 (
    .I0 (wideMux_27_I0       ), //i
    .I1 (wideMux_27_I1       ), //i
    .S0 (memory_MEMORY_ENABLE), //i
    .O  (wideMux_27_O        )  //o
  );
  MUX2_LUT5 wideMux_28 (
    .I0 (wideMux_28_I0       ), //i
    .I1 (wideMux_28_I1       ), //i
    .S0 (memory_MEMORY_ENABLE), //i
    .O  (wideMux_28_O        )  //o
  );
  MUX2_LUT5 wideMux_29 (
    .I0 (wideMux_29_I0       ), //i
    .I1 (wideMux_29_I1       ), //i
    .S0 (memory_MEMORY_ENABLE), //i
    .O  (wideMux_29_O        )  //o
  );
  MUX2_LUT5 wideMux_30 (
    .I0 (wideMux_30_I0            ), //i
    .I1 (wideMux_30_I1            ), //i
    .S0 (memory_AreaDBus_takeUpper), //i
    .O  (wideMux_30_O             )  //o
  );
  MUX2_LUT5 wideMux_31 (
    .I0 (wideMux_31_I0            ), //i
    .I1 (wideMux_31_I1            ), //i
    .S0 (memory_AreaDBus_takeUpper), //i
    .O  (wideMux_31_O             )  //o
  );
  MUX2_LUT5 wideMux_32 (
    .I0 (wideMux_32_I0            ), //i
    .I1 (wideMux_32_I1            ), //i
    .S0 (memory_AreaDBus_takeUpper), //i
    .O  (wideMux_32_O             )  //o
  );
  MUX2_LUT5 wideMux_33 (
    .I0 (wideMux_33_I0            ), //i
    .I1 (wideMux_33_I1            ), //i
    .S0 (memory_AreaDBus_takeUpper), //i
    .O  (wideMux_33_O             )  //o
  );
  MUX2_LUT5 wideMux_34 (
    .I0 (wideMux_34_I0            ), //i
    .I1 (wideMux_34_I1            ), //i
    .S0 (memory_AreaDBus_takeUpper), //i
    .O  (wideMux_34_O             )  //o
  );
  MUX2_LUT5 wideMux_35 (
    .I0 (wideMux_35_I0            ), //i
    .I1 (wideMux_35_I1            ), //i
    .S0 (memory_AreaDBus_takeUpper), //i
    .O  (wideMux_35_O             )  //o
  );
  MUX2_LUT5 wideMux_36 (
    .I0 (wideMux_36_I0            ), //i
    .I1 (wideMux_36_I1            ), //i
    .S0 (memory_AreaDBus_takeUpper), //i
    .O  (wideMux_36_O             )  //o
  );
  MUX2_LUT5 wideMux_37 (
    .I0 (wideMux_37_I0            ), //i
    .I1 (wideMux_37_I1            ), //i
    .S0 (memory_AreaDBus_takeUpper), //i
    .O  (wideMux_37_O             )  //o
  );
  MUX2_LUT5 wideMux_38 (
    .I0 (wideMux_38_I0           ), //i
    .I1 (wideMux_38_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_38_O            )  //o
  );
  MUX2_LUT5 wideMux_39 (
    .I0 (wideMux_39_I0           ), //i
    .I1 (wideMux_39_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_39_O            )  //o
  );
  MUX2_LUT5 wideMux_40 (
    .I0 (wideMux_40_I0           ), //i
    .I1 (wideMux_40_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_40_O            )  //o
  );
  MUX2_LUT5 wideMux_41 (
    .I0 (wideMux_41_I0           ), //i
    .I1 (wideMux_41_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_41_O            )  //o
  );
  MUX2_LUT5 wideMux_42 (
    .I0 (wideMux_42_I0           ), //i
    .I1 (wideMux_42_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_42_O            )  //o
  );
  MUX2_LUT5 wideMux_43 (
    .I0 (wideMux_43_I0           ), //i
    .I1 (wideMux_43_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_43_O            )  //o
  );
  MUX2_LUT5 wideMux_44 (
    .I0 (wideMux_44_I0           ), //i
    .I1 (wideMux_44_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_44_O            )  //o
  );
  MUX2_LUT5 wideMux_45 (
    .I0 (wideMux_45_I0           ), //i
    .I1 (wideMux_45_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_45_O            )  //o
  );
  MUX2_LUT5 wideMux_46 (
    .I0 (wideMux_46_I0           ), //i
    .I1 (wideMux_46_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_46_O            )  //o
  );
  MUX2_LUT5 wideMux_47 (
    .I0 (wideMux_47_I0           ), //i
    .I1 (wideMux_47_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_47_O            )  //o
  );
  MUX2_LUT5 wideMux_48 (
    .I0 (wideMux_48_I0           ), //i
    .I1 (wideMux_48_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_48_O            )  //o
  );
  MUX2_LUT5 wideMux_49 (
    .I0 (wideMux_49_I0           ), //i
    .I1 (wideMux_49_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_49_O            )  //o
  );
  MUX2_LUT5 wideMux_50 (
    .I0 (wideMux_50_I0           ), //i
    .I1 (wideMux_50_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_50_O            )  //o
  );
  MUX2_LUT5 wideMux_51 (
    .I0 (wideMux_51_I0           ), //i
    .I1 (wideMux_51_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_51_O            )  //o
  );
  MUX2_LUT5 wideMux_52 (
    .I0 (wideMux_52_I0           ), //i
    .I1 (wideMux_52_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_52_O            )  //o
  );
  MUX2_LUT5 wideMux_53 (
    .I0 (wideMux_53_I0           ), //i
    .I1 (wideMux_53_I1           ), //i
    .S0 (memory_AreaDBus_takeWord), //i
    .O  (wideMux_53_O            )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_27 (
    .I0 (gowinLut_27_I0        ), //i
    .I1 (gowinLut_27_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_27_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_28 (
    .I0 (gowinLut_28_I0        ), //i
    .I1 (gowinLut_28_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_28_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_29 (
    .I0 (gowinLut_29_I0        ), //i
    .I1 (gowinLut_29_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_29_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_30 (
    .I0 (gowinLut_30_I0        ), //i
    .I1 (gowinLut_30_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_30_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_31 (
    .I0 (gowinLut_31_I0        ), //i
    .I1 (gowinLut_31_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_31_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_32 (
    .I0 (gowinLut_32_I0        ), //i
    .I1 (gowinLut_32_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_32_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_33 (
    .I0 (gowinLut_33_I0        ), //i
    .I1 (gowinLut_33_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_33_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_34 (
    .I0 (gowinLut_34_I0        ), //i
    .I1 (gowinLut_34_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_34_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_35 (
    .I0 (gowinLut_35_I0        ), //i
    .I1 (gowinLut_35_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_35_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_36 (
    .I0 (gowinLut_36_I0        ), //i
    .I1 (gowinLut_36_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_36_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_37 (
    .I0 (gowinLut_37_I0        ), //i
    .I1 (gowinLut_37_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_37_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_38 (
    .I0 (gowinLut_38_I0        ), //i
    .I1 (gowinLut_38_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_38_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_39 (
    .I0 (gowinLut_39_I0        ), //i
    .I1 (gowinLut_39_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_39_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_40 (
    .I0 (gowinLut_40_I0        ), //i
    .I1 (gowinLut_40_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_40_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_41 (
    .I0 (gowinLut_41_I0        ), //i
    .I1 (gowinLut_41_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_41_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_42 (
    .I0 (gowinLut_42_I0        ), //i
    .I1 (gowinLut_42_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_42_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_43 (
    .I0 (gowinLut_43_I0        ), //i
    .I1 (gowinLut_43_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_43_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_44 (
    .I0 (gowinLut_44_I0        ), //i
    .I1 (gowinLut_44_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_44_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_45 (
    .I0 (gowinLut_45_I0        ), //i
    .I1 (gowinLut_45_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_45_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_46 (
    .I0 (gowinLut_46_I0        ), //i
    .I1 (gowinLut_46_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_46_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_47 (
    .I0 (gowinLut_47_I0        ), //i
    .I1 (gowinLut_47_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_47_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_48 (
    .I0 (gowinLut_48_I0        ), //i
    .I1 (gowinLut_48_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_48_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_49 (
    .I0 (gowinLut_49_I0        ), //i
    .I1 (gowinLut_49_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_49_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_50 (
    .I0 (gowinLut_50_I0        ), //i
    .I1 (gowinLut_50_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_50_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_51 (
    .I0 (gowinLut_51_I0        ), //i
    .I1 (gowinLut_51_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_51_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_52 (
    .I0 (gowinLut_52_I0        ), //i
    .I1 (gowinLut_52_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_52_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_53 (
    .I0 (gowinLut_53_I0        ), //i
    .I1 (gowinLut_53_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_53_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_54 (
    .I0 (gowinLut_54_I0        ), //i
    .I1 (gowinLut_54_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_54_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_55 (
    .I0 (gowinLut_55_I0        ), //i
    .I1 (gowinLut_55_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_55_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_56 (
    .I0 (gowinLut_56_I0        ), //i
    .I1 (gowinLut_56_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_56_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_57 (
    .I0 (gowinLut_57_I0        ), //i
    .I1 (gowinLut_57_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_57_F         )  //o
  );
  LUT4 #(
    .INIT (16'h8e6a)
  ) gowinLut_58 (
    .I0 (gowinLut_58_I0        ), //i
    .I1 (gowinLut_58_I1        ), //i
    .I2 (execute_AreaAlu_codeLo), //i
    .I3 (execute_AreaAlu_codeHi), //i
    .F  (gowinLut_58_F         )  //o
  );
  MUX2_LUT5 wideMux_54 (
    .I0 (1'b0         ), //i
    .I1 (wideMux_54_I1), //i
    .S0 (wideMux_54_S0), //i
    .O  (wideMux_54_O )  //o
  );
  MUX2_LUT5 wideMux_55 (
    .I0 (1'b0         ), //i
    .I1 (wideMux_55_I1), //i
    .S0 (wideMux_55_S0), //i
    .O  (wideMux_55_O )  //o
  );
  MUX2_LUT5 wideMux_56 (
    .I0 (1'b0         ), //i
    .I1 (wideMux_56_I1), //i
    .S0 (wideMux_56_S0), //i
    .O  (wideMux_56_O )  //o
  );
  MUX2_LUT5 wideMux_57 (
    .I0 (1'b0         ), //i
    .I1 (wideMux_57_I1), //i
    .S0 (wideMux_57_S0), //i
    .O  (wideMux_57_O )  //o
  );
  MUX2_LUT5 wideMux_58 (
    .I0 (1'b0         ), //i
    .I1 (wideMux_58_I1), //i
    .S0 (wideMux_58_S0), //i
    .O  (wideMux_58_O )  //o
  );
  MUX2_LUT5 wideMux_59 (
    .I0 (1'b0         ), //i
    .I1 (wideMux_59_I1), //i
    .S0 (wideMux_59_S0), //i
    .O  (wideMux_59_O )  //o
  );
  MUX2_LUT5 wideMux_60 (
    .I0 (1'b0         ), //i
    .I1 (wideMux_60_I1), //i
    .S0 (wideMux_60_S0), //i
    .O  (wideMux_60_O )  //o
  );
  LUT4 #(
    .INIT (16'h00ca)
  ) gowinLut_59 (
    .I0 (gowinLut_59_I0         ), //i
    .I1 (gowinLut_59_I1         ), //i
    .I2 (execute_AreaSrc_rs     ), //i
    .I3 (execute_SRC2_FORCE_ZERO), //i
    .F  (gowinLut_59_F          )  //o
  );
  LUT4 #(
    .INIT (16'h00ca)
  ) gowinLut_60 (
    .I0 (gowinLut_60_I0         ), //i
    .I1 (gowinLut_60_I1         ), //i
    .I2 (execute_AreaSrc_rs     ), //i
    .I3 (execute_SRC2_FORCE_ZERO), //i
    .F  (gowinLut_60_F          )  //o
  );
  LUT4 #(
    .INIT (16'h00ca)
  ) gowinLut_61 (
    .I0 (gowinLut_61_I0         ), //i
    .I1 (gowinLut_61_I1         ), //i
    .I2 (execute_AreaSrc_rs     ), //i
    .I3 (execute_SRC2_FORCE_ZERO), //i
    .F  (gowinLut_61_F          )  //o
  );
  MUX2_LUT5 wideMux_61 (
    .I0 (gowinLut_61_F     ), //i
    .I1 (wideMux_61_I1     ), //i
    .S0 (execute_AreaSrc_pc), //i
    .O  (wideMux_61_O      )  //o
  );
  LUT4 #(
    .INIT (16'h00ca)
  ) gowinLut_62 (
    .I0 (gowinLut_62_I0         ), //i
    .I1 (gowinLut_62_I1         ), //i
    .I2 (execute_AreaSrc_rs     ), //i
    .I3 (execute_SRC2_FORCE_ZERO), //i
    .F  (gowinLut_62_F          )  //o
  );
  MUX2_LUT5 wideMux_62 (
    .I0 (gowinLut_62_F     ), //i
    .I1 (wideMux_62_I1     ), //i
    .S0 (execute_AreaSrc_pc), //i
    .O  (wideMux_62_O      )  //o
  );
  LUT4 #(
    .INIT (16'h00ca)
  ) gowinLut_63 (
    .I0 (gowinLut_63_I0         ), //i
    .I1 (gowinLut_63_I1         ), //i
    .I2 (execute_AreaSrc_rs     ), //i
    .I3 (execute_SRC2_FORCE_ZERO), //i
    .F  (gowinLut_63_F          )  //o
  );
  MUX2_LUT5 wideMux_63 (
    .I0 (gowinLut_63_F     ), //i
    .I1 (wideMux_63_I1     ), //i
    .S0 (execute_AreaSrc_pc), //i
    .O  (wideMux_63_O      )  //o
  );
  LUT4 #(
    .INIT (16'hf888)
  ) gowinLut_64 (
    .I0 (execute_AreaSrc_rs), //i
    .I1 (gowinLut_64_I1    ), //i
    .I2 (execute_AreaSrc_im), //i
    .I3 (gowinLut_64_I3    ), //i
    .F  (gowinLut_64_F     )  //o
  );
  MUX2_LUT5 wideMux_64 (
    .I0 (gowinLut_64_F     ), //i
    .I1 (wideMux_64_I1     ), //i
    .S0 (execute_AreaSrc_pc), //i
    .O  (wideMux_64_O      )  //o
  );
  LUT4 #(
    .INIT (16'hf888)
  ) gowinLut_65 (
    .I0 (execute_AreaSrc_rs), //i
    .I1 (gowinLut_65_I1    ), //i
    .I2 (execute_AreaSrc_im), //i
    .I3 (gowinLut_65_I3    ), //i
    .F  (gowinLut_65_F     )  //o
  );
  MUX2_LUT5 wideMux_65 (
    .I0 (gowinLut_65_F     ), //i
    .I1 (wideMux_65_I1     ), //i
    .S0 (execute_AreaSrc_pc), //i
    .O  (wideMux_65_O      )  //o
  );
  LUT4 #(
    .INIT (16'hf888)
  ) gowinLut_66 (
    .I0 (execute_AreaSrc_rs), //i
    .I1 (gowinLut_66_I1    ), //i
    .I2 (execute_AreaSrc_im), //i
    .I3 (gowinLut_66_I3    ), //i
    .F  (gowinLut_66_F     )  //o
  );
  MUX2_LUT5 wideMux_66 (
    .I0 (gowinLut_66_F     ), //i
    .I1 (wideMux_66_I1     ), //i
    .S0 (execute_AreaSrc_pc), //i
    .O  (wideMux_66_O      )  //o
  );
  LUT4 #(
    .INIT (16'hf888)
  ) gowinLut_67 (
    .I0 (execute_AreaSrc_rs), //i
    .I1 (gowinLut_67_I1    ), //i
    .I2 (execute_AreaSrc_im), //i
    .I3 (gowinLut_67_I3    ), //i
    .F  (gowinLut_67_F     )  //o
  );
  MUX2_LUT5 wideMux_67 (
    .I0 (gowinLut_67_F     ), //i
    .I1 (wideMux_67_I1     ), //i
    .S0 (execute_AreaSrc_pc), //i
    .O  (wideMux_67_O      )  //o
  );
  LUT4 #(
    .INIT (16'hf888)
  ) gowinLut_68 (
    .I0 (execute_AreaSrc_rs), //i
    .I1 (gowinLut_68_I1    ), //i
    .I2 (execute_AreaSrc_im), //i
    .I3 (gowinLut_68_I3    ), //i
    .F  (gowinLut_68_F     )  //o
  );
  MUX2_LUT5 wideMux_68 (
    .I0 (gowinLut_68_F     ), //i
    .I1 (wideMux_68_I1     ), //i
    .S0 (execute_AreaSrc_pc), //i
    .O  (wideMux_68_O      )  //o
  );
  LUT4 #(
    .INIT (16'hf888)
  ) gowinLut_69 (
    .I0 (execute_AreaSrc_rs), //i
    .I1 (gowinLut_69_I1    ), //i
    .I2 (execute_AreaSrc_im), //i
    .I3 (gowinLut_69_I3    ), //i
    .F  (gowinLut_69_F     )  //o
  );
  MUX2_LUT5 wideMux_69 (
    .I0 (gowinLut_69_F     ), //i
    .I1 (wideMux_69_I1     ), //i
    .S0 (execute_AreaSrc_pc), //i
    .O  (wideMux_69_O      )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_70 (
    .I0 (gowinLut_70_I0      ), //i
    .I1 (gowinLut_70_I1      ), //i
    .I2 (execute_AreaSrc_pick), //i
    .I3 (execute_AreaSrc_fill), //i
    .F  (gowinLut_70_F       )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_71 (
    .I0 (gowinLut_71_I0      ), //i
    .I1 (gowinLut_71_I1      ), //i
    .I2 (execute_AreaSrc_pick), //i
    .I3 (execute_AreaSrc_fill), //i
    .F  (gowinLut_71_F       )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_72 (
    .I0 (gowinLut_72_I0           ), //i
    .I1 (gowinLut_72_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_72_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_73 (
    .I0 (gowinLut_73_I0           ), //i
    .I1 (gowinLut_73_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_73_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_74 (
    .I0 (gowinLut_74_I0           ), //i
    .I1 (gowinLut_74_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_74_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_75 (
    .I0 (gowinLut_75_I0           ), //i
    .I1 (gowinLut_75_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_75_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_76 (
    .I0 (gowinLut_76_I0           ), //i
    .I1 (gowinLut_76_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_76_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_77 (
    .I0 (gowinLut_77_I0           ), //i
    .I1 (gowinLut_77_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_77_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_78 (
    .I0 (gowinLut_78_I0           ), //i
    .I1 (gowinLut_78_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_78_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_79 (
    .I0 (gowinLut_79_I0           ), //i
    .I1 (gowinLut_79_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_79_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_80 (
    .I0 (gowinLut_80_I0           ), //i
    .I1 (gowinLut_80_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_80_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_81 (
    .I0 (gowinLut_81_I0           ), //i
    .I1 (gowinLut_81_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_81_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_82 (
    .I0 (gowinLut_82_I0           ), //i
    .I1 (gowinLut_82_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_82_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_83 (
    .I0 (gowinLut_83_I0           ), //i
    .I1 (gowinLut_83_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_83_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_84 (
    .I0 (gowinLut_84_I0           ), //i
    .I1 (gowinLut_84_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_84_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_85 (
    .I0 (gowinLut_85_I0           ), //i
    .I1 (gowinLut_85_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_85_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_86 (
    .I0 (gowinLut_86_I0           ), //i
    .I1 (gowinLut_86_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_86_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_87 (
    .I0 (gowinLut_87_I0           ), //i
    .I1 (gowinLut_87_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_87_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_88 (
    .I0 (gowinLut_88_I0           ), //i
    .I1 (gowinLut_88_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_88_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_89 (
    .I0 (gowinLut_89_I0           ), //i
    .I1 (gowinLut_89_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_89_F            )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_90 (
    .I0 (gowinLut_90_I0           ), //i
    .I1 (gowinLut_90_I1           ), //i
    .I2 (execute_AreaSrc_pick     ), //i
    .I3 (execute_AreaSrc_upperFill), //i
    .F  (gowinLut_90_F            )  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit (
    .I0   (addSubBit_I0            ), //i
    .I1   (addSubBit_I1            ), //i
    .I3   (addSubBit_I3            ), //i
    .CIN  (execute_SRC_USE_SUB_LESS), //i
    .SUM  (addSubBit_SUM           ), //o
    .COUT (addSubBit_COUT          )  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_1 (
    .I0   (addSubBit_1_I0  ), //i
    .I1   (addSubBit_1_I1  ), //i
    .I3   (addSubBit_1_I3  ), //i
    .CIN  (addSubBit_COUT  ), //i
    .SUM  (addSubBit_1_SUM ), //o
    .COUT (addSubBit_1_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_2 (
    .I0   (addSubBit_2_I0  ), //i
    .I1   (addSubBit_2_I1  ), //i
    .I3   (addSubBit_2_I3  ), //i
    .CIN  (addSubBit_1_COUT), //i
    .SUM  (addSubBit_2_SUM ), //o
    .COUT (addSubBit_2_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_3 (
    .I0   (addSubBit_3_I0  ), //i
    .I1   (addSubBit_3_I1  ), //i
    .I3   (addSubBit_3_I3  ), //i
    .CIN  (addSubBit_2_COUT), //i
    .SUM  (addSubBit_3_SUM ), //o
    .COUT (addSubBit_3_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_4 (
    .I0   (addSubBit_4_I0  ), //i
    .I1   (addSubBit_4_I1  ), //i
    .I3   (addSubBit_4_I3  ), //i
    .CIN  (addSubBit_3_COUT), //i
    .SUM  (addSubBit_4_SUM ), //o
    .COUT (addSubBit_4_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_5 (
    .I0   (addSubBit_5_I0  ), //i
    .I1   (addSubBit_5_I1  ), //i
    .I3   (addSubBit_5_I3  ), //i
    .CIN  (addSubBit_4_COUT), //i
    .SUM  (addSubBit_5_SUM ), //o
    .COUT (addSubBit_5_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_6 (
    .I0   (addSubBit_6_I0  ), //i
    .I1   (addSubBit_6_I1  ), //i
    .I3   (addSubBit_6_I3  ), //i
    .CIN  (addSubBit_5_COUT), //i
    .SUM  (addSubBit_6_SUM ), //o
    .COUT (addSubBit_6_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_7 (
    .I0   (addSubBit_7_I0  ), //i
    .I1   (addSubBit_7_I1  ), //i
    .I3   (addSubBit_7_I3  ), //i
    .CIN  (addSubBit_6_COUT), //i
    .SUM  (addSubBit_7_SUM ), //o
    .COUT (addSubBit_7_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_8 (
    .I0   (addSubBit_8_I0  ), //i
    .I1   (addSubBit_8_I1  ), //i
    .I3   (addSubBit_8_I3  ), //i
    .CIN  (addSubBit_7_COUT), //i
    .SUM  (addSubBit_8_SUM ), //o
    .COUT (addSubBit_8_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_9 (
    .I0   (addSubBit_9_I0  ), //i
    .I1   (addSubBit_9_I1  ), //i
    .I3   (addSubBit_9_I3  ), //i
    .CIN  (addSubBit_8_COUT), //i
    .SUM  (addSubBit_9_SUM ), //o
    .COUT (addSubBit_9_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_10 (
    .I0   (addSubBit_10_I0  ), //i
    .I1   (addSubBit_10_I1  ), //i
    .I3   (addSubBit_10_I3  ), //i
    .CIN  (addSubBit_9_COUT ), //i
    .SUM  (addSubBit_10_SUM ), //o
    .COUT (addSubBit_10_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_11 (
    .I0   (addSubBit_11_I0  ), //i
    .I1   (addSubBit_11_I1  ), //i
    .I3   (addSubBit_11_I3  ), //i
    .CIN  (addSubBit_10_COUT), //i
    .SUM  (addSubBit_11_SUM ), //o
    .COUT (addSubBit_11_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_12 (
    .I0   (addSubBit_12_I0  ), //i
    .I1   (addSubBit_12_I1  ), //i
    .I3   (addSubBit_12_I3  ), //i
    .CIN  (addSubBit_11_COUT), //i
    .SUM  (addSubBit_12_SUM ), //o
    .COUT (addSubBit_12_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_13 (
    .I0   (addSubBit_13_I0  ), //i
    .I1   (addSubBit_13_I1  ), //i
    .I3   (addSubBit_13_I3  ), //i
    .CIN  (addSubBit_12_COUT), //i
    .SUM  (addSubBit_13_SUM ), //o
    .COUT (addSubBit_13_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_14 (
    .I0   (addSubBit_14_I0  ), //i
    .I1   (addSubBit_14_I1  ), //i
    .I3   (addSubBit_14_I3  ), //i
    .CIN  (addSubBit_13_COUT), //i
    .SUM  (addSubBit_14_SUM ), //o
    .COUT (addSubBit_14_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_15 (
    .I0   (addSubBit_15_I0  ), //i
    .I1   (addSubBit_15_I1  ), //i
    .I3   (addSubBit_15_I3  ), //i
    .CIN  (addSubBit_14_COUT), //i
    .SUM  (addSubBit_15_SUM ), //o
    .COUT (addSubBit_15_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_16 (
    .I0   (addSubBit_16_I0  ), //i
    .I1   (addSubBit_16_I1  ), //i
    .I3   (addSubBit_16_I3  ), //i
    .CIN  (addSubBit_15_COUT), //i
    .SUM  (addSubBit_16_SUM ), //o
    .COUT (addSubBit_16_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_17 (
    .I0   (addSubBit_17_I0  ), //i
    .I1   (addSubBit_17_I1  ), //i
    .I3   (addSubBit_17_I3  ), //i
    .CIN  (addSubBit_16_COUT), //i
    .SUM  (addSubBit_17_SUM ), //o
    .COUT (addSubBit_17_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_18 (
    .I0   (addSubBit_18_I0  ), //i
    .I1   (addSubBit_18_I1  ), //i
    .I3   (addSubBit_18_I3  ), //i
    .CIN  (addSubBit_17_COUT), //i
    .SUM  (addSubBit_18_SUM ), //o
    .COUT (addSubBit_18_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_19 (
    .I0   (addSubBit_19_I0  ), //i
    .I1   (addSubBit_19_I1  ), //i
    .I3   (addSubBit_19_I3  ), //i
    .CIN  (addSubBit_18_COUT), //i
    .SUM  (addSubBit_19_SUM ), //o
    .COUT (addSubBit_19_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_20 (
    .I0   (addSubBit_20_I0  ), //i
    .I1   (addSubBit_20_I1  ), //i
    .I3   (addSubBit_20_I3  ), //i
    .CIN  (addSubBit_19_COUT), //i
    .SUM  (addSubBit_20_SUM ), //o
    .COUT (addSubBit_20_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_21 (
    .I0   (addSubBit_21_I0  ), //i
    .I1   (addSubBit_21_I1  ), //i
    .I3   (addSubBit_21_I3  ), //i
    .CIN  (addSubBit_20_COUT), //i
    .SUM  (addSubBit_21_SUM ), //o
    .COUT (addSubBit_21_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_22 (
    .I0   (addSubBit_22_I0  ), //i
    .I1   (addSubBit_22_I1  ), //i
    .I3   (addSubBit_22_I3  ), //i
    .CIN  (addSubBit_21_COUT), //i
    .SUM  (addSubBit_22_SUM ), //o
    .COUT (addSubBit_22_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_23 (
    .I0   (addSubBit_23_I0  ), //i
    .I1   (addSubBit_23_I1  ), //i
    .I3   (addSubBit_23_I3  ), //i
    .CIN  (addSubBit_22_COUT), //i
    .SUM  (addSubBit_23_SUM ), //o
    .COUT (addSubBit_23_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_24 (
    .I0   (addSubBit_24_I0  ), //i
    .I1   (addSubBit_24_I1  ), //i
    .I3   (addSubBit_24_I3  ), //i
    .CIN  (addSubBit_23_COUT), //i
    .SUM  (addSubBit_24_SUM ), //o
    .COUT (addSubBit_24_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_25 (
    .I0   (addSubBit_25_I0  ), //i
    .I1   (addSubBit_25_I1  ), //i
    .I3   (addSubBit_25_I3  ), //i
    .CIN  (addSubBit_24_COUT), //i
    .SUM  (addSubBit_25_SUM ), //o
    .COUT (addSubBit_25_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_26 (
    .I0   (addSubBit_26_I0  ), //i
    .I1   (addSubBit_26_I1  ), //i
    .I3   (addSubBit_26_I3  ), //i
    .CIN  (addSubBit_25_COUT), //i
    .SUM  (addSubBit_26_SUM ), //o
    .COUT (addSubBit_26_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_27 (
    .I0   (addSubBit_27_I0  ), //i
    .I1   (addSubBit_27_I1  ), //i
    .I3   (addSubBit_27_I3  ), //i
    .CIN  (addSubBit_26_COUT), //i
    .SUM  (addSubBit_27_SUM ), //o
    .COUT (addSubBit_27_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_28 (
    .I0   (addSubBit_28_I0  ), //i
    .I1   (addSubBit_28_I1  ), //i
    .I3   (addSubBit_28_I3  ), //i
    .CIN  (addSubBit_27_COUT), //i
    .SUM  (addSubBit_28_SUM ), //o
    .COUT (addSubBit_28_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_29 (
    .I0   (addSubBit_29_I0  ), //i
    .I1   (addSubBit_29_I1  ), //i
    .I3   (addSubBit_29_I3  ), //i
    .CIN  (addSubBit_28_COUT), //i
    .SUM  (addSubBit_29_SUM ), //o
    .COUT (addSubBit_29_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_30 (
    .I0   (addSubBit_30_I0  ), //i
    .I1   (addSubBit_30_I1  ), //i
    .I3   (addSubBit_30_I3  ), //i
    .CIN  (addSubBit_29_COUT), //i
    .SUM  (addSubBit_30_SUM ), //o
    .COUT (addSubBit_30_COUT)  //o
  );
  ALU #(
    .ALU_MODE (2)
  ) addSubBit_31 (
    .I0   (addSubBit_31_I0  ), //i
    .I1   (addSubBit_31_I1  ), //i
    .I3   (addSubBit_31_I3  ), //i
    .CIN  (addSubBit_30_COUT), //i
    .SUM  (addSubBit_31_SUM ), //o
    .COUT (addSubBit_31_COUT)  //o
  );
  LUT4 #(
    .INIT (16'h8421)
  ) gowinLut_91 (
    .I0 (gowinLut_91_I0), //i
    .I1 (gowinLut_91_I1), //i
    .I2 (gowinLut_91_I2), //i
    .I3 (gowinLut_91_I3), //i
    .F  (gowinLut_91_F )  //o
  );
  LUT4 #(
    .INIT (16'h8421)
  ) gowinLut_92 (
    .I0 (gowinLut_92_I0), //i
    .I1 (gowinLut_92_I1), //i
    .I2 (gowinLut_92_I2), //i
    .I3 (gowinLut_92_I3), //i
    .F  (gowinLut_92_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_93 (
    .I0 (gowinLut_93_I0), //i
    .I1 (gowinLut_93_I1), //i
    .I2 (memHit0       ), //i
    .I3 (1'b0          ), //i
    .F  (gowinLut_93_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_94 (
    .I0 (gowinLut_94_I0), //i
    .I1 (gowinLut_94_I1), //i
    .I2 (memHit0       ), //i
    .I3 (1'b0          ), //i
    .F  (gowinLut_94_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_95 (
    .I0 (gowinLut_95_I0), //i
    .I1 (gowinLut_95_I1), //i
    .I2 (memHit0       ), //i
    .I3 (1'b0          ), //i
    .F  (gowinLut_95_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_96 (
    .I0 (gowinLut_96_I0), //i
    .I1 (gowinLut_96_I1), //i
    .I2 (memHit0       ), //i
    .I3 (1'b0          ), //i
    .F  (gowinLut_96_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_97 (
    .I0 (gowinLut_97_I0), //i
    .I1 (gowinLut_97_I1), //i
    .I2 (memHit0       ), //i
    .I3 (1'b0          ), //i
    .F  (gowinLut_97_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_98 (
    .I0 (gowinLut_98_I0), //i
    .I1 (gowinLut_98_I1), //i
    .I2 (memHit0       ), //i
    .I3 (1'b0          ), //i
    .F  (gowinLut_98_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_99 (
    .I0 (gowinLut_99_I0), //i
    .I1 (gowinLut_99_I1), //i
    .I2 (memHit0       ), //i
    .I3 (1'b0          ), //i
    .F  (gowinLut_99_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_100 (
    .I0 (gowinLut_100_I0), //i
    .I1 (gowinLut_100_I1), //i
    .I2 (memHit0        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_100_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_101 (
    .I0 (gowinLut_101_I0), //i
    .I1 (gowinLut_101_I1), //i
    .I2 (memHit0        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_101_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_102 (
    .I0 (gowinLut_102_I0), //i
    .I1 (gowinLut_102_I1), //i
    .I2 (memHit0        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_102_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_103 (
    .I0 (gowinLut_103_I0), //i
    .I1 (gowinLut_103_I1), //i
    .I2 (memHit0        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_103_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_104 (
    .I0 (gowinLut_104_I0), //i
    .I1 (gowinLut_104_I1), //i
    .I2 (memHit0        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_104_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_105 (
    .I0 (gowinLut_105_I0), //i
    .I1 (gowinLut_105_I1), //i
    .I2 (memHit0        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_105_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_106 (
    .I0 (gowinLut_106_I0), //i
    .I1 (gowinLut_106_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_106_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_107 (
    .I0 (gowinLut_107_I0), //i
    .I1 (gowinLut_107_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_107_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_108 (
    .I0 (gowinLut_108_I0), //i
    .I1 (gowinLut_108_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_108_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_109 (
    .I0 (gowinLut_109_I0), //i
    .I1 (gowinLut_109_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_109_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_110 (
    .I0 (gowinLut_110_I0), //i
    .I1 (gowinLut_110_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_110_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_111 (
    .I0 (gowinLut_111_I0), //i
    .I1 (gowinLut_111_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_111_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_112 (
    .I0 (gowinLut_112_I0), //i
    .I1 (gowinLut_112_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_112_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_113 (
    .I0 (gowinLut_113_I0), //i
    .I1 (gowinLut_113_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_113_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_114 (
    .I0 (gowinLut_114_I0), //i
    .I1 (gowinLut_114_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_114_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_115 (
    .I0 (gowinLut_115_I0), //i
    .I1 (gowinLut_115_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_115_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_116 (
    .I0 (gowinLut_116_I0), //i
    .I1 (gowinLut_116_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_116_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_117 (
    .I0 (gowinLut_117_I0), //i
    .I1 (gowinLut_117_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_117_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_118 (
    .I0 (gowinLut_118_I0), //i
    .I1 (gowinLut_118_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_118_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_119 (
    .I0 (gowinLut_119_I0), //i
    .I1 (gowinLut_119_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_119_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_120 (
    .I0 (gowinLut_120_I0), //i
    .I1 (gowinLut_120_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_120_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_121 (
    .I0 (gowinLut_121_I0), //i
    .I1 (gowinLut_121_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_121_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_122 (
    .I0 (gowinLut_122_I0), //i
    .I1 (gowinLut_122_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_122_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_123 (
    .I0 (gowinLut_123_I0), //i
    .I1 (gowinLut_123_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_123_F )  //o
  );
  LUT4 #(
    .INIT (16'hca00)
  ) gowinLut_124 (
    .I0 (gowinLut_124_I0), //i
    .I1 (gowinLut_124_I1), //i
    .I2 (memHit0        ), //i
    .I3 (_zz_I3         ), //i
    .F  (gowinLut_124_F )  //o
  );
  LUT4 #(
    .INIT (16'h8421)
  ) gowinLut_125 (
    .I0 (gowinLut_125_I0), //i
    .I1 (gowinLut_125_I1), //i
    .I2 (gowinLut_125_I2), //i
    .I3 (gowinLut_125_I3), //i
    .F  (gowinLut_125_F )  //o
  );
  LUT4 #(
    .INIT (16'h8421)
  ) gowinLut_126 (
    .I0 (gowinLut_126_I0), //i
    .I1 (gowinLut_126_I1), //i
    .I2 (gowinLut_126_I2), //i
    .I3 (gowinLut_126_I3), //i
    .F  (gowinLut_126_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_127 (
    .I0 (gowinLut_127_I0), //i
    .I1 (gowinLut_127_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_127_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_128 (
    .I0 (gowinLut_128_I0), //i
    .I1 (gowinLut_128_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_128_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_129 (
    .I0 (gowinLut_129_I0), //i
    .I1 (gowinLut_129_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_129_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_130 (
    .I0 (gowinLut_130_I0), //i
    .I1 (gowinLut_130_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_130_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_131 (
    .I0 (gowinLut_131_I0), //i
    .I1 (gowinLut_131_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_131_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_132 (
    .I0 (gowinLut_132_I0), //i
    .I1 (gowinLut_132_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_132_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_133 (
    .I0 (gowinLut_133_I0), //i
    .I1 (gowinLut_133_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_133_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_134 (
    .I0 (gowinLut_134_I0), //i
    .I1 (gowinLut_134_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_134_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_135 (
    .I0 (gowinLut_135_I0), //i
    .I1 (gowinLut_135_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_135_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_136 (
    .I0 (gowinLut_136_I0), //i
    .I1 (gowinLut_136_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_136_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_137 (
    .I0 (gowinLut_137_I0), //i
    .I1 (gowinLut_137_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_137_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_138 (
    .I0 (gowinLut_138_I0), //i
    .I1 (gowinLut_138_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_138_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_139 (
    .I0 (gowinLut_139_I0), //i
    .I1 (gowinLut_139_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_139_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_140 (
    .I0 (gowinLut_140_I0), //i
    .I1 (gowinLut_140_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_140_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_141 (
    .I0 (gowinLut_141_I0), //i
    .I1 (gowinLut_141_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_141_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_142 (
    .I0 (gowinLut_142_I0), //i
    .I1 (gowinLut_142_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_142_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_143 (
    .I0 (gowinLut_143_I0), //i
    .I1 (gowinLut_143_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_143_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_144 (
    .I0 (gowinLut_144_I0), //i
    .I1 (gowinLut_144_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_144_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_145 (
    .I0 (gowinLut_145_I0), //i
    .I1 (gowinLut_145_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_145_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_146 (
    .I0 (gowinLut_146_I0), //i
    .I1 (gowinLut_146_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_146_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_147 (
    .I0 (gowinLut_147_I0), //i
    .I1 (gowinLut_147_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_147_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_148 (
    .I0 (gowinLut_148_I0), //i
    .I1 (gowinLut_148_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_148_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_149 (
    .I0 (gowinLut_149_I0), //i
    .I1 (gowinLut_149_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_149_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_150 (
    .I0 (gowinLut_150_I0), //i
    .I1 (gowinLut_150_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_150_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_151 (
    .I0 (gowinLut_151_I0), //i
    .I1 (gowinLut_151_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_151_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_152 (
    .I0 (gowinLut_152_I0), //i
    .I1 (gowinLut_152_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_152_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_153 (
    .I0 (gowinLut_153_I0), //i
    .I1 (gowinLut_153_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_153_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_154 (
    .I0 (gowinLut_154_I0), //i
    .I1 (gowinLut_154_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_154_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_155 (
    .I0 (gowinLut_155_I0), //i
    .I1 (gowinLut_155_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_155_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_156 (
    .I0 (gowinLut_156_I0), //i
    .I1 (gowinLut_156_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_156_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_157 (
    .I0 (gowinLut_157_I0), //i
    .I1 (gowinLut_157_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_157_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_158 (
    .I0 (gowinLut_158_I0), //i
    .I1 (gowinLut_158_I1), //i
    .I2 (memHit1        ), //i
    .I3 (1'b0           ), //i
    .F  (gowinLut_158_F )  //o
  );
  LUT4 #(
    .INIT (16'h8421)
  ) gowinLut_159 (
    .I0 (gowinLut_159_I0), //i
    .I1 (gowinLut_159_I1), //i
    .I2 (gowinLut_159_I2), //i
    .I3 (gowinLut_159_I3), //i
    .F  (gowinLut_159_F )  //o
  );
  LUT4 #(
    .INIT (16'h8421)
  ) gowinLut_160 (
    .I0 (gowinLut_160_I0), //i
    .I1 (gowinLut_160_I1), //i
    .I2 (gowinLut_160_I2), //i
    .I3 (gowinLut_160_I3), //i
    .F  (gowinLut_160_F )  //o
  );
  LUT4 #(
    .INIT (16'h8421)
  ) gowinLut_161 (
    .I0 (gowinLut_161_I0), //i
    .I1 (gowinLut_161_I1), //i
    .I2 (gowinLut_161_I2), //i
    .I3 (gowinLut_161_I3), //i
    .F  (gowinLut_161_F )  //o
  );
  LUT4 #(
    .INIT (16'h8421)
  ) gowinLut_162 (
    .I0 (gowinLut_162_I0), //i
    .I1 (gowinLut_162_I1), //i
    .I2 (gowinLut_162_I2), //i
    .I3 (gowinLut_162_I3), //i
    .F  (gowinLut_162_F )  //o
  );
  LUT4 #(
    .INIT (16'h8421)
  ) gowinLut_163 (
    .I0 (gowinLut_163_I0), //i
    .I1 (gowinLut_163_I1), //i
    .I2 (gowinLut_163_I2), //i
    .I3 (gowinLut_163_I3), //i
    .F  (gowinLut_163_F )  //o
  );
  LUT4 #(
    .INIT (16'h8421)
  ) gowinLut_164 (
    .I0 (gowinLut_164_I0), //i
    .I1 (gowinLut_164_I1), //i
    .I2 (gowinLut_164_I2), //i
    .I3 (gowinLut_164_I3), //i
    .F  (gowinLut_164_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_165 (
    .I0 (gowinLut_165_I0), //i
    .I1 (gowinLut_165_I1), //i
    .I2 (gowinLut_165_I2), //i
    .I3 (gowinLut_165_I3), //i
    .F  (gowinLut_165_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_166 (
    .I0 (gowinLut_166_I0), //i
    .I1 (gowinLut_166_I1), //i
    .I2 (gowinLut_166_I2), //i
    .I3 (gowinLut_166_I3), //i
    .F  (gowinLut_166_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_167 (
    .I0 (gowinLut_167_I0), //i
    .I1 (gowinLut_167_I1), //i
    .I2 (gowinLut_167_I2), //i
    .I3 (gowinLut_167_I3), //i
    .F  (gowinLut_167_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_168 (
    .I0 (gowinLut_168_I0), //i
    .I1 (gowinLut_168_I1), //i
    .I2 (gowinLut_168_I2), //i
    .I3 (gowinLut_168_I3), //i
    .F  (gowinLut_168_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_169 (
    .I0 (gowinLut_169_I0), //i
    .I1 (gowinLut_169_I1), //i
    .I2 (gowinLut_169_I2), //i
    .I3 (gowinLut_169_I3), //i
    .F  (gowinLut_169_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_170 (
    .I0 (gowinLut_170_I0), //i
    .I1 (gowinLut_170_I1), //i
    .I2 (gowinLut_170_I2), //i
    .I3 (gowinLut_170_I3), //i
    .F  (gowinLut_170_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_171 (
    .I0 (gowinLut_171_I0), //i
    .I1 (gowinLut_171_I1), //i
    .I2 (gowinLut_171_I2), //i
    .I3 (gowinLut_171_I3), //i
    .F  (gowinLut_171_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_172 (
    .I0 (gowinLut_172_I0), //i
    .I1 (gowinLut_172_I1), //i
    .I2 (gowinLut_172_I2), //i
    .I3 (gowinLut_172_I3), //i
    .F  (gowinLut_172_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_173 (
    .I0 (gowinLut_173_I0), //i
    .I1 (gowinLut_173_I1), //i
    .I2 (gowinLut_173_I2), //i
    .I3 (gowinLut_173_I3), //i
    .F  (gowinLut_173_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_174 (
    .I0 (gowinLut_174_I0), //i
    .I1 (gowinLut_174_I1), //i
    .I2 (gowinLut_174_I2), //i
    .I3 (gowinLut_174_I3), //i
    .F  (gowinLut_174_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_175 (
    .I0 (gowinLut_175_I0), //i
    .I1 (gowinLut_175_I1), //i
    .I2 (gowinLut_175_I2), //i
    .I3 (gowinLut_175_I3), //i
    .F  (gowinLut_175_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_176 (
    .I0 (gowinLut_176_I0), //i
    .I1 (gowinLut_176_I1), //i
    .I2 (gowinLut_176_I2), //i
    .I3 (gowinLut_176_I3), //i
    .F  (gowinLut_176_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_177 (
    .I0 (gowinLut_177_I0), //i
    .I1 (gowinLut_177_I1), //i
    .I2 (gowinLut_177_I2), //i
    .I3 (gowinLut_177_I3), //i
    .F  (gowinLut_177_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_178 (
    .I0 (gowinLut_178_I0), //i
    .I1 (gowinLut_178_I1), //i
    .I2 (gowinLut_178_I2), //i
    .I3 (gowinLut_178_I3), //i
    .F  (gowinLut_178_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_179 (
    .I0 (gowinLut_179_I0), //i
    .I1 (gowinLut_179_I1), //i
    .I2 (gowinLut_179_I2), //i
    .I3 (gowinLut_179_I3), //i
    .F  (gowinLut_179_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_180 (
    .I0 (gowinLut_180_I0), //i
    .I1 (gowinLut_180_I1), //i
    .I2 (gowinLut_180_I2), //i
    .I3 (gowinLut_180_I3), //i
    .F  (gowinLut_180_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_181 (
    .I0 (gowinLut_181_I0), //i
    .I1 (gowinLut_181_I1), //i
    .I2 (gowinLut_181_I2), //i
    .I3 (gowinLut_181_I3), //i
    .F  (gowinLut_181_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_182 (
    .I0 (gowinLut_182_I0), //i
    .I1 (gowinLut_182_I1), //i
    .I2 (gowinLut_182_I2), //i
    .I3 (gowinLut_182_I3), //i
    .F  (gowinLut_182_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_183 (
    .I0 (gowinLut_183_I0), //i
    .I1 (gowinLut_183_I1), //i
    .I2 (gowinLut_183_I2), //i
    .I3 (gowinLut_183_I3), //i
    .F  (gowinLut_183_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_184 (
    .I0 (gowinLut_184_I0), //i
    .I1 (gowinLut_184_I1), //i
    .I2 (gowinLut_184_I2), //i
    .I3 (gowinLut_184_I3), //i
    .F  (gowinLut_184_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_185 (
    .I0 (gowinLut_185_I0), //i
    .I1 (gowinLut_185_I1), //i
    .I2 (gowinLut_185_I2), //i
    .I3 (gowinLut_185_I3), //i
    .F  (gowinLut_185_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_186 (
    .I0 (gowinLut_186_I0), //i
    .I1 (gowinLut_186_I1), //i
    .I2 (gowinLut_186_I2), //i
    .I3 (gowinLut_186_I3), //i
    .F  (gowinLut_186_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_187 (
    .I0 (gowinLut_187_I0), //i
    .I1 (gowinLut_187_I1), //i
    .I2 (gowinLut_187_I2), //i
    .I3 (gowinLut_187_I3), //i
    .F  (gowinLut_187_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_188 (
    .I0 (gowinLut_188_I0), //i
    .I1 (gowinLut_188_I1), //i
    .I2 (gowinLut_188_I2), //i
    .I3 (gowinLut_188_I3), //i
    .F  (gowinLut_188_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_189 (
    .I0 (gowinLut_189_I0), //i
    .I1 (gowinLut_189_I1), //i
    .I2 (gowinLut_189_I2), //i
    .I3 (gowinLut_189_I3), //i
    .F  (gowinLut_189_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_190 (
    .I0 (gowinLut_190_I0), //i
    .I1 (gowinLut_190_I1), //i
    .I2 (gowinLut_190_I2), //i
    .I3 (gowinLut_190_I3), //i
    .F  (gowinLut_190_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_191 (
    .I0 (gowinLut_191_I0), //i
    .I1 (gowinLut_191_I1), //i
    .I2 (gowinLut_191_I2), //i
    .I3 (gowinLut_191_I3), //i
    .F  (gowinLut_191_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_192 (
    .I0 (gowinLut_192_I0), //i
    .I1 (gowinLut_192_I1), //i
    .I2 (gowinLut_192_I2), //i
    .I3 (gowinLut_192_I3), //i
    .F  (gowinLut_192_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_193 (
    .I0 (gowinLut_193_I0), //i
    .I1 (gowinLut_193_I1), //i
    .I2 (gowinLut_193_I2), //i
    .I3 (gowinLut_193_I3), //i
    .F  (gowinLut_193_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_194 (
    .I0 (gowinLut_194_I0), //i
    .I1 (gowinLut_194_I1), //i
    .I2 (gowinLut_194_I2), //i
    .I3 (gowinLut_194_I3), //i
    .F  (gowinLut_194_F )  //o
  );
  LUT4 #(
    .INIT (16'h88f0)
  ) gowinLut_195 (
    .I0 (gowinLut_195_I0), //i
    .I1 (gowinLut_195_I1), //i
    .I2 (gowinLut_195_I2), //i
    .I3 (gowinLut_195_I3), //i
    .F  (gowinLut_195_F )  //o
  );
  ExMulShift execute_AreaMul_unit (
    .logicData             (execute_LOGIC_DATA[31:0]            ), //i
    .csrData               (_zz_csrData[31:0]                   ), //i
    .sum                   (execute_SRC_ADD_SUB[31:0]           ), //i
    .factor                (execute_AreaMul_factor[31:0]        ), //i
    .useLogic              (execute_USE_LOGIC                   ), //i
    .slt                   (execute_IS_SLT                      ), //i
    .less                  (execute_SRC_LESS                    ), //i
    .fill                  (memory_FILL                         ), //i
    .sign                  (memory_SIGN                         ), //i
    .op                    (execute_AreaMul_op[1:0]             ), //i
    .zeroShift             (execute_AreaMul_zeroShift           ), //i
    .mul                   (execute_IS_MUL                      ), //i
    .shift                 (execute_AreaMul_active              ), //i
    .left                  (execute_AreaMul_left                ), //i
    .arithmetic            (execute_AreaMul_unit_arithmetic     ), //i
    .ordinaryReady         (execute_BYPASSABLE_MEMORY_STAGE     ), //i
    .advance               (execute_AreaMul_unit_advance        ), //i
    .writeData             (execute_AreaMul_unit_writeData[31:0]), //o
    .readyInMem            (execute_AreaMul_unit_readyInMem     ), //o
    .io_mainClk            (io_mainClk                          ), //i
    .resetCtrl_systemReset (resetCtrl_systemReset               )  //i
  );
  always @(*) begin
    case(_zz_AreaFetch_jump_pcLoad_payload_5)
      2'b00 : _zz_AreaFetch_jump_pcLoad_payload_4 = AreaCsr_jumpInterface_payload;
      2'b01 : _zz_AreaFetch_jump_pcLoad_payload_4 = AreaBranch_jumpInterface_payload;
      default : _zz_AreaFetch_jump_pcLoad_payload_4 = AreaFetch_predictionJumpInterface_payload;
    endcase
  end

  `ifndef SYNTHESIS
  always @(*) begin
    case(decode_SHIFT_CTRL)
      ShiftCtrlEnum_DISABLE_1 : decode_SHIFT_CTRL_string = "DISABLE_1";
      ShiftCtrlEnum_SLL_1 : decode_SHIFT_CTRL_string = "SLL_1    ";
      ShiftCtrlEnum_SRL_1 : decode_SHIFT_CTRL_string = "SRL_1    ";
      ShiftCtrlEnum_SRA_1 : decode_SHIFT_CTRL_string = "SRA_1    ";
      default : decode_SHIFT_CTRL_string = "?????????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_SHIFT_CTRL)
      ShiftCtrlEnum_DISABLE_1 : _zz_decode_SHIFT_CTRL_string = "DISABLE_1";
      ShiftCtrlEnum_SLL_1 : _zz_decode_SHIFT_CTRL_string = "SLL_1    ";
      ShiftCtrlEnum_SRL_1 : _zz_decode_SHIFT_CTRL_string = "SRL_1    ";
      ShiftCtrlEnum_SRA_1 : _zz_decode_SHIFT_CTRL_string = "SRA_1    ";
      default : _zz_decode_SHIFT_CTRL_string = "?????????";
    endcase
  end
  always @(*) begin
    case(decode_ALU_BITWISE_CTRL)
      AluBitwiseCtrlEnum_XOR_1 : decode_ALU_BITWISE_CTRL_string = "XOR_1";
      AluBitwiseCtrlEnum_OR_1 : decode_ALU_BITWISE_CTRL_string = "OR_1 ";
      AluBitwiseCtrlEnum_AND_1 : decode_ALU_BITWISE_CTRL_string = "AND_1";
      default : decode_ALU_BITWISE_CTRL_string = "?????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_ALU_BITWISE_CTRL)
      AluBitwiseCtrlEnum_XOR_1 : _zz_decode_ALU_BITWISE_CTRL_string = "XOR_1";
      AluBitwiseCtrlEnum_OR_1 : _zz_decode_ALU_BITWISE_CTRL_string = "OR_1 ";
      AluBitwiseCtrlEnum_AND_1 : _zz_decode_ALU_BITWISE_CTRL_string = "AND_1";
      default : _zz_decode_ALU_BITWISE_CTRL_string = "?????";
    endcase
  end
  always @(*) begin
    case(decode_ALU_CTRL)
      AluCtrlEnum_ADD_SUB : decode_ALU_CTRL_string = "ADD_SUB ";
      AluCtrlEnum_SLT_SLTU : decode_ALU_CTRL_string = "SLT_SLTU";
      AluCtrlEnum_BITWISE : decode_ALU_CTRL_string = "BITWISE ";
      default : decode_ALU_CTRL_string = "????????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_ALU_CTRL)
      AluCtrlEnum_ADD_SUB : _zz_decode_ALU_CTRL_string = "ADD_SUB ";
      AluCtrlEnum_SLT_SLTU : _zz_decode_ALU_CTRL_string = "SLT_SLTU";
      AluCtrlEnum_BITWISE : _zz_decode_ALU_CTRL_string = "BITWISE ";
      default : _zz_decode_ALU_CTRL_string = "????????";
    endcase
  end
  always @(*) begin
    case(decode_ENV_CTRL)
      EnvCtrlEnum_NONE : decode_ENV_CTRL_string = "NONE";
      EnvCtrlEnum_XRET : decode_ENV_CTRL_string = "XRET";
      default : decode_ENV_CTRL_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_ENV_CTRL)
      EnvCtrlEnum_NONE : _zz_decode_ENV_CTRL_string = "NONE";
      EnvCtrlEnum_XRET : _zz_decode_ENV_CTRL_string = "XRET";
      default : _zz_decode_ENV_CTRL_string = "????";
    endcase
  end
  always @(*) begin
    case(decode_SRC2_CTRL)
      Src2CtrlEnum_RS : decode_SRC2_CTRL_string = "RS ";
      Src2CtrlEnum_IMI : decode_SRC2_CTRL_string = "IMI";
      Src2CtrlEnum_IMS : decode_SRC2_CTRL_string = "IMS";
      Src2CtrlEnum_PC : decode_SRC2_CTRL_string = "PC ";
      default : decode_SRC2_CTRL_string = "???";
    endcase
  end
  always @(*) begin
    case(_zz_decode_SRC2_CTRL)
      Src2CtrlEnum_RS : _zz_decode_SRC2_CTRL_string = "RS ";
      Src2CtrlEnum_IMI : _zz_decode_SRC2_CTRL_string = "IMI";
      Src2CtrlEnum_IMS : _zz_decode_SRC2_CTRL_string = "IMS";
      Src2CtrlEnum_PC : _zz_decode_SRC2_CTRL_string = "PC ";
      default : _zz_decode_SRC2_CTRL_string = "???";
    endcase
  end
  always @(*) begin
    case(decode_SRC1_CTRL)
      Src1CtrlEnum_RS : decode_SRC1_CTRL_string = "RS          ";
      Src1CtrlEnum_IMU : decode_SRC1_CTRL_string = "IMU         ";
      Src1CtrlEnum_PC_INCREMENT : decode_SRC1_CTRL_string = "PC_INCREMENT";
      Src1CtrlEnum_URS1 : decode_SRC1_CTRL_string = "URS1        ";
      default : decode_SRC1_CTRL_string = "????????????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_SRC1_CTRL)
      Src1CtrlEnum_RS : _zz_decode_SRC1_CTRL_string = "RS          ";
      Src1CtrlEnum_IMU : _zz_decode_SRC1_CTRL_string = "IMU         ";
      Src1CtrlEnum_PC_INCREMENT : _zz_decode_SRC1_CTRL_string = "PC_INCREMENT";
      Src1CtrlEnum_URS1 : _zz_decode_SRC1_CTRL_string = "URS1        ";
      default : _zz_decode_SRC1_CTRL_string = "????????????";
    endcase
  end
  always @(*) begin
    case(execute_SRC2_CTRL)
      Src2CtrlEnum_RS : execute_SRC2_CTRL_string = "RS ";
      Src2CtrlEnum_IMI : execute_SRC2_CTRL_string = "IMI";
      Src2CtrlEnum_IMS : execute_SRC2_CTRL_string = "IMS";
      Src2CtrlEnum_PC : execute_SRC2_CTRL_string = "PC ";
      default : execute_SRC2_CTRL_string = "???";
    endcase
  end
  always @(*) begin
    case(_zz_execute_SRC2_CTRL)
      Src2CtrlEnum_RS : _zz_execute_SRC2_CTRL_string = "RS ";
      Src2CtrlEnum_IMI : _zz_execute_SRC2_CTRL_string = "IMI";
      Src2CtrlEnum_IMS : _zz_execute_SRC2_CTRL_string = "IMS";
      Src2CtrlEnum_PC : _zz_execute_SRC2_CTRL_string = "PC ";
      default : _zz_execute_SRC2_CTRL_string = "???";
    endcase
  end
  always @(*) begin
    case(execute_SRC1_CTRL)
      Src1CtrlEnum_RS : execute_SRC1_CTRL_string = "RS          ";
      Src1CtrlEnum_IMU : execute_SRC1_CTRL_string = "IMU         ";
      Src1CtrlEnum_PC_INCREMENT : execute_SRC1_CTRL_string = "PC_INCREMENT";
      Src1CtrlEnum_URS1 : execute_SRC1_CTRL_string = "URS1        ";
      default : execute_SRC1_CTRL_string = "????????????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_SRC1_CTRL)
      Src1CtrlEnum_RS : _zz_execute_SRC1_CTRL_string = "RS          ";
      Src1CtrlEnum_IMU : _zz_execute_SRC1_CTRL_string = "IMU         ";
      Src1CtrlEnum_PC_INCREMENT : _zz_execute_SRC1_CTRL_string = "PC_INCREMENT";
      Src1CtrlEnum_URS1 : _zz_execute_SRC1_CTRL_string = "URS1        ";
      default : _zz_execute_SRC1_CTRL_string = "????????????";
    endcase
  end
  always @(*) begin
    case(execute_ALU_BITWISE_CTRL)
      AluBitwiseCtrlEnum_XOR_1 : execute_ALU_BITWISE_CTRL_string = "XOR_1";
      AluBitwiseCtrlEnum_OR_1 : execute_ALU_BITWISE_CTRL_string = "OR_1 ";
      AluBitwiseCtrlEnum_AND_1 : execute_ALU_BITWISE_CTRL_string = "AND_1";
      default : execute_ALU_BITWISE_CTRL_string = "?????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_ALU_BITWISE_CTRL)
      AluBitwiseCtrlEnum_XOR_1 : _zz_execute_ALU_BITWISE_CTRL_string = "XOR_1";
      AluBitwiseCtrlEnum_OR_1 : _zz_execute_ALU_BITWISE_CTRL_string = "OR_1 ";
      AluBitwiseCtrlEnum_AND_1 : _zz_execute_ALU_BITWISE_CTRL_string = "AND_1";
      default : _zz_execute_ALU_BITWISE_CTRL_string = "?????";
    endcase
  end
  always @(*) begin
    case(execute_ALU_CTRL)
      AluCtrlEnum_ADD_SUB : execute_ALU_CTRL_string = "ADD_SUB ";
      AluCtrlEnum_SLT_SLTU : execute_ALU_CTRL_string = "SLT_SLTU";
      AluCtrlEnum_BITWISE : execute_ALU_CTRL_string = "BITWISE ";
      default : execute_ALU_CTRL_string = "????????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_ALU_CTRL)
      AluCtrlEnum_ADD_SUB : _zz_execute_ALU_CTRL_string = "ADD_SUB ";
      AluCtrlEnum_SLT_SLTU : _zz_execute_ALU_CTRL_string = "SLT_SLTU";
      AluCtrlEnum_BITWISE : _zz_execute_ALU_CTRL_string = "BITWISE ";
      default : _zz_execute_ALU_CTRL_string = "????????";
    endcase
  end
  always @(*) begin
    case(execute_SHIFT_CTRL)
      ShiftCtrlEnum_DISABLE_1 : execute_SHIFT_CTRL_string = "DISABLE_1";
      ShiftCtrlEnum_SLL_1 : execute_SHIFT_CTRL_string = "SLL_1    ";
      ShiftCtrlEnum_SRL_1 : execute_SHIFT_CTRL_string = "SRL_1    ";
      ShiftCtrlEnum_SRA_1 : execute_SHIFT_CTRL_string = "SRA_1    ";
      default : execute_SHIFT_CTRL_string = "?????????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_SHIFT_CTRL)
      ShiftCtrlEnum_DISABLE_1 : _zz_execute_SHIFT_CTRL_string = "DISABLE_1";
      ShiftCtrlEnum_SLL_1 : _zz_execute_SHIFT_CTRL_string = "SLL_1    ";
      ShiftCtrlEnum_SRL_1 : _zz_execute_SHIFT_CTRL_string = "SRL_1    ";
      ShiftCtrlEnum_SRA_1 : _zz_execute_SHIFT_CTRL_string = "SRA_1    ";
      default : _zz_execute_SHIFT_CTRL_string = "?????????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_BRANCH_CTRL)
      BranchCtrlEnum_INC : _zz_decode_BRANCH_CTRL_string = "INC ";
      BranchCtrlEnum_B : _zz_decode_BRANCH_CTRL_string = "B   ";
      BranchCtrlEnum_JAL : _zz_decode_BRANCH_CTRL_string = "JAL ";
      BranchCtrlEnum_JALR : _zz_decode_BRANCH_CTRL_string = "JALR";
      default : _zz_decode_BRANCH_CTRL_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_SHIFT_CTRL_1)
      ShiftCtrlEnum_DISABLE_1 : _zz_decode_SHIFT_CTRL_1_string = "DISABLE_1";
      ShiftCtrlEnum_SLL_1 : _zz_decode_SHIFT_CTRL_1_string = "SLL_1    ";
      ShiftCtrlEnum_SRL_1 : _zz_decode_SHIFT_CTRL_1_string = "SRL_1    ";
      ShiftCtrlEnum_SRA_1 : _zz_decode_SHIFT_CTRL_1_string = "SRA_1    ";
      default : _zz_decode_SHIFT_CTRL_1_string = "?????????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_ALU_BITWISE_CTRL_1)
      AluBitwiseCtrlEnum_XOR_1 : _zz_decode_ALU_BITWISE_CTRL_1_string = "XOR_1";
      AluBitwiseCtrlEnum_OR_1 : _zz_decode_ALU_BITWISE_CTRL_1_string = "OR_1 ";
      AluBitwiseCtrlEnum_AND_1 : _zz_decode_ALU_BITWISE_CTRL_1_string = "AND_1";
      default : _zz_decode_ALU_BITWISE_CTRL_1_string = "?????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_ALU_CTRL_1)
      AluCtrlEnum_ADD_SUB : _zz_decode_ALU_CTRL_1_string = "ADD_SUB ";
      AluCtrlEnum_SLT_SLTU : _zz_decode_ALU_CTRL_1_string = "SLT_SLTU";
      AluCtrlEnum_BITWISE : _zz_decode_ALU_CTRL_1_string = "BITWISE ";
      default : _zz_decode_ALU_CTRL_1_string = "????????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_ENV_CTRL_1)
      EnvCtrlEnum_NONE : _zz_decode_ENV_CTRL_1_string = "NONE";
      EnvCtrlEnum_XRET : _zz_decode_ENV_CTRL_1_string = "XRET";
      default : _zz_decode_ENV_CTRL_1_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_SRC2_CTRL_1)
      Src2CtrlEnum_RS : _zz_decode_SRC2_CTRL_1_string = "RS ";
      Src2CtrlEnum_IMI : _zz_decode_SRC2_CTRL_1_string = "IMI";
      Src2CtrlEnum_IMS : _zz_decode_SRC2_CTRL_1_string = "IMS";
      Src2CtrlEnum_PC : _zz_decode_SRC2_CTRL_1_string = "PC ";
      default : _zz_decode_SRC2_CTRL_1_string = "???";
    endcase
  end
  always @(*) begin
    case(_zz_decode_SRC1_CTRL_1)
      Src1CtrlEnum_RS : _zz_decode_SRC1_CTRL_1_string = "RS          ";
      Src1CtrlEnum_IMU : _zz_decode_SRC1_CTRL_1_string = "IMU         ";
      Src1CtrlEnum_PC_INCREMENT : _zz_decode_SRC1_CTRL_1_string = "PC_INCREMENT";
      Src1CtrlEnum_URS1 : _zz_decode_SRC1_CTRL_1_string = "URS1        ";
      default : _zz_decode_SRC1_CTRL_1_string = "????????????";
    endcase
  end
  always @(*) begin
    case(execute_ENV_CTRL)
      EnvCtrlEnum_NONE : execute_ENV_CTRL_string = "NONE";
      EnvCtrlEnum_XRET : execute_ENV_CTRL_string = "XRET";
      default : execute_ENV_CTRL_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_ENV_CTRL)
      EnvCtrlEnum_NONE : _zz_execute_ENV_CTRL_string = "NONE";
      EnvCtrlEnum_XRET : _zz_execute_ENV_CTRL_string = "XRET";
      default : _zz_execute_ENV_CTRL_string = "????";
    endcase
  end
  always @(*) begin
    case(memory_ENV_CTRL)
      EnvCtrlEnum_NONE : memory_ENV_CTRL_string = "NONE";
      EnvCtrlEnum_XRET : memory_ENV_CTRL_string = "XRET";
      default : memory_ENV_CTRL_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_memory_ENV_CTRL)
      EnvCtrlEnum_NONE : _zz_memory_ENV_CTRL_string = "NONE";
      EnvCtrlEnum_XRET : _zz_memory_ENV_CTRL_string = "XRET";
      default : _zz_memory_ENV_CTRL_string = "????";
    endcase
  end
  always @(*) begin
    case(execute_BRANCH_CTRL)
      BranchCtrlEnum_INC : execute_BRANCH_CTRL_string = "INC ";
      BranchCtrlEnum_B : execute_BRANCH_CTRL_string = "B   ";
      BranchCtrlEnum_JAL : execute_BRANCH_CTRL_string = "JAL ";
      BranchCtrlEnum_JALR : execute_BRANCH_CTRL_string = "JALR";
      default : execute_BRANCH_CTRL_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_BRANCH_CTRL)
      BranchCtrlEnum_INC : _zz_execute_BRANCH_CTRL_string = "INC ";
      BranchCtrlEnum_B : _zz_execute_BRANCH_CTRL_string = "B   ";
      BranchCtrlEnum_JAL : _zz_execute_BRANCH_CTRL_string = "JAL ";
      BranchCtrlEnum_JALR : _zz_execute_BRANCH_CTRL_string = "JALR";
      default : _zz_execute_BRANCH_CTRL_string = "????";
    endcase
  end
  always @(*) begin
    case(decode_BRANCH_CTRL)
      BranchCtrlEnum_INC : decode_BRANCH_CTRL_string = "INC ";
      BranchCtrlEnum_B : decode_BRANCH_CTRL_string = "B   ";
      BranchCtrlEnum_JAL : decode_BRANCH_CTRL_string = "JAL ";
      BranchCtrlEnum_JALR : decode_BRANCH_CTRL_string = "JALR";
      default : decode_BRANCH_CTRL_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_BRANCH_CTRL_1)
      BranchCtrlEnum_INC : _zz_decode_BRANCH_CTRL_1_string = "INC ";
      BranchCtrlEnum_B : _zz_decode_BRANCH_CTRL_1_string = "B   ";
      BranchCtrlEnum_JAL : _zz_decode_BRANCH_CTRL_1_string = "JAL ";
      BranchCtrlEnum_JALR : _zz_decode_BRANCH_CTRL_1_string = "JALR";
      default : _zz_decode_BRANCH_CTRL_1_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_SRC1_CTRL_2)
      Src1CtrlEnum_RS : _zz_decode_SRC1_CTRL_2_string = "RS          ";
      Src1CtrlEnum_IMU : _zz_decode_SRC1_CTRL_2_string = "IMU         ";
      Src1CtrlEnum_PC_INCREMENT : _zz_decode_SRC1_CTRL_2_string = "PC_INCREMENT";
      Src1CtrlEnum_URS1 : _zz_decode_SRC1_CTRL_2_string = "URS1        ";
      default : _zz_decode_SRC1_CTRL_2_string = "????????????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_SRC2_CTRL_2)
      Src2CtrlEnum_RS : _zz_decode_SRC2_CTRL_2_string = "RS ";
      Src2CtrlEnum_IMI : _zz_decode_SRC2_CTRL_2_string = "IMI";
      Src2CtrlEnum_IMS : _zz_decode_SRC2_CTRL_2_string = "IMS";
      Src2CtrlEnum_PC : _zz_decode_SRC2_CTRL_2_string = "PC ";
      default : _zz_decode_SRC2_CTRL_2_string = "???";
    endcase
  end
  always @(*) begin
    case(_zz_decode_ENV_CTRL_2)
      EnvCtrlEnum_NONE : _zz_decode_ENV_CTRL_2_string = "NONE";
      EnvCtrlEnum_XRET : _zz_decode_ENV_CTRL_2_string = "XRET";
      default : _zz_decode_ENV_CTRL_2_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_ALU_CTRL_2)
      AluCtrlEnum_ADD_SUB : _zz_decode_ALU_CTRL_2_string = "ADD_SUB ";
      AluCtrlEnum_SLT_SLTU : _zz_decode_ALU_CTRL_2_string = "SLT_SLTU";
      AluCtrlEnum_BITWISE : _zz_decode_ALU_CTRL_2_string = "BITWISE ";
      default : _zz_decode_ALU_CTRL_2_string = "????????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_ALU_BITWISE_CTRL_2)
      AluBitwiseCtrlEnum_XOR_1 : _zz_decode_ALU_BITWISE_CTRL_2_string = "XOR_1";
      AluBitwiseCtrlEnum_OR_1 : _zz_decode_ALU_BITWISE_CTRL_2_string = "OR_1 ";
      AluBitwiseCtrlEnum_AND_1 : _zz_decode_ALU_BITWISE_CTRL_2_string = "AND_1";
      default : _zz_decode_ALU_BITWISE_CTRL_2_string = "?????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_SHIFT_CTRL_2)
      ShiftCtrlEnum_DISABLE_1 : _zz_decode_SHIFT_CTRL_2_string = "DISABLE_1";
      ShiftCtrlEnum_SLL_1 : _zz_decode_SHIFT_CTRL_2_string = "SLL_1    ";
      ShiftCtrlEnum_SRL_1 : _zz_decode_SHIFT_CTRL_2_string = "SRL_1    ";
      ShiftCtrlEnum_SRA_1 : _zz_decode_SHIFT_CTRL_2_string = "SRA_1    ";
      default : _zz_decode_SHIFT_CTRL_2_string = "?????????";
    endcase
  end
  always @(*) begin
    case(_zz_decode_BRANCH_CTRL_2)
      BranchCtrlEnum_INC : _zz_decode_BRANCH_CTRL_2_string = "INC ";
      BranchCtrlEnum_B : _zz_decode_BRANCH_CTRL_2_string = "B   ";
      BranchCtrlEnum_JAL : _zz_decode_BRANCH_CTRL_2_string = "JAL ";
      BranchCtrlEnum_JALR : _zz_decode_BRANCH_CTRL_2_string = "JALR";
      default : _zz_decode_BRANCH_CTRL_2_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_SRC1_CTRL_1)
      Src1CtrlEnum_RS : _zz_execute_SRC1_CTRL_1_string = "RS          ";
      Src1CtrlEnum_IMU : _zz_execute_SRC1_CTRL_1_string = "IMU         ";
      Src1CtrlEnum_PC_INCREMENT : _zz_execute_SRC1_CTRL_1_string = "PC_INCREMENT";
      Src1CtrlEnum_URS1 : _zz_execute_SRC1_CTRL_1_string = "URS1        ";
      default : _zz_execute_SRC1_CTRL_1_string = "????????????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_SRC2_CTRL_1)
      Src2CtrlEnum_RS : _zz_execute_SRC2_CTRL_1_string = "RS ";
      Src2CtrlEnum_IMI : _zz_execute_SRC2_CTRL_1_string = "IMI";
      Src2CtrlEnum_IMS : _zz_execute_SRC2_CTRL_1_string = "IMS";
      Src2CtrlEnum_PC : _zz_execute_SRC2_CTRL_1_string = "PC ";
      default : _zz_execute_SRC2_CTRL_1_string = "???";
    endcase
  end
  always @(*) begin
    case(_zz_execute_ALU_CTRL_1)
      AluCtrlEnum_ADD_SUB : _zz_execute_ALU_CTRL_1_string = "ADD_SUB ";
      AluCtrlEnum_SLT_SLTU : _zz_execute_ALU_CTRL_1_string = "SLT_SLTU";
      AluCtrlEnum_BITWISE : _zz_execute_ALU_CTRL_1_string = "BITWISE ";
      default : _zz_execute_ALU_CTRL_1_string = "????????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_ALU_BITWISE_CTRL_1)
      AluBitwiseCtrlEnum_XOR_1 : _zz_execute_ALU_BITWISE_CTRL_1_string = "XOR_1";
      AluBitwiseCtrlEnum_OR_1 : _zz_execute_ALU_BITWISE_CTRL_1_string = "OR_1 ";
      AluBitwiseCtrlEnum_AND_1 : _zz_execute_ALU_BITWISE_CTRL_1_string = "AND_1";
      default : _zz_execute_ALU_BITWISE_CTRL_1_string = "?????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_BRANCH_CTRL_1)
      BranchCtrlEnum_INC : _zz_execute_BRANCH_CTRL_1_string = "INC ";
      BranchCtrlEnum_B : _zz_execute_BRANCH_CTRL_1_string = "B   ";
      BranchCtrlEnum_JAL : _zz_execute_BRANCH_CTRL_1_string = "JAL ";
      BranchCtrlEnum_JALR : _zz_execute_BRANCH_CTRL_1_string = "JALR";
      default : _zz_execute_BRANCH_CTRL_1_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_SHIFT_CTRL_1)
      ShiftCtrlEnum_DISABLE_1 : _zz_execute_SHIFT_CTRL_1_string = "DISABLE_1";
      ShiftCtrlEnum_SLL_1 : _zz_execute_SHIFT_CTRL_1_string = "SLL_1    ";
      ShiftCtrlEnum_SRL_1 : _zz_execute_SHIFT_CTRL_1_string = "SRL_1    ";
      ShiftCtrlEnum_SRA_1 : _zz_execute_SHIFT_CTRL_1_string = "SRA_1    ";
      default : _zz_execute_SHIFT_CTRL_1_string = "?????????";
    endcase
  end
  always @(*) begin
    case(_zz_execute_ENV_CTRL_2)
      EnvCtrlEnum_NONE : _zz_execute_ENV_CTRL_2_string = "NONE";
      EnvCtrlEnum_XRET : _zz_execute_ENV_CTRL_2_string = "XRET";
      default : _zz_execute_ENV_CTRL_2_string = "????";
    endcase
  end
  always @(*) begin
    case(_zz_memory_ENV_CTRL_1)
      EnvCtrlEnum_NONE : _zz_memory_ENV_CTRL_1_string = "NONE";
      EnvCtrlEnum_XRET : _zz_memory_ENV_CTRL_1_string = "XRET";
      default : _zz_memory_ENV_CTRL_1_string = "????";
    endcase
  end
  `endif

  assign execute_SUBTYPE = (&execute_INSTRUCTION[29 : 28]);
  assign execute_REGFILE_WRITE_DATA = 32'h0;
  assign execute_MEMORY_ADDRESS_LOW = dBus_cmd_payload_address[1 : 0];
  assign decode_DO_EBREAK = (((! DebugPlugin_haltIt) && (decode_IS_EBREAK || 1'b0)) && DebugPlugin_allowEBreak);
  assign decode_SRC2_FORCE_ZERO = (decode_SRC_ADD_ZERO && (! decode_SRC_USE_SUB_LESS));
  assign decode_IS_MUL = _zz_decode_IS_MUL[25];
  assign decode_SHIFT_CTRL = _zz_decode_SHIFT_CTRL;
  assign decode_ALU_BITWISE_CTRL = _zz_decode_ALU_BITWISE_CTRL;
  assign decode_SRC_LESS_UNSIGNED = _zz_decode_IS_MUL[17];
  assign decode_ALU_CTRL = _zz_decode_ALU_CTRL;
  assign decode_ENV_CTRL = _zz_decode_ENV_CTRL;
  assign decode_IS_CSR = _zz_decode_IS_MUL[13];
  assign decode_RS2_USE = _zz_decode_IS_MUL[12];
  assign decode_MEMORY_STORE = _zz_decode_IS_MUL[10];
  assign decode_BYPASSABLE_MEMORY_STAGE = _zz_decode_IS_MUL[9];
  assign decode_REGFILE_WRITE_VALID = _zz_decode_IS_MUL[7];
  assign decode_SRC2_CTRL = _zz_decode_SRC2_CTRL;
  assign decode_RS1_USE = _zz_decode_IS_MUL[4];
  assign decode_MEMORY_ENABLE = _zz_decode_IS_MUL[3];
  assign decode_SRC1_CTRL = _zz_decode_SRC1_CTRL;
  assign decode_CSR_READ_OPCODE = (decode_INSTRUCTION[13 : 7] != 7'h20);
  assign decode_CSR_WRITE_OPCODE = (! (((decode_INSTRUCTION[14 : 13] == 2'b01) && (decode_INSTRUCTION[19 : 15] == 5'h0)) || ((decode_INSTRUCTION[14 : 13] == 2'b11) && (decode_INSTRUCTION[19 : 15] == 5'h0))));
  assign memory_FORMAL_PC_NEXT = execute_to_memory_FORMAL_PC_NEXT;
  assign execute_FORMAL_PC_NEXT = decode_to_execute_FORMAL_PC_NEXT;
  assign decode_FORMAL_PC_NEXT = (decode_PC + 32'h00000004);
  assign execute_DO_EBREAK = decode_to_execute_DO_EBREAK;
  assign decode_IS_EBREAK = _zz_decode_IS_MUL[26];
  assign execute_EX_RESULT = execute_AreaMul_unit_writeData;
  assign execute_REGFILE_WRITE_VALID = _zz_execute_REGFILE_WRITE_VALID[0];
  assign execute_SRC2_CTRL = _zz_execute_SRC2_CTRL;
  assign AreaPipeline_di = decode_INSTRUCTION;
  assign execute_BYPASSABLE_MEMORY_STAGE = _zz_execute_BYPASSABLE_MEMORY_STAGE[0];
  assign execute_IS_SLT = execute_AreaAlu_slt;
  assign execute_USE_LOGIC = ((execute_AreaAlu_dsp || execute_AreaAlu_bitOp) || execute_IS_CSR);
  assign memory_SIGN = memory_AreaDBus_sign;
  assign memory_FILL = (memory_MEMORY_ENABLE && (! memory_INSTRUCTION[13]));
  assign execute_BRANCH_CALC = {19'd0, AreaFetch_sum};
  assign execute_BRANCH_DO = ((execute_AreaBranch_rasPred ? (! execute_AreaBranch_rasCorrect) : ((((execute_BRANCH_CTRL == BranchCtrlEnum_JAL) && (! execute_INSTRUCTION[21])) || (((execute_BRANCH_CTRL == BranchCtrlEnum_B) && execute_INSTRUCTION[31]) && (! execute_INSTRUCTION[8]))) != execute_AreaBranch_taken)) || execute_AreaBranch_misaligned);
  assign execute_SRC_LESS = ((! addSubBit_31_COUT) ^ ((! execute_SRC_LESS_UNSIGNED) && (execute_AreaSrc_a[31] ^ execute_AreaSrc_b[31])));
  assign execute_LOGIC_DATA = execute_AreaAlu_logic;
  assign execute_SRC_ADD_SUB = execute_AreaSrc_sum;
  assign execute_RS2_USE = _zz_execute_RS2_USE[0];
  assign execute_RS1_USE = _zz_execute_RS1_USE[0];
  assign memory_BYPASSABLE_MEMORY_STAGE = _zz_memory_BYPASSABLE_MEMORY_STAGE[0];
  assign memory_REGFILE_WRITE_VALID = execute_to_memory_REGFILE_WRITE_VALID;
  assign decode_SRC_USE_SUB_LESS = _zz_decode_IS_MUL[2];
  assign decode_SRC_ADD_ZERO = _zz_decode_IS_MUL[20];
  assign execute_SRC_LESS_UNSIGNED = _zz_execute_SRC_LESS_UNSIGNED[0];
  assign execute_SRC_USE_SUB_LESS = _zz_execute_SRC_USE_SUB_LESS[0];
  assign execute_SRC2_FORCE_ZERO = _zz_execute_SRC2_FORCE_ZERO[0];
  assign execute_SRC1_CTRL = _zz_execute_SRC1_CTRL;
  assign execute_ALU_BITWISE_CTRL = _zz_execute_ALU_BITWISE_CTRL;
  assign execute_ALU_CTRL = _zz_execute_ALU_CTRL;
  assign execute_SHIFT_CTRL = _zz_execute_SHIFT_CTRL;
  assign execute_IS_MUL = _zz_execute_IS_MUL[0];
  assign execute_SRC2 = execute_AreaSrc_b;
  always @(*) begin
    _zz_1 = 1'b0;
    if(lastStageRegFileWrite_valid) begin
      _zz_1 = 1'b1;
    end
  end

  always @(*) begin
    _zz_csrData = execute_REGFILE_WRITE_DATA;
    if(when_CsrPlugin_l1587) begin
      _zz_csrData = AreaCsr_csrMapping_readDataSignal;
    end
  end

  assign execute_SRC1 = execute_AreaSrc_a;
  assign execute_CSR_READ_OPCODE = _zz_execute_CSR_READ_OPCODE[0];
  assign execute_CSR_WRITE_OPCODE = _zz_execute_CSR_WRITE_OPCODE[0];
  assign execute_IS_CSR = _zz_execute_IS_CSR_1[0];
  assign execute_ENV_CTRL = _zz_execute_ENV_CTRL;
  assign memory_ENV_CTRL = _zz_memory_ENV_CTRL;
  assign memory_SUBTYPE = execute_to_memory_SUBTYPE;
  assign memory_REGFILE_WRITE_DATA = execute_EX_RESULT;
  assign memory_MEMORY_ADDRESS_LOW = execute_EX_RESULT[1 : 0];
  assign memory_MEMORY_READ_DATA = dBus_rsp_data;
  assign memory_MEMORY_STORE = _zz_memory_MEMORY_STORE[0];
  assign memory_MEMORY_ENABLE = _zz_memory_MEMORY_ENABLE_1[0];
  assign execute_SRC_ADD = execute_AreaSrc_sum;
  assign execute_MEMORY_STORE = _zz_execute_MEMORY_STORE[0];
  assign execute_MEMORY_ENABLE = _zz_execute_MEMORY_ENABLE_1[0];
  assign execute_ALIGNEMENT_FAULT = 1'b0;
  assign execute_PC = decode_to_execute_PC;
  assign execute_BRANCH_CTRL = _zz_execute_BRANCH_CTRL;
  assign execute_INSTRUCTION = {AreaPipeline_saved,2'b11};
  assign decode_BRANCH_CTRL = _zz_decode_BRANCH_CTRL_1;
  assign decode_INSTRUCTION = AreaFetch_iBusRsp_output_payload_rsp_inst;
  always @(*) begin
    _zz_execute_to_memory_FORMAL_PC_NEXT = execute_FORMAL_PC_NEXT;
    if(AreaBranch_jumpInterface_valid) begin
      _zz_execute_to_memory_FORMAL_PC_NEXT = AreaBranch_jumpInterface_payload;
    end
  end

  always @(*) begin
    _zz_decode_to_execute_FORMAL_PC_NEXT = decode_FORMAL_PC_NEXT;
    if(AreaFetch_predictionJumpInterface_valid) begin
      _zz_decode_to_execute_FORMAL_PC_NEXT = AreaFetch_predictionJumpInterface_payload;
    end
  end

  assign decode_PC = AreaFetch_iBusRsp_output_payload_pc;
  assign memory_PC = execute_to_memory_PC;
  assign memory_INSTRUCTION = execute_to_memory_INSTRUCTION;
  assign decode_arbitration_haltItself = 1'b0;
  always @(*) begin
    decode_arbitration_haltByOther = 1'b0;
    if(AreaCsr_pipelineLiberator_active) begin
      decode_arbitration_haltByOther = 1'b1;
    end
    if(when_CsrPlugin_l1527) begin
      decode_arbitration_haltByOther = 1'b1;
    end
  end

  always @(*) begin
    decode_arbitration_removeIt = 1'b0;
    if(decode_arbitration_isFlushed) begin
      decode_arbitration_removeIt = 1'b1;
    end
  end

  assign decode_arbitration_flushIt = 1'b0;
  always @(*) begin
    decode_arbitration_flushNext = 1'b0;
    if(AreaFetch_predictionJumpInterface_valid) begin
      decode_arbitration_flushNext = 1'b1;
    end
  end

  always @(*) begin
    execute_arbitration_haltItself = 1'b0;
    if(when_DBusSimplePlugin_l435) begin
      execute_arbitration_haltItself = 1'b1;
    end
    if(when_CsrPlugin_l1591) begin
      if(execute_AreaCsr_blockedBySideEffects) begin
        execute_arbitration_haltItself = 1'b1;
      end
    end
  end

  always @(*) begin
    execute_arbitration_haltByOther = 1'b0;
    if(rawStall) begin
      execute_arbitration_haltByOther = 1'b1;
    end
    if(when_DebugPlugin_l308) begin
      execute_arbitration_haltByOther = 1'b1;
    end
  end

  always @(*) begin
    execute_arbitration_removeIt = 1'b0;
    if(execute_arbitration_isFlushed) begin
      execute_arbitration_removeIt = 1'b1;
    end
  end

  always @(*) begin
    execute_arbitration_flushIt = 1'b0;
    if(when_DebugPlugin_l308) begin
      if(when_DebugPlugin_l311) begin
        execute_arbitration_flushIt = 1'b1;
      end
    end
  end

  always @(*) begin
    execute_arbitration_flushNext = 1'b0;
    if(AreaBranch_jumpInterface_valid) begin
      execute_arbitration_flushNext = 1'b1;
    end
    if(when_DebugPlugin_l308) begin
      if(when_DebugPlugin_l311) begin
        execute_arbitration_flushNext = 1'b1;
      end
    end
  end

  always @(*) begin
    memory_arbitration_haltItself = 1'b0;
    if(when_DBusSimplePlugin_l490) begin
      memory_arbitration_haltItself = 1'b1;
    end
  end

  assign memory_arbitration_haltByOther = 1'b0;
  always @(*) begin
    memory_arbitration_removeIt = 1'b0;
    if(memory_arbitration_isFlushed) begin
      memory_arbitration_removeIt = 1'b1;
    end
  end

  assign memory_arbitration_flushIt = 1'b0;
  always @(*) begin
    memory_arbitration_flushNext = 1'b0;
    if(when_CsrPlugin_l1390) begin
      memory_arbitration_flushNext = 1'b1;
    end
    if(when_CsrPlugin_l1456) begin
      memory_arbitration_flushNext = 1'b1;
    end
  end

  assign lastStageInstruction = memory_INSTRUCTION;
  assign lastStagePc = memory_PC;
  assign lastStageIsValid = memory_arbitration_isValid;
  assign lastStageIsFiring = memory_arbitration_isFiring;
  always @(*) begin
    AreaFetch_fetcherHalt = 1'b0;
    if(when_CsrPlugin_l1390) begin
      AreaFetch_fetcherHalt = 1'b1;
    end
    if(when_CsrPlugin_l1456) begin
      AreaFetch_fetcherHalt = 1'b1;
    end
    if(when_DebugPlugin_l308) begin
      if(when_DebugPlugin_l311) begin
        AreaFetch_fetcherHalt = 1'b1;
      end
    end
    if(DebugPlugin_haltIt) begin
      AreaFetch_fetcherHalt = 1'b1;
    end
    if(when_DebugPlugin_l324) begin
      AreaFetch_fetcherHalt = 1'b1;
    end
  end

  assign AreaFetch_forceNoDecodeCond = 1'b0;
  always @(*) begin
    AreaFetch_incomingInstruction = 1'b0;
    if(AreaFetch_iBusRsp_stages_1_input_valid) begin
      AreaFetch_incomingInstruction = 1'b1;
    end
  end

  always @(*) begin
    AreaCsr_csrMapping_allowCsrSignal = 1'b0;
    if(when_CsrPlugin_l1702) begin
      AreaCsr_csrMapping_allowCsrSignal = 1'b1;
    end
    if(when_CsrPlugin_l1709) begin
      AreaCsr_csrMapping_allowCsrSignal = 1'b1;
    end
  end

  assign AreaCsr_csrMapping_doForceFailCsr = 1'b0;
  assign AreaCsr_csrMapping_readDataSignal = AreaCsr_csrMapping_readDataInit;
  assign AreaCsr_inWfi = 1'b0;
  always @(*) begin
    AreaCsr_thirdPartyWake = 1'b0;
    if(DebugPlugin_haltIt) begin
      AreaCsr_thirdPartyWake = 1'b1;
    end
  end

  always @(*) begin
    AreaCsr_jumpInterface_valid = 1'b0;
    if(when_CsrPlugin_l1390) begin
      AreaCsr_jumpInterface_valid = 1'b1;
    end
    if(when_CsrPlugin_l1456) begin
      AreaCsr_jumpInterface_valid = 1'b1;
    end
  end

  always @(*) begin
    AreaCsr_jumpInterface_payload = 32'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
    if(when_CsrPlugin_l1390) begin
      AreaCsr_jumpInterface_payload = {AreaCsr_xtvec_base,2'b00};
    end
    if(when_CsrPlugin_l1456) begin
      case(switch_CsrPlugin_l1460)
        2'b11 : begin
          AreaCsr_jumpInterface_payload = AreaCsr_mepc;
        end
        default : begin
        end
      endcase
    end
  end

  always @(*) begin
    AreaCsr_forceMachineWire = 1'b0;
    if(DebugPlugin_godmode) begin
      AreaCsr_forceMachineWire = 1'b1;
    end
  end

  always @(*) begin
    AreaCsr_allowInterrupts = 1'b1;
    if(when_DebugPlugin_l344) begin
      AreaCsr_allowInterrupts = 1'b0;
    end
  end

  always @(*) begin
    AreaCsr_allowException = 1'b1;
    if(DebugPlugin_godmode) begin
      AreaCsr_allowException = 1'b0;
    end
  end

  always @(*) begin
    AreaCsr_allowEbreakException = 1'b1;
    if(DebugPlugin_allowEBreak) begin
      AreaCsr_allowEbreakException = 1'b0;
    end
  end

  assign AreaCsr_xretAwayFromMachine = 1'b0;
  always @(*) begin
    AreaBranch_inDebugNoFetchFlag = 1'b0;
    if(DebugPlugin_godmode) begin
      AreaBranch_inDebugNoFetchFlag = 1'b1;
    end
  end

  assign DebugPlugin_injectionPort_ready = 1'b0;
  assign AreaFetch_externalFlush = (|{memory_arbitration_flushNext,{execute_arbitration_flushNext,decode_arbitration_flushNext}});
  assign AreaFetch_jump_pcLoad_valid = (|{AreaBranch_jumpInterface_valid,{AreaCsr_jumpInterface_valid,AreaFetch_predictionJumpInterface_valid}});
  assign _zz_AreaFetch_jump_pcLoad_payload = {AreaFetch_predictionJumpInterface_valid,{AreaBranch_jumpInterface_valid,AreaCsr_jumpInterface_valid}};
  assign _zz_AreaFetch_jump_pcLoad_payload_1 = (_zz_AreaFetch_jump_pcLoad_payload & (~ _zz__zz_AreaFetch_jump_pcLoad_payload_1));
  assign _zz_AreaFetch_jump_pcLoad_payload_2 = _zz_AreaFetch_jump_pcLoad_payload_1[1];
  assign _zz_AreaFetch_jump_pcLoad_payload_3 = _zz_AreaFetch_jump_pcLoad_payload_1[2];
  assign AreaFetch_jump_pcLoad_payload = _zz_AreaFetch_jump_pcLoad_payload_4;
  always @(*) begin
    AreaFetch_fetchPc_correction = 1'b0;
    if(AreaFetch_jump_pcLoad_valid) begin
      AreaFetch_fetchPc_correction = 1'b1;
    end
  end

  assign AreaFetch_fetchPc_output_fire = (AreaFetch_fetchPc_output_valid && AreaFetch_fetchPc_output_ready);
  assign AreaFetch_fetchPc_corrected = (AreaFetch_fetchPc_correction || AreaFetch_fetchPc_correctionReg);
  always @(*) begin
    AreaFetch_fetchPc_pcRegPropagate = 1'b0;
    if(AreaFetch_iBusRsp_stages_1_input_ready) begin
      AreaFetch_fetchPc_pcRegPropagate = 1'b1;
    end
  end

  assign when_Fetcher_l133 = (AreaFetch_fetchPc_correction || AreaFetch_fetchPc_pcRegPropagate);
  assign when_Fetcher_l133_1 = ((! AreaFetch_fetchPc_output_valid) && AreaFetch_fetchPc_output_ready);
  always @(*) begin
    AreaFetch_fetchPc_flushed = 1'b0;
    if(AreaFetch_jump_pcLoad_valid) begin
      AreaFetch_fetchPc_flushed = 1'b1;
    end
  end

  assign when_Fetcher_l160 = (AreaFetch_fetchPc_booted && ((AreaFetch_fetchPc_output_ready || AreaFetch_fetchPc_correction) || AreaFetch_fetchPc_pcRegPropagate));
  assign AreaFetch_fetchPc_output_valid = ((! AreaFetch_fetcherHalt) && AreaFetch_fetchPc_booted);
  assign AreaFetch_fetchPc_output_payload = AreaFetch_fetchPc_pc;
  assign AreaFetch_iBusRsp_redoFetch = 1'b0;
  assign AreaFetch_iBusRsp_stages_0_input_valid = AreaFetch_fetchPc_output_valid;
  assign AreaFetch_fetchPc_output_ready = AreaFetch_iBusRsp_stages_0_input_ready;
  assign AreaFetch_iBusRsp_stages_0_input_payload = AreaFetch_fetchPc_output_payload;
  always @(*) begin
    AreaFetch_iBusRsp_stages_0_halt = 1'b0;
    if(when_AreaFetch_l112) begin
      AreaFetch_iBusRsp_stages_0_halt = 1'b1;
    end
  end

  assign _zz_AreaFetch_iBusRsp_stages_0_input_ready = (! AreaFetch_iBusRsp_stages_0_halt);
  assign AreaFetch_iBusRsp_stages_0_input_haltWhen_valid = (AreaFetch_iBusRsp_stages_0_input_valid && _zz_AreaFetch_iBusRsp_stages_0_input_ready);
  assign AreaFetch_iBusRsp_stages_0_input_ready = (AreaFetch_iBusRsp_stages_0_input_haltWhen_ready && _zz_AreaFetch_iBusRsp_stages_0_input_ready);
  assign AreaFetch_iBusRsp_stages_0_input_haltWhen_payload = AreaFetch_iBusRsp_stages_0_input_payload;
  assign AreaFetch_iBusRsp_stages_0_output_valid = AreaFetch_iBusRsp_stages_0_input_haltWhen_valid;
  assign AreaFetch_iBusRsp_stages_0_input_haltWhen_ready = AreaFetch_iBusRsp_stages_0_output_ready;
  assign AreaFetch_iBusRsp_stages_0_output_payload = AreaFetch_iBusRsp_stages_0_input_haltWhen_payload;
  assign AreaFetch_iBusRsp_stages_1_halt = 1'b0;
  assign _zz_AreaFetch_iBusRsp_stages_1_input_ready = (! AreaFetch_iBusRsp_stages_1_halt);
  assign AreaFetch_iBusRsp_stages_1_input_haltWhen_valid = (AreaFetch_iBusRsp_stages_1_input_valid && _zz_AreaFetch_iBusRsp_stages_1_input_ready);
  assign AreaFetch_iBusRsp_stages_1_input_ready = (AreaFetch_iBusRsp_stages_1_input_haltWhen_ready && _zz_AreaFetch_iBusRsp_stages_1_input_ready);
  assign AreaFetch_iBusRsp_stages_1_input_haltWhen_payload = AreaFetch_iBusRsp_stages_1_input_payload;
  assign AreaFetch_iBusRsp_stages_1_output_valid = AreaFetch_iBusRsp_stages_1_input_haltWhen_valid;
  assign AreaFetch_iBusRsp_stages_1_input_haltWhen_ready = AreaFetch_iBusRsp_stages_1_output_ready;
  assign AreaFetch_iBusRsp_stages_1_output_payload = AreaFetch_iBusRsp_stages_1_input_haltWhen_payload;
  assign AreaFetch_iBusRsp_flush = ((decode_arbitration_removeIt || (decode_arbitration_flushNext && (! decode_arbitration_isStuck))) || AreaFetch_iBusRsp_redoFetch);
  assign AreaFetch_iBusRsp_stages_0_output_toEvent_valid = AreaFetch_iBusRsp_stages_0_output_valid;
  assign AreaFetch_iBusRsp_stages_0_output_ready = AreaFetch_iBusRsp_stages_0_output_toEvent_ready;
  assign AreaFetch_iBusRsp_stages_0_output_toEvent_ready = ((1'b0 && (! AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_valid)) || AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_ready);
  assign AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_valid = _zz_AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_valid;
  assign AreaFetch_iBusRsp_stages_1_input_valid = AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_valid;
  assign AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_ready = AreaFetch_iBusRsp_stages_1_input_ready;
  assign AreaFetch_iBusRsp_stages_1_input_payload = AreaFetch_fetchPc_pcReg;
  always @(*) begin
    AreaFetch_iBusRsp_readyForError = 1'b1;
    if(when_Fetcher_l322) begin
      AreaFetch_iBusRsp_readyForError = 1'b0;
    end
  end

  assign when_Fetcher_l322 = (! AreaFetch_pcValids_0);
  assign when_Fetcher_l331 = (! (! AreaFetch_iBusRsp_stages_1_input_ready));
  assign when_Fetcher_l331_1 = (! execute_arbitration_isStuck);
  assign when_Fetcher_l331_2 = (! memory_arbitration_isStuck);
  assign AreaFetch_pcValids_0 = AreaFetch_injector_nextPcCalc_valids_0;
  assign AreaFetch_pcValids_1 = AreaFetch_injector_nextPcCalc_valids_1;
  assign AreaFetch_pcValids_2 = AreaFetch_injector_nextPcCalc_valids_2;
  assign AreaFetch_iBusRsp_output_ready = (! decode_arbitration_isStuck);
  always @(*) begin
    decode_arbitration_isValid = AreaFetch_iBusRsp_output_valid;
    if(AreaFetch_forceNoDecodeCond) begin
      decode_arbitration_isValid = 1'b0;
    end
  end

  assign when_AreaFetch_l112 = (AreaFetch_iBusRsp_stages_0_input_valid && ((! AreaFetch_iBusRsp_stages_0_output_ready) || (! iBus_cmd_ready)));
  assign iBus_cmd_valid = (AreaFetch_iBusRsp_stages_0_input_valid && AreaFetch_iBusRsp_stages_0_output_ready);
  assign iBus_cmd_payload_pc = AreaFetch_iBusRsp_stages_0_input_payload;
  assign AreaFetch_iBusRsp_stages_1_output_ready = AreaFetch_iBusRsp_output_ready;
  assign AreaFetch_iBusRsp_output_valid = AreaFetch_iBusRsp_stages_1_output_valid;
  assign AreaFetch_iBusRsp_output_payload_pc = AreaFetch_iBusRsp_stages_1_output_payload;
  assign AreaFetch_iBusRsp_output_payload_rsp_inst = iBus_rsp_payload_inst;
  assign AreaFetch_iBusRsp_output_payload_rsp_error = 1'b0;
  assign AreaFetch_iBusRsp_output_payload_isRvc = 1'b0;
  assign AreaFetch_decodePrediction_cmd_hadBranch = ((((decode_BRANCH_CTRL == BranchCtrlEnum_JAL) && (! decode_INSTRUCTION[21])) || (((decode_BRANCH_CTRL == BranchCtrlEnum_B) && decode_INSTRUCTION[31]) && (! decode_INSTRUCTION[8]))) || _zz_AreaFetch_decodePrediction_cmd_hadBranch);
  assign AreaFetch_firePrediction = (decode_arbitration_isFiring && AreaFetch_decodePrediction_cmd_hadBranch);
  assign AreaFetch_predictionJumpInterface_valid = AreaFetch_firePrediction;
  assign AreaFetch_predict = (decode_arbitration_isValid && AreaFetch_decodePrediction_cmd_hadBranch);
  assign AreaFetch_jal = (decode_BRANCH_CTRL == BranchCtrlEnum_JAL);
  assign AreaFetch_rasOrTrap = (AreaCsr_jumpInterface_valid ? {AreaCsr_jumpInterface_payload[12 : 2],2'b00} : _zz_AreaFetch_rasOrTrap);
  assign _zz_AreaFetch_delta = _zz__zz_AreaFetch_delta[19];
  always @(*) begin
    _zz_AreaFetch_delta_1[10] = _zz_AreaFetch_delta;
    _zz_AreaFetch_delta_1[9] = _zz_AreaFetch_delta;
    _zz_AreaFetch_delta_1[8] = _zz_AreaFetch_delta;
    _zz_AreaFetch_delta_1[7] = _zz_AreaFetch_delta;
    _zz_AreaFetch_delta_1[6] = _zz_AreaFetch_delta;
    _zz_AreaFetch_delta_1[5] = _zz_AreaFetch_delta;
    _zz_AreaFetch_delta_1[4] = _zz_AreaFetch_delta;
    _zz_AreaFetch_delta_1[3] = _zz_AreaFetch_delta;
    _zz_AreaFetch_delta_1[2] = _zz_AreaFetch_delta;
    _zz_AreaFetch_delta_1[1] = _zz_AreaFetch_delta;
    _zz_AreaFetch_delta_1[0] = _zz_AreaFetch_delta;
  end

  assign _zz_AreaFetch_delta_2 = _zz__zz_AreaFetch_delta_2[11];
  always @(*) begin
    _zz_AreaFetch_delta_3[18] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[17] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[16] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[15] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[14] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[13] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[12] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[11] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[10] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[9] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[8] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[7] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[6] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[5] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[4] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[3] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[2] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[1] = _zz_AreaFetch_delta_2;
    _zz_AreaFetch_delta_3[0] = _zz_AreaFetch_delta_2;
  end

  assign AreaFetch_delta = ((((AreaFetch_predict && (! _zz_AreaFetch_decodePrediction_cmd_hadBranch)) && (! AreaCsr_jumpInterface_valid)) ? (AreaFetch_jal ? {{_zz_AreaFetch_delta_1,{{_zz_AreaFetch_delta_4,_zz_AreaFetch_delta_5},decode_INSTRUCTION[30 : 21]}},1'b0} : {{_zz_AreaFetch_delta_3,{{_zz_AreaFetch_delta_6,_zz_AreaFetch_delta_7},decode_INSTRUCTION[11 : 8]}},1'b0}) : 32'h0) | _zz_AreaFetch_delta_8);
  assign AreaFetch_indirect = (execute_BRANCH_CTRL == BranchCtrlEnum_JALR);
  always @(*) begin
    AreaFetch_targetBase[0] = (AreaFetch_indirect ? execute_RS1[0] : execute_PC[0]);
    AreaFetch_targetBase[1] = (AreaFetch_indirect ? execute_RS1[1] : execute_PC[1]);
    AreaFetch_targetBase[2] = (AreaFetch_indirect ? execute_RS1[2] : execute_PC[2]);
    AreaFetch_targetBase[3] = gowinLut_F;
    AreaFetch_targetBase[4] = gowinLut_1_F;
    AreaFetch_targetBase[5] = gowinLut_2_F;
    AreaFetch_targetBase[6] = gowinLut_3_F;
    AreaFetch_targetBase[7] = gowinLut_4_F;
    AreaFetch_targetBase[8] = gowinLut_5_F;
    AreaFetch_targetBase[9] = gowinLut_6_F;
    AreaFetch_targetBase[10] = gowinLut_7_F;
    AreaFetch_targetBase[11] = gowinLut_8_F;
    AreaFetch_targetBase[12] = gowinLut_9_F;
    AreaFetch_targetBase[13] = (AreaFetch_indirect ? execute_RS1[13] : execute_PC[13]);
    AreaFetch_targetBase[14] = (AreaFetch_indirect ? execute_RS1[14] : execute_PC[14]);
    AreaFetch_targetBase[15] = (AreaFetch_indirect ? execute_RS1[15] : execute_PC[15]);
    AreaFetch_targetBase[16] = (AreaFetch_indirect ? execute_RS1[16] : execute_PC[16]);
    AreaFetch_targetBase[17] = (AreaFetch_indirect ? execute_RS1[17] : execute_PC[17]);
    AreaFetch_targetBase[18] = (AreaFetch_indirect ? execute_RS1[18] : execute_PC[18]);
    AreaFetch_targetBase[19] = (AreaFetch_indirect ? execute_RS1[19] : execute_PC[19]);
    AreaFetch_targetBase[20] = (AreaFetch_indirect ? execute_RS1[20] : execute_PC[20]);
    AreaFetch_targetBase[21] = (AreaFetch_indirect ? execute_RS1[21] : execute_PC[21]);
    AreaFetch_targetBase[22] = (AreaFetch_indirect ? execute_RS1[22] : execute_PC[22]);
    AreaFetch_targetBase[23] = (AreaFetch_indirect ? execute_RS1[23] : execute_PC[23]);
    AreaFetch_targetBase[24] = (AreaFetch_indirect ? execute_RS1[24] : execute_PC[24]);
    AreaFetch_targetBase[25] = (AreaFetch_indirect ? execute_RS1[25] : execute_PC[25]);
    AreaFetch_targetBase[26] = (AreaFetch_indirect ? execute_RS1[26] : execute_PC[26]);
    AreaFetch_targetBase[27] = (AreaFetch_indirect ? execute_RS1[27] : execute_PC[27]);
    AreaFetch_targetBase[28] = (AreaFetch_indirect ? execute_RS1[28] : execute_PC[28]);
    AreaFetch_targetBase[29] = (AreaFetch_indirect ? execute_RS1[29] : execute_PC[29]);
    AreaFetch_targetBase[30] = (AreaFetch_indirect ? execute_RS1[30] : execute_PC[30]);
    AreaFetch_targetBase[31] = (AreaFetch_indirect ? execute_RS1[31] : execute_PC[31]);
  end

  assign gowinLut_I0 = execute_PC[3];
  assign gowinLut_I1 = execute_RS1[3];
  assign gowinLut_1_I0 = execute_PC[4];
  assign gowinLut_1_I1 = execute_RS1[4];
  assign gowinLut_2_I0 = execute_PC[5];
  assign gowinLut_2_I1 = execute_RS1[5];
  assign gowinLut_3_I0 = execute_PC[6];
  assign gowinLut_3_I1 = execute_RS1[6];
  assign gowinLut_4_I0 = execute_PC[7];
  assign gowinLut_4_I1 = execute_RS1[7];
  assign gowinLut_5_I0 = execute_PC[8];
  assign gowinLut_5_I1 = execute_RS1[8];
  assign gowinLut_6_I0 = execute_PC[9];
  assign gowinLut_6_I1 = execute_RS1[9];
  assign gowinLut_7_I0 = execute_PC[10];
  assign gowinLut_7_I1 = execute_RS1[10];
  assign gowinLut_8_I0 = execute_PC[11];
  assign gowinLut_8_I1 = execute_RS1[11];
  assign gowinLut_9_I0 = execute_PC[12];
  assign gowinLut_9_I1 = execute_RS1[12];
  assign _zz_AreaFetch_offset = (! (((execute_BRANCH_CTRL == BranchCtrlEnum_JAL) && (! execute_INSTRUCTION[21])) || (((execute_BRANCH_CTRL == BranchCtrlEnum_B) && execute_INSTRUCTION[31]) && (! execute_INSTRUCTION[8]))));
  assign _zz_AreaFetch_offset_1 = (execute_BRANCH_CTRL == BranchCtrlEnum_JAL);
  assign _zz_AreaFetch_offset_2 = execute_INSTRUCTION[31];
  always @(*) begin
    _zz_AreaFetch_offset_3[19] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[18] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[17] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[16] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[15] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[14] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[13] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[12] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[11] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[10] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[9] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[8] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[7] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[6] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[5] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[4] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[3] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[2] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[1] = _zz_AreaFetch_offset_2;
    _zz_AreaFetch_offset_3[0] = _zz_AreaFetch_offset_2;
  end

  assign _zz_AreaFetch_offset_4 = _zz__zz_AreaFetch_offset_4[19];
  always @(*) begin
    _zz_AreaFetch_offset_5[10] = _zz_AreaFetch_offset_4;
    _zz_AreaFetch_offset_5[9] = _zz_AreaFetch_offset_4;
    _zz_AreaFetch_offset_5[8] = _zz_AreaFetch_offset_4;
    _zz_AreaFetch_offset_5[7] = _zz_AreaFetch_offset_4;
    _zz_AreaFetch_offset_5[6] = _zz_AreaFetch_offset_4;
    _zz_AreaFetch_offset_5[5] = _zz_AreaFetch_offset_4;
    _zz_AreaFetch_offset_5[4] = _zz_AreaFetch_offset_4;
    _zz_AreaFetch_offset_5[3] = _zz_AreaFetch_offset_4;
    _zz_AreaFetch_offset_5[2] = _zz_AreaFetch_offset_4;
    _zz_AreaFetch_offset_5[1] = _zz_AreaFetch_offset_4;
    _zz_AreaFetch_offset_5[0] = _zz_AreaFetch_offset_4;
  end

  assign _zz_AreaFetch_offset_6 = _zz__zz_AreaFetch_offset_6[11];
  always @(*) begin
    _zz_AreaFetch_offset_7[18] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[17] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[16] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[15] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[14] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[13] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[12] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[11] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[10] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[9] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[8] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[7] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[6] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[5] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[4] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[3] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[2] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[1] = _zz_AreaFetch_offset_6;
    _zz_AreaFetch_offset_7[0] = _zz_AreaFetch_offset_6;
  end

  assign AreaFetch_offset = {{{(_zz_AreaFetch_offset ? _zz_AreaFetch_offset_8[31 : 11] : 21'h0),(_zz_AreaFetch_offset ? execute_INSTRUCTION[30 : 25] : 6'h0)},(_zz_AreaFetch_offset ? ((AreaFetch_indirect || _zz_AreaFetch_offset_1) ? execute_INSTRUCTION[24 : 21] : execute_INSTRUCTION[11 : 8]) : 4'b0010)},(AreaFetch_indirect && execute_INSTRUCTION[20])};
  assign AreaFetch_redirect = (AreaBranch_jumpInterface_valid && (! AreaCsr_jumpInterface_valid));
  assign AreaFetch_useSavedPc = ((AreaFetch_predict && _zz_AreaFetch_decodePrediction_cmd_hadBranch) || AreaCsr_jumpInterface_valid);
  always @(*) begin
    AreaFetch_predictedBase[0] = (AreaFetch_useSavedPc ? AreaFetch_rasOrTrap[0] : decode_PC[0]);
    AreaFetch_predictedBase[1] = (AreaFetch_useSavedPc ? AreaFetch_rasOrTrap[1] : decode_PC[1]);
    AreaFetch_predictedBase[2] = (AreaFetch_useSavedPc ? AreaFetch_rasOrTrap[2] : decode_PC[2]);
    AreaFetch_predictedBase[3] = gowinLut_10_F;
    AreaFetch_predictedBase[4] = gowinLut_11_F;
    AreaFetch_predictedBase[5] = gowinLut_12_F;
    AreaFetch_predictedBase[6] = gowinLut_13_F;
    AreaFetch_predictedBase[7] = gowinLut_14_F;
    AreaFetch_predictedBase[8] = gowinLut_15_F;
    AreaFetch_predictedBase[9] = gowinLut_16_F;
    AreaFetch_predictedBase[10] = gowinLut_17_F;
    AreaFetch_predictedBase[11] = gowinLut_18_F;
    AreaFetch_predictedBase[12] = gowinLut_19_F;
  end

  assign gowinLut_10_I0 = decode_PC[3];
  assign gowinLut_10_I1 = AreaFetch_rasOrTrap[3];
  assign gowinLut_11_I0 = decode_PC[4];
  assign gowinLut_11_I1 = AreaFetch_rasOrTrap[4];
  assign gowinLut_12_I0 = decode_PC[5];
  assign gowinLut_12_I1 = AreaFetch_rasOrTrap[5];
  assign gowinLut_13_I0 = decode_PC[6];
  assign gowinLut_13_I1 = AreaFetch_rasOrTrap[6];
  assign gowinLut_14_I0 = decode_PC[7];
  assign gowinLut_14_I1 = AreaFetch_rasOrTrap[7];
  assign gowinLut_15_I0 = decode_PC[8];
  assign gowinLut_15_I1 = AreaFetch_rasOrTrap[8];
  assign gowinLut_16_I0 = decode_PC[9];
  assign gowinLut_16_I1 = AreaFetch_rasOrTrap[9];
  assign gowinLut_17_I0 = decode_PC[10];
  assign gowinLut_17_I1 = AreaFetch_rasOrTrap[10];
  assign gowinLut_18_I0 = decode_PC[11];
  assign gowinLut_18_I1 = AreaFetch_rasOrTrap[11];
  assign gowinLut_19_I0 = decode_PC[12];
  assign gowinLut_19_I1 = AreaFetch_rasOrTrap[12];
  assign _zz_I0_2 = ({1'b0,AreaFetch_predictedBase[2 : 0]} + {1'b0,AreaFetch_delta[2 : 0]});
  assign gowinLut_20_I0 = AreaFetch_targetBase[0];
  assign gowinLut_20_I1 = AreaFetch_targetBase[1];
  assign gowinLut_20_I2 = AreaFetch_offset[0];
  assign gowinLut_20_I3 = AreaFetch_offset[1];
  always @(*) begin
    _zz_I1[1 : 0] = 2'b00;
    _zz_I1[2] = gowinLut_21_F;
    _zz_I1[3] = gowinLut_22_F;
  end

  assign gowinLut_21_I0 = AreaFetch_targetBase[2];
  assign gowinLut_21_I1 = AreaFetch_offset[2];
  assign gowinLut_22_I0 = AreaFetch_targetBase[2];
  assign gowinLut_22_I1 = AreaFetch_offset[2];
  always @(*) begin
    _zz_AreaFetch_sum[1 : 0] = 2'b00;
    _zz_AreaFetch_sum[2] = gowinLut_23_F;
    _zz_AreaFetch_sum[3] = gowinLut_24_F;
  end

  assign gowinLut_23_I0 = _zz_I0_2[2];
  assign gowinLut_23_I1 = _zz_I1[2];
  assign gowinLut_24_I0 = _zz_I0_2[3];
  assign gowinLut_24_I1 = _zz_I1[3];
  assign wideMux_I0 = AreaFetch_predictedBase[3];
  assign wideMux_I1 = AreaFetch_targetBase[3];
  always @(*) begin
    _zz_AreaFetch_sum_1[0] = wideMux_O;
    _zz_AreaFetch_sum_1[1] = wideMux_1_O;
    _zz_AreaFetch_sum_1[2] = wideMux_2_O;
    _zz_AreaFetch_sum_1[3] = wideMux_3_O;
    _zz_AreaFetch_sum_1[4] = wideMux_4_O;
    _zz_AreaFetch_sum_1[5] = wideMux_5_O;
    _zz_AreaFetch_sum_1[6] = wideMux_6_O;
    _zz_AreaFetch_sum_1[7] = wideMux_7_O;
    _zz_AreaFetch_sum_1[8] = wideMux_8_O;
    _zz_AreaFetch_sum_1[9] = wideMux_9_O;
  end

  assign wideMux_1_I0 = AreaFetch_predictedBase[4];
  assign wideMux_1_I1 = AreaFetch_targetBase[4];
  assign wideMux_2_I0 = AreaFetch_predictedBase[5];
  assign wideMux_2_I1 = AreaFetch_targetBase[5];
  assign wideMux_3_I0 = AreaFetch_predictedBase[6];
  assign wideMux_3_I1 = AreaFetch_targetBase[6];
  assign wideMux_4_I0 = AreaFetch_predictedBase[7];
  assign wideMux_4_I1 = AreaFetch_targetBase[7];
  assign wideMux_5_I0 = AreaFetch_predictedBase[8];
  assign wideMux_5_I1 = AreaFetch_targetBase[8];
  assign wideMux_6_I0 = AreaFetch_predictedBase[9];
  assign wideMux_6_I1 = AreaFetch_targetBase[9];
  assign wideMux_7_I0 = AreaFetch_predictedBase[10];
  assign wideMux_7_I1 = AreaFetch_targetBase[10];
  assign wideMux_8_I0 = AreaFetch_predictedBase[11];
  assign wideMux_8_I1 = AreaFetch_targetBase[11];
  assign wideMux_9_I0 = AreaFetch_predictedBase[12];
  assign wideMux_9_I1 = AreaFetch_targetBase[12];
  assign wideMux_10_I0 = AreaFetch_delta[3];
  assign wideMux_10_I1 = AreaFetch_offset[3];
  always @(*) begin
    _zz_AreaFetch_sum_2[0] = wideMux_10_O;
    _zz_AreaFetch_sum_2[1] = wideMux_11_O;
    _zz_AreaFetch_sum_2[2] = (AreaFetch_redirect ? AreaFetch_offset[5] : AreaFetch_delta[5]);
    _zz_AreaFetch_sum_2[3] = (AreaFetch_redirect ? AreaFetch_offset[6] : AreaFetch_delta[6]);
    _zz_AreaFetch_sum_2[4] = (AreaFetch_redirect ? AreaFetch_offset[7] : AreaFetch_delta[7]);
    _zz_AreaFetch_sum_2[5] = (AreaFetch_redirect ? AreaFetch_offset[8] : AreaFetch_delta[8]);
    _zz_AreaFetch_sum_2[6] = (AreaFetch_redirect ? AreaFetch_offset[9] : AreaFetch_delta[9]);
    _zz_AreaFetch_sum_2[7] = (AreaFetch_redirect ? AreaFetch_offset[10] : AreaFetch_delta[10]);
    _zz_AreaFetch_sum_2[8] = wideMux_12_O;
    _zz_AreaFetch_sum_2[9] = wideMux_13_O;
  end

  assign wideMux_11_I0 = AreaFetch_delta[4];
  assign wideMux_11_I1 = AreaFetch_offset[4];
  assign wideMux_12_I0 = AreaFetch_delta[11];
  assign wideMux_12_I1 = AreaFetch_offset[11];
  assign wideMux_13_I0 = AreaFetch_delta[12];
  assign wideMux_13_I1 = AreaFetch_offset[12];
  assign AreaFetch_sum = {_zz_AreaFetch_sum_3[10 : 1],_zz_AreaFetch_sum[2 : 0]};
  assign AreaFetch_predictionJumpInterface_payload = {19'd0, AreaFetch_sum};
  assign AreaFetch_fetchPc_pc = {19'd0, AreaFetch_sum};
  assign _zz_dBus_cmd_valid = 1'b0;
  always @(*) begin
    execute_AreaDBus_skipCmd = 1'b0;
    if(execute_ALIGNEMENT_FAULT) begin
      execute_AreaDBus_skipCmd = 1'b1;
    end
  end

  assign dBus_cmd_valid = (((((execute_arbitration_isValid && execute_MEMORY_ENABLE) && (! execute_arbitration_isStuckByOthers)) && (! execute_arbitration_isFlushed)) && (! execute_AreaDBus_skipCmd)) && (! _zz_dBus_cmd_valid));
  assign dBus_cmd_payload_wr = execute_MEMORY_STORE;
  assign dBus_cmd_payload_size = execute_INSTRUCTION[13 : 12];
  assign when_DBusSimplePlugin_l435 = ((((execute_arbitration_isValid && execute_MEMORY_ENABLE) && (! dBus_cmd_ready)) && (! execute_AreaDBus_skipCmd)) && (! _zz_dBus_cmd_valid));
  always @(*) begin
    case(dBus_cmd_payload_size)
      2'b00 : begin
        _zz_execute_AreaDBus_formalMask = 4'b0001;
      end
      2'b01 : begin
        _zz_execute_AreaDBus_formalMask = 4'b0011;
      end
      default : begin
        _zz_execute_AreaDBus_formalMask = 4'b1111;
      end
    endcase
  end

  assign execute_AreaDBus_formalMask = (_zz_execute_AreaDBus_formalMask <<< dBus_cmd_payload_address[1 : 0]);
  assign dBus_cmd_payload_mask = execute_AreaDBus_formalMask;
  assign dBus_cmd_payload_address = execute_SRC_ADD;
  assign when_DBusSimplePlugin_l490 = (((memory_arbitration_isValid && memory_MEMORY_ENABLE) && (! memory_MEMORY_STORE)) && ((! dBus_rsp_ready) || 1'b0));
  always @(*) begin
    memory_AreaDBus_rspShifted = memory_MEMORY_READ_DATA;
    case(memory_MEMORY_ADDRESS_LOW)
      2'b01 : begin
        memory_AreaDBus_rspShifted[7 : 0] = memory_MEMORY_READ_DATA[15 : 8];
      end
      2'b10 : begin
        memory_AreaDBus_rspShifted[15 : 0] = memory_MEMORY_READ_DATA[31 : 16];
      end
      2'b11 : begin
        memory_AreaDBus_rspShifted[7 : 0] = memory_MEMORY_READ_DATA[31 : 24];
      end
      default : begin
      end
    endcase
  end

  assign switch_Misc_l245 = memory_INSTRUCTION[13 : 12];
  assign _zz_memory_AreaDBus_rspFormated = (memory_AreaDBus_rspShifted[7] && (! memory_INSTRUCTION[14]));
  always @(*) begin
    _zz_memory_AreaDBus_rspFormated_1[31] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[30] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[29] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[28] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[27] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[26] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[25] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[24] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[23] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[22] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[21] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[20] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[19] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[18] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[17] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[16] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[15] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[14] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[13] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[12] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[11] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[10] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[9] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[8] = _zz_memory_AreaDBus_rspFormated;
    _zz_memory_AreaDBus_rspFormated_1[7 : 0] = memory_AreaDBus_rspShifted[7 : 0];
  end

  assign _zz_memory_AreaDBus_rspFormated_2 = (memory_AreaDBus_rspShifted[15] && (! memory_INSTRUCTION[14]));
  always @(*) begin
    _zz_memory_AreaDBus_rspFormated_3[31] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[30] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[29] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[28] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[27] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[26] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[25] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[24] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[23] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[22] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[21] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[20] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[19] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[18] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[17] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[16] = _zz_memory_AreaDBus_rspFormated_2;
    _zz_memory_AreaDBus_rspFormated_3[15 : 0] = memory_AreaDBus_rspShifted[15 : 0];
  end

  always @(*) begin
    case(switch_Misc_l245)
      2'b00 : begin
        memory_AreaDBus_rspFormated = _zz_memory_AreaDBus_rspFormated_1;
      end
      2'b01 : begin
        memory_AreaDBus_rspFormated = _zz_memory_AreaDBus_rspFormated_3;
      end
      default : begin
        memory_AreaDBus_rspFormated = memory_AreaDBus_rspShifted;
      end
    endcase
  end

  assign _zz_dBus_cmd_payload_data = {((dBus_cmd_payload_size == 2'b00) ? execute_RS2[7 : 0] : execute_RS2[15 : 8]),execute_RS2[7 : 0]};
  assign dBus_cmd_payload_data = {(dBus_cmd_payload_size[1] ? execute_RS2[31 : 16] : _zz_dBus_cmd_payload_data),_zz_dBus_cmd_payload_data};
  assign memory_AreaDBus_loadLo = (memory_MEMORY_ADDRESS_LOW[0] ? memory_MEMORY_READ_DATA[15 : 8] : memory_MEMORY_READ_DATA[7 : 0]);
  assign memory_AreaDBus_loadHi = (memory_MEMORY_ADDRESS_LOW[0] ? memory_MEMORY_READ_DATA[31 : 24] : memory_MEMORY_READ_DATA[23 : 16]);
  assign wideMux_14_I0 = memory_AreaDBus_loadLo[0];
  assign wideMux_14_I1 = memory_AreaDBus_loadHi[0];
  assign wideMux_14_S0 = memory_MEMORY_ADDRESS_LOW[1];
  always @(*) begin
    memory_AreaDBus_byte[0] = wideMux_14_O;
    memory_AreaDBus_byte[1] = wideMux_15_O;
    memory_AreaDBus_byte[2] = wideMux_16_O;
    memory_AreaDBus_byte[3] = wideMux_17_O;
    memory_AreaDBus_byte[4] = wideMux_18_O;
    memory_AreaDBus_byte[5] = wideMux_19_O;
    memory_AreaDBus_byte[6] = wideMux_20_O;
    memory_AreaDBus_byte[7] = wideMux_21_O;
  end

  assign wideMux_15_I0 = memory_AreaDBus_loadLo[1];
  assign wideMux_15_I1 = memory_AreaDBus_loadHi[1];
  assign wideMux_15_S0 = memory_MEMORY_ADDRESS_LOW[1];
  assign wideMux_16_I0 = memory_AreaDBus_loadLo[2];
  assign wideMux_16_I1 = memory_AreaDBus_loadHi[2];
  assign wideMux_16_S0 = memory_MEMORY_ADDRESS_LOW[1];
  assign wideMux_17_I0 = memory_AreaDBus_loadLo[3];
  assign wideMux_17_I1 = memory_AreaDBus_loadHi[3];
  assign wideMux_17_S0 = memory_MEMORY_ADDRESS_LOW[1];
  assign wideMux_18_I0 = memory_AreaDBus_loadLo[4];
  assign wideMux_18_I1 = memory_AreaDBus_loadHi[4];
  assign wideMux_18_S0 = memory_MEMORY_ADDRESS_LOW[1];
  assign wideMux_19_I0 = memory_AreaDBus_loadLo[5];
  assign wideMux_19_I1 = memory_AreaDBus_loadHi[5];
  assign wideMux_19_S0 = memory_MEMORY_ADDRESS_LOW[1];
  assign wideMux_20_I0 = memory_AreaDBus_loadLo[6];
  assign wideMux_20_I1 = memory_AreaDBus_loadHi[6];
  assign wideMux_20_S0 = memory_MEMORY_ADDRESS_LOW[1];
  assign wideMux_21_I0 = memory_AreaDBus_loadLo[7];
  assign wideMux_21_I1 = memory_AreaDBus_loadHi[7];
  assign wideMux_21_S0 = memory_MEMORY_ADDRESS_LOW[1];
  assign memory_AreaDBus_upper = ((memory_MEMORY_ADDRESS_LOW == 2'b10) ? memory_MEMORY_READ_DATA[31 : 24] : memory_MEMORY_READ_DATA[15 : 8]);
  assign memory_AreaDBus_lb = (memory_INSTRUCTION[13 : 12] == 2'b00);
  assign memory_AreaDBus_odd = (memory_MEMORY_ADDRESS_LOW[0] || (! memory_AreaDBus_lb));
  assign gowinLut_25_I0 = memory_MEMORY_READ_DATA[7];
  assign gowinLut_25_I1 = memory_MEMORY_READ_DATA[15];
  assign gowinLut_25_I3 = ((! memory_INSTRUCTION[14]) && (! memory_MEMORY_ADDRESS_LOW[1]));
  assign gowinLut_26_I0 = memory_MEMORY_READ_DATA[23];
  assign gowinLut_26_I1 = memory_MEMORY_READ_DATA[31];
  assign gowinLut_26_I3 = ((! memory_INSTRUCTION[14]) && memory_MEMORY_ADDRESS_LOW[1]);
  assign memory_AreaDBus_sign = (gowinLut_25_F || gowinLut_26_F);
  assign memory_AreaDBus_takeUpper = (memory_MEMORY_ENABLE && (! memory_AreaDBus_lb));
  assign memory_AreaDBus_takeWord = (memory_MEMORY_ENABLE && memory_INSTRUCTION[13]);
  assign wideMux_22_I0 = memory_REGFILE_WRITE_DATA[0];
  assign wideMux_22_I1 = memory_AreaDBus_byte[0];
  always @(*) begin
    memory_AreaDBus_writeData[0] = wideMux_22_O;
    memory_AreaDBus_writeData[1] = wideMux_23_O;
    memory_AreaDBus_writeData[2] = wideMux_24_O;
    memory_AreaDBus_writeData[3] = wideMux_25_O;
    memory_AreaDBus_writeData[4] = wideMux_26_O;
    memory_AreaDBus_writeData[5] = wideMux_27_O;
    memory_AreaDBus_writeData[6] = wideMux_28_O;
    memory_AreaDBus_writeData[7] = wideMux_29_O;
    memory_AreaDBus_writeData[8] = wideMux_30_O;
    memory_AreaDBus_writeData[9] = wideMux_31_O;
    memory_AreaDBus_writeData[10] = wideMux_32_O;
    memory_AreaDBus_writeData[11] = wideMux_33_O;
    memory_AreaDBus_writeData[12] = wideMux_34_O;
    memory_AreaDBus_writeData[13] = wideMux_35_O;
    memory_AreaDBus_writeData[14] = wideMux_36_O;
    memory_AreaDBus_writeData[15] = wideMux_37_O;
    memory_AreaDBus_writeData[16] = wideMux_38_O;
    memory_AreaDBus_writeData[17] = wideMux_39_O;
    memory_AreaDBus_writeData[18] = wideMux_40_O;
    memory_AreaDBus_writeData[19] = wideMux_41_O;
    memory_AreaDBus_writeData[20] = wideMux_42_O;
    memory_AreaDBus_writeData[21] = wideMux_43_O;
    memory_AreaDBus_writeData[22] = wideMux_44_O;
    memory_AreaDBus_writeData[23] = wideMux_45_O;
    memory_AreaDBus_writeData[24] = wideMux_46_O;
    memory_AreaDBus_writeData[25] = wideMux_47_O;
    memory_AreaDBus_writeData[26] = wideMux_48_O;
    memory_AreaDBus_writeData[27] = wideMux_49_O;
    memory_AreaDBus_writeData[28] = wideMux_50_O;
    memory_AreaDBus_writeData[29] = wideMux_51_O;
    memory_AreaDBus_writeData[30] = wideMux_52_O;
    memory_AreaDBus_writeData[31] = wideMux_53_O;
  end

  assign wideMux_23_I0 = memory_REGFILE_WRITE_DATA[1];
  assign wideMux_23_I1 = memory_AreaDBus_byte[1];
  assign wideMux_24_I0 = memory_REGFILE_WRITE_DATA[2];
  assign wideMux_24_I1 = memory_AreaDBus_byte[2];
  assign wideMux_25_I0 = memory_REGFILE_WRITE_DATA[3];
  assign wideMux_25_I1 = memory_AreaDBus_byte[3];
  assign wideMux_26_I0 = memory_REGFILE_WRITE_DATA[4];
  assign wideMux_26_I1 = memory_AreaDBus_byte[4];
  assign wideMux_27_I0 = memory_REGFILE_WRITE_DATA[5];
  assign wideMux_27_I1 = memory_AreaDBus_byte[5];
  assign wideMux_28_I0 = memory_REGFILE_WRITE_DATA[6];
  assign wideMux_28_I1 = memory_AreaDBus_byte[6];
  assign wideMux_29_I0 = memory_REGFILE_WRITE_DATA[7];
  assign wideMux_29_I1 = memory_AreaDBus_byte[7];
  assign wideMux_30_I0 = memory_REGFILE_WRITE_DATA[8];
  assign wideMux_30_I1 = memory_AreaDBus_upper[0];
  assign wideMux_31_I0 = memory_REGFILE_WRITE_DATA[9];
  assign wideMux_31_I1 = memory_AreaDBus_upper[1];
  assign wideMux_32_I0 = memory_REGFILE_WRITE_DATA[10];
  assign wideMux_32_I1 = memory_AreaDBus_upper[2];
  assign wideMux_33_I0 = memory_REGFILE_WRITE_DATA[11];
  assign wideMux_33_I1 = memory_AreaDBus_upper[3];
  assign wideMux_34_I0 = memory_REGFILE_WRITE_DATA[12];
  assign wideMux_34_I1 = memory_AreaDBus_upper[4];
  assign wideMux_35_I0 = memory_REGFILE_WRITE_DATA[13];
  assign wideMux_35_I1 = memory_AreaDBus_upper[5];
  assign wideMux_36_I0 = memory_REGFILE_WRITE_DATA[14];
  assign wideMux_36_I1 = memory_AreaDBus_upper[6];
  assign wideMux_37_I0 = memory_REGFILE_WRITE_DATA[15];
  assign wideMux_37_I1 = memory_AreaDBus_upper[7];
  assign wideMux_38_I0 = memory_REGFILE_WRITE_DATA[16];
  assign wideMux_38_I1 = memory_MEMORY_READ_DATA[16];
  assign wideMux_39_I0 = memory_REGFILE_WRITE_DATA[17];
  assign wideMux_39_I1 = memory_MEMORY_READ_DATA[17];
  assign wideMux_40_I0 = memory_REGFILE_WRITE_DATA[18];
  assign wideMux_40_I1 = memory_MEMORY_READ_DATA[18];
  assign wideMux_41_I0 = memory_REGFILE_WRITE_DATA[19];
  assign wideMux_41_I1 = memory_MEMORY_READ_DATA[19];
  assign wideMux_42_I0 = memory_REGFILE_WRITE_DATA[20];
  assign wideMux_42_I1 = memory_MEMORY_READ_DATA[20];
  assign wideMux_43_I0 = memory_REGFILE_WRITE_DATA[21];
  assign wideMux_43_I1 = memory_MEMORY_READ_DATA[21];
  assign wideMux_44_I0 = memory_REGFILE_WRITE_DATA[22];
  assign wideMux_44_I1 = memory_MEMORY_READ_DATA[22];
  assign wideMux_45_I0 = memory_REGFILE_WRITE_DATA[23];
  assign wideMux_45_I1 = memory_MEMORY_READ_DATA[23];
  assign wideMux_46_I0 = memory_REGFILE_WRITE_DATA[24];
  assign wideMux_46_I1 = memory_MEMORY_READ_DATA[24];
  assign wideMux_47_I0 = memory_REGFILE_WRITE_DATA[25];
  assign wideMux_47_I1 = memory_MEMORY_READ_DATA[25];
  assign wideMux_48_I0 = memory_REGFILE_WRITE_DATA[26];
  assign wideMux_48_I1 = memory_MEMORY_READ_DATA[26];
  assign wideMux_49_I0 = memory_REGFILE_WRITE_DATA[27];
  assign wideMux_49_I1 = memory_MEMORY_READ_DATA[27];
  assign wideMux_50_I0 = memory_REGFILE_WRITE_DATA[28];
  assign wideMux_50_I1 = memory_MEMORY_READ_DATA[28];
  assign wideMux_51_I0 = memory_REGFILE_WRITE_DATA[29];
  assign wideMux_51_I1 = memory_MEMORY_READ_DATA[29];
  assign wideMux_52_I0 = memory_REGFILE_WRITE_DATA[30];
  assign wideMux_52_I1 = memory_MEMORY_READ_DATA[30];
  assign wideMux_53_I0 = memory_REGFILE_WRITE_DATA[31];
  assign wideMux_53_I1 = memory_MEMORY_READ_DATA[31];
  assign AreaHazard_forward = memory_AreaDBus_writeData;
  always @(*) begin
    _zz_switch_CsrPlugin_l1460 = memory_INSTRUCTION;
    _zz_switch_CsrPlugin_l1460[29 : 28] = (memory_SUBTYPE ? 2'b11 : 2'b00);
  end

  always @(*) begin
    CsrPlugin_privilege = 2'b11;
    if(AreaCsr_forceMachineWire) begin
      CsrPlugin_privilege = 2'b11;
    end
  end

  assign AreaCsr_misa_base = 2'b01;
  assign AreaCsr_misa_extensions = 26'h0000042;
  assign AreaCsr_mtvec_mode = 2'b00;
  assign AreaCsr_mtvec_base = 30'h20000008;
  assign _zz_when_CsrPlugin_l1302 = (AreaCsr_mip_MTIP && AreaCsr_mie_MTIE);
  assign _zz_when_CsrPlugin_l1302_1 = (AreaCsr_mip_MSIP && AreaCsr_mie_MSIE);
  assign _zz_when_CsrPlugin_l1302_2 = (AreaCsr_mip_MEIP && AreaCsr_mie_MEIE);
  assign when_CsrPlugin_l1296 = (AreaCsr_mstatus_MIE || (CsrPlugin_privilege < 2'b11));
  assign when_CsrPlugin_l1302 = ((_zz_when_CsrPlugin_l1302 && 1'b1) && (! 1'b0));
  assign when_CsrPlugin_l1302_1 = ((_zz_when_CsrPlugin_l1302_1 && 1'b1) && (! 1'b0));
  assign when_CsrPlugin_l1302_2 = ((_zz_when_CsrPlugin_l1302_2 && 1'b1) && (! 1'b0));
  assign AreaCsr_exception = 1'b0;
  assign AreaCsr_lastStageWasWfi = 1'b0;
  assign AreaCsr_pipelineLiberator_active = ((AreaCsr_interrupt_valid && AreaCsr_allowInterrupts) && decode_arbitration_isValid);
  assign when_CsrPlugin_l1335 = (! execute_arbitration_isStuck);
  assign when_CsrPlugin_l1335_1 = (! memory_arbitration_isStuck);
  assign when_CsrPlugin_l1340 = ((! AreaCsr_pipelineLiberator_active) || decode_arbitration_removeIt);
  always @(*) begin
    AreaCsr_pipelineLiberator_done = AreaCsr_pipelineLiberator_pcValids_1;
    if(AreaCsr_hadException) begin
      AreaCsr_pipelineLiberator_done = 1'b0;
    end
  end

  assign AreaCsr_interruptJump = ((AreaCsr_interrupt_valid && AreaCsr_pipelineLiberator_done) && AreaCsr_allowInterrupts);
  assign AreaCsr_targetPrivilege = AreaCsr_interrupt_targetPrivilege;
  assign AreaCsr_trapCause = AreaCsr_interrupt_code;
  assign AreaCsr_trapCauseEbreakDebug = 1'b0;
  always @(*) begin
    AreaCsr_xtvec_mode = 2'bxx;
    case(AreaCsr_targetPrivilege)
      2'b11 : begin
        AreaCsr_xtvec_mode = AreaCsr_mtvec_mode;
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    AreaCsr_xtvec_base = 30'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
    case(AreaCsr_targetPrivilege)
      2'b11 : begin
        AreaCsr_xtvec_base = AreaCsr_mtvec_base;
      end
      default : begin
      end
    endcase
  end

  assign AreaCsr_trapEnterDebug = 1'b0;
  assign when_CsrPlugin_l1390 = (AreaCsr_hadException || AreaCsr_interruptJump);
  assign when_CsrPlugin_l1398 = (! AreaCsr_trapEnterDebug);
  assign when_CsrPlugin_l1456 = (memory_arbitration_isValid && (memory_ENV_CTRL == EnvCtrlEnum_XRET));
  assign switch_CsrPlugin_l1460 = _zz_switch_CsrPlugin_l1460[29 : 28];
  assign contextSwitching = AreaCsr_jumpInterface_valid;
  assign when_CsrPlugin_l1527 = (|{(memory_arbitration_isValid && (memory_ENV_CTRL == EnvCtrlEnum_XRET)),(execute_arbitration_isValid && (execute_ENV_CTRL == EnvCtrlEnum_XRET))});
  assign execute_AreaCsr_blockedBySideEffects = ((|memory_arbitration_isValid) || execute_arbitration_isStuckByOthers);
  always @(*) begin
    execute_AreaCsr_illegalAccess = 1'b1;
    case(execute_AreaCsr_csrAddress)
      12'h300 : begin
        execute_AreaCsr_illegalAccess = 1'b0;
      end
      12'h344 : begin
        execute_AreaCsr_illegalAccess = 1'b0;
      end
      12'h304 : begin
        execute_AreaCsr_illegalAccess = 1'b0;
      end
      12'h342 : begin
        if(execute_CSR_READ_OPCODE) begin
          execute_AreaCsr_illegalAccess = 1'b0;
        end
      end
      default : begin
      end
    endcase
    if(AreaCsr_csrMapping_allowCsrSignal) begin
      execute_AreaCsr_illegalAccess = 1'b0;
    end
    if(when_CsrPlugin_l1719) begin
      execute_AreaCsr_illegalAccess = 1'b1;
    end
    if(when_CsrPlugin_l1725) begin
      execute_AreaCsr_illegalAccess = 1'b0;
    end
  end

  always @(*) begin
    execute_AreaCsr_illegalInstruction = 1'b0;
    if(when_CsrPlugin_l1547) begin
      if(when_CsrPlugin_l1548) begin
        execute_AreaCsr_illegalInstruction = 1'b1;
      end
    end
  end

  assign when_CsrPlugin_l1547 = (execute_arbitration_isValid && (execute_ENV_CTRL == EnvCtrlEnum_XRET));
  assign when_CsrPlugin_l1548 = (CsrPlugin_privilege < execute_INSTRUCTION[29 : 28]);
  always @(*) begin
    execute_AreaCsr_writeInstruction = ((execute_arbitration_isValid && execute_IS_CSR) && execute_CSR_WRITE_OPCODE);
    if(when_CsrPlugin_l1719) begin
      execute_AreaCsr_writeInstruction = 1'b0;
    end
  end

  always @(*) begin
    execute_AreaCsr_readInstruction = ((execute_arbitration_isValid && execute_IS_CSR) && execute_CSR_READ_OPCODE);
    if(when_CsrPlugin_l1719) begin
      execute_AreaCsr_readInstruction = 1'b0;
    end
  end

  assign execute_AreaCsr_writeEnable = (execute_AreaCsr_writeInstruction && (! execute_arbitration_isStuck));
  assign execute_AreaCsr_readEnable = (execute_AreaCsr_readInstruction && (! execute_arbitration_isStuck));
  assign AreaCsr_csrMapping_hazardFree = (! execute_AreaCsr_blockedBySideEffects);
  assign execute_AreaCsr_readToWriteData = AreaCsr_csrMapping_readDataSignal;
  assign switch_Misc_l245_1 = execute_INSTRUCTION[13];
  always @(*) begin
    case(switch_Misc_l245_1)
      1'b0 : begin
        _zz_AreaCsr_csrMapping_writeDataSignal = execute_SRC1;
      end
      default : begin
        _zz_AreaCsr_csrMapping_writeDataSignal = (execute_INSTRUCTION[12] ? (execute_AreaCsr_readToWriteData & (~ execute_SRC1)) : (execute_AreaCsr_readToWriteData | execute_SRC1));
      end
    endcase
  end

  assign AreaCsr_csrMapping_writeDataSignal = _zz_AreaCsr_csrMapping_writeDataSignal;
  assign when_CsrPlugin_l1587 = (execute_arbitration_isValid && execute_IS_CSR);
  assign when_CsrPlugin_l1591 = (execute_arbitration_isValid && (execute_IS_CSR || 1'b0));
  assign execute_AreaCsr_csrAddress = execute_INSTRUCTION[31 : 20];
  assign _zz_decode_IS_MUL_1 = ((decode_INSTRUCTION & 32'h00004050) == 32'h00004050);
  assign _zz_decode_IS_MUL_2 = ((decode_INSTRUCTION & 32'h00006004) == 32'h00002000);
  assign _zz_decode_IS_MUL_3 = ((decode_INSTRUCTION & 32'h00000018) == 32'h0);
  assign _zz_decode_IS_MUL_4 = ((decode_INSTRUCTION & 32'h00000004) == 32'h00000004);
  assign _zz_decode_IS_MUL_5 = ((decode_INSTRUCTION & 32'h00000048) == 32'h00000048);
  assign _zz_decode_IS_MUL = {(|((decode_INSTRUCTION & 32'h10003050) == 32'h00000050)),{(|((decode_INSTRUCTION & _zz__zz_decode_IS_MUL) == 32'h02000030)),{(|{_zz_decode_IS_MUL_5,_zz__zz_decode_IS_MUL_1}),{(|_zz__zz_decode_IS_MUL_2),{(|_zz__zz_decode_IS_MUL_3),{_zz__zz_decode_IS_MUL_4,{_zz__zz_decode_IS_MUL_9,_zz__zz_decode_IS_MUL_12}}}}}}};
  assign _zz_decode_SRC1_CTRL_2 = _zz_decode_IS_MUL[1 : 0];
  assign _zz_decode_SRC1_CTRL_1 = _zz_decode_SRC1_CTRL_2;
  assign _zz_decode_SRC2_CTRL_2 = _zz_decode_IS_MUL[6 : 5];
  assign _zz_decode_SRC2_CTRL_1 = _zz_decode_SRC2_CTRL_2;
  assign _zz_decode_ENV_CTRL_2 = _zz_decode_IS_MUL[14 : 14];
  assign _zz_decode_ENV_CTRL_1 = _zz_decode_ENV_CTRL_2;
  assign _zz_decode_ALU_CTRL_2 = _zz_decode_IS_MUL[16 : 15];
  assign _zz_decode_ALU_CTRL_1 = _zz_decode_ALU_CTRL_2;
  assign _zz_decode_ALU_BITWISE_CTRL_2 = _zz_decode_IS_MUL[19 : 18];
  assign _zz_decode_ALU_BITWISE_CTRL_1 = _zz_decode_ALU_BITWISE_CTRL_2;
  assign _zz_decode_SHIFT_CTRL_2 = _zz_decode_IS_MUL[22 : 21];
  assign _zz_decode_SHIFT_CTRL_1 = _zz_decode_SHIFT_CTRL_2;
  assign _zz_decode_BRANCH_CTRL_2 = _zz_decode_IS_MUL[24 : 23];
  assign _zz_decode_BRANCH_CTRL = _zz_decode_BRANCH_CTRL_2;
  assign AreaRegFile_src = (execute_arbitration_isStuck ? execute_INSTRUCTION : decode_INSTRUCTION);
  assign _zz_I0_3 = AreaRegFile_src[19 : 15];
  assign _zz_I0_1 = RegFilePlugin_regFile_spinal_port0;
  assign _zz_I0_4 = AreaRegFile_src[24 : 20];
  assign _zz_I0 = RegFilePlugin_regFile_spinal_port1;
  assign lastStageRegFileWrite_payload_address = memory_INSTRUCTION[11 : 7];
  assign lastStageRegFileWrite_valid = ((memory_arbitration_isFiring && memory_REGFILE_WRITE_VALID) && (lastStageRegFileWrite_payload_address != 5'h0));
  assign lastStageRegFileWrite_payload_data = AreaHazard_forward;
  assign execute_AreaAlu_dsp = (execute_IS_MUL || (execute_SHIFT_CTRL != ShiftCtrlEnum_DISABLE_1));
  assign execute_AreaAlu_ordinary = (((! execute_AreaAlu_dsp) && (! execute_IS_CSR)) && execute_INSTRUCTION[4]);
  assign execute_AreaAlu_bitOp = ((execute_ALU_CTRL == AluCtrlEnum_BITWISE) && execute_AreaAlu_ordinary);
  assign execute_AreaAlu_slt = ((execute_ALU_CTRL == AluCtrlEnum_SLT_SLTU) && execute_AreaAlu_ordinary);
  assign execute_AreaAlu_useAnd = (execute_AreaAlu_bitOp && (execute_ALU_BITWISE_CTRL == AluBitwiseCtrlEnum_AND_1));
  assign execute_AreaAlu_useOr = (execute_AreaAlu_bitOp && (execute_ALU_BITWISE_CTRL == AluBitwiseCtrlEnum_OR_1));
  assign execute_AreaAlu_codeLo = ((execute_IS_CSR || (execute_AreaAlu_bitOp && (! execute_AreaAlu_useOr))) || (execute_BRANCH_CTRL == BranchCtrlEnum_B));
  assign execute_AreaAlu_codeHi = ((execute_IS_CSR || execute_AreaAlu_useAnd) || execute_AreaAlu_useOr);
  assign gowinLut_27_I0 = execute_SRC1[0];
  assign gowinLut_27_I1 = execute_SRC2[0];
  always @(*) begin
    execute_AreaAlu_logic[0] = gowinLut_27_F;
    execute_AreaAlu_logic[1] = gowinLut_28_F;
    execute_AreaAlu_logic[2] = gowinLut_29_F;
    execute_AreaAlu_logic[3] = gowinLut_30_F;
    execute_AreaAlu_logic[4] = gowinLut_31_F;
    execute_AreaAlu_logic[5] = gowinLut_32_F;
    execute_AreaAlu_logic[6] = gowinLut_33_F;
    execute_AreaAlu_logic[7] = gowinLut_34_F;
    execute_AreaAlu_logic[8] = gowinLut_35_F;
    execute_AreaAlu_logic[9] = gowinLut_36_F;
    execute_AreaAlu_logic[10] = gowinLut_37_F;
    execute_AreaAlu_logic[11] = gowinLut_38_F;
    execute_AreaAlu_logic[12] = gowinLut_39_F;
    execute_AreaAlu_logic[13] = gowinLut_40_F;
    execute_AreaAlu_logic[14] = gowinLut_41_F;
    execute_AreaAlu_logic[15] = gowinLut_42_F;
    execute_AreaAlu_logic[16] = gowinLut_43_F;
    execute_AreaAlu_logic[17] = gowinLut_44_F;
    execute_AreaAlu_logic[18] = gowinLut_45_F;
    execute_AreaAlu_logic[19] = gowinLut_46_F;
    execute_AreaAlu_logic[20] = gowinLut_47_F;
    execute_AreaAlu_logic[21] = gowinLut_48_F;
    execute_AreaAlu_logic[22] = gowinLut_49_F;
    execute_AreaAlu_logic[23] = gowinLut_50_F;
    execute_AreaAlu_logic[24] = gowinLut_51_F;
    execute_AreaAlu_logic[25] = gowinLut_52_F;
    execute_AreaAlu_logic[26] = gowinLut_53_F;
    execute_AreaAlu_logic[27] = gowinLut_54_F;
    execute_AreaAlu_logic[28] = gowinLut_55_F;
    execute_AreaAlu_logic[29] = gowinLut_56_F;
    execute_AreaAlu_logic[30] = gowinLut_57_F;
    execute_AreaAlu_logic[31] = gowinLut_58_F;
  end

  assign gowinLut_28_I0 = execute_SRC1[1];
  assign gowinLut_28_I1 = execute_SRC2[1];
  assign gowinLut_29_I0 = execute_SRC1[2];
  assign gowinLut_29_I1 = execute_SRC2[2];
  assign gowinLut_30_I0 = execute_SRC1[3];
  assign gowinLut_30_I1 = execute_SRC2[3];
  assign gowinLut_31_I0 = execute_SRC1[4];
  assign gowinLut_31_I1 = execute_SRC2[4];
  assign gowinLut_32_I0 = execute_SRC1[5];
  assign gowinLut_32_I1 = execute_SRC2[5];
  assign gowinLut_33_I0 = execute_SRC1[6];
  assign gowinLut_33_I1 = execute_SRC2[6];
  assign gowinLut_34_I0 = execute_SRC1[7];
  assign gowinLut_34_I1 = execute_SRC2[7];
  assign gowinLut_35_I0 = execute_SRC1[8];
  assign gowinLut_35_I1 = execute_SRC2[8];
  assign gowinLut_36_I0 = execute_SRC1[9];
  assign gowinLut_36_I1 = execute_SRC2[9];
  assign gowinLut_37_I0 = execute_SRC1[10];
  assign gowinLut_37_I1 = execute_SRC2[10];
  assign gowinLut_38_I0 = execute_SRC1[11];
  assign gowinLut_38_I1 = execute_SRC2[11];
  assign gowinLut_39_I0 = execute_SRC1[12];
  assign gowinLut_39_I1 = execute_SRC2[12];
  assign gowinLut_40_I0 = execute_SRC1[13];
  assign gowinLut_40_I1 = execute_SRC2[13];
  assign gowinLut_41_I0 = execute_SRC1[14];
  assign gowinLut_41_I1 = execute_SRC2[14];
  assign gowinLut_42_I0 = execute_SRC1[15];
  assign gowinLut_42_I1 = execute_SRC2[15];
  assign gowinLut_43_I0 = execute_SRC1[16];
  assign gowinLut_43_I1 = execute_SRC2[16];
  assign gowinLut_44_I0 = execute_SRC1[17];
  assign gowinLut_44_I1 = execute_SRC2[17];
  assign gowinLut_45_I0 = execute_SRC1[18];
  assign gowinLut_45_I1 = execute_SRC2[18];
  assign gowinLut_46_I0 = execute_SRC1[19];
  assign gowinLut_46_I1 = execute_SRC2[19];
  assign gowinLut_47_I0 = execute_SRC1[20];
  assign gowinLut_47_I1 = execute_SRC2[20];
  assign gowinLut_48_I0 = execute_SRC1[21];
  assign gowinLut_48_I1 = execute_SRC2[21];
  assign gowinLut_49_I0 = execute_SRC1[22];
  assign gowinLut_49_I1 = execute_SRC2[22];
  assign gowinLut_50_I0 = execute_SRC1[23];
  assign gowinLut_50_I1 = execute_SRC2[23];
  assign gowinLut_51_I0 = execute_SRC1[24];
  assign gowinLut_51_I1 = execute_SRC2[24];
  assign gowinLut_52_I0 = execute_SRC1[25];
  assign gowinLut_52_I1 = execute_SRC2[25];
  assign gowinLut_53_I0 = execute_SRC1[26];
  assign gowinLut_53_I1 = execute_SRC2[26];
  assign gowinLut_54_I0 = execute_SRC1[27];
  assign gowinLut_54_I1 = execute_SRC2[27];
  assign gowinLut_55_I0 = execute_SRC1[28];
  assign gowinLut_55_I1 = execute_SRC2[28];
  assign gowinLut_56_I0 = execute_SRC1[29];
  assign gowinLut_56_I1 = execute_SRC2[29];
  assign gowinLut_57_I0 = execute_SRC1[30];
  assign gowinLut_57_I1 = execute_SRC2[30];
  assign gowinLut_58_I0 = execute_SRC1[31];
  assign gowinLut_58_I1 = execute_SRC2[31];
  assign _zz_execute_AreaSrc_a = (((((execute_SRC1_CTRL == Src1CtrlEnum_RS) ? execute_RS1 : 32'h0) | ((execute_SRC1_CTRL == Src1CtrlEnum_PC_INCREMENT) ? 32'h00000004 : 32'h0)) | ((execute_SRC1_CTRL == Src1CtrlEnum_IMU) ? {execute_INSTRUCTION[31 : 12],12'h0} : 32'h0)) | ((execute_SRC1_CTRL == Src1CtrlEnum_URS1) ? _zz__zz_execute_AreaSrc_a : 32'h0));
  always @(*) begin
    execute_AreaSrc_a[0] = _zz_execute_AreaSrc_a[0];
    execute_AreaSrc_a[1] = _zz_execute_AreaSrc_a[1];
    execute_AreaSrc_a[2] = _zz_execute_AreaSrc_a[2];
    execute_AreaSrc_a[3] = _zz_execute_AreaSrc_a[3];
    execute_AreaSrc_a[4] = _zz_execute_AreaSrc_a[4];
    execute_AreaSrc_a[5] = wideMux_54_O;
    execute_AreaSrc_a[6] = wideMux_55_O;
    execute_AreaSrc_a[7] = wideMux_56_O;
    execute_AreaSrc_a[8] = wideMux_57_O;
    execute_AreaSrc_a[9] = wideMux_58_O;
    execute_AreaSrc_a[10] = wideMux_59_O;
    execute_AreaSrc_a[11] = wideMux_60_O;
    execute_AreaSrc_a[12] = _zz_execute_AreaSrc_a[12];
    execute_AreaSrc_a[31 : 13] = execute_RS1[31 : 13];
  end

  assign wideMux_54_I1 = execute_RS1[5];
  assign wideMux_54_S0 = (execute_SRC1_CTRL == Src1CtrlEnum_RS);
  assign wideMux_55_I1 = execute_RS1[6];
  assign wideMux_55_S0 = (execute_SRC1_CTRL == Src1CtrlEnum_RS);
  assign wideMux_56_I1 = execute_RS1[7];
  assign wideMux_56_S0 = (execute_SRC1_CTRL == Src1CtrlEnum_RS);
  assign wideMux_57_I1 = execute_RS1[8];
  assign wideMux_57_S0 = (execute_SRC1_CTRL == Src1CtrlEnum_RS);
  assign wideMux_58_I1 = execute_RS1[9];
  assign wideMux_58_S0 = (execute_SRC1_CTRL == Src1CtrlEnum_RS);
  assign wideMux_59_I1 = execute_RS1[10];
  assign wideMux_59_S0 = (execute_SRC1_CTRL == Src1CtrlEnum_RS);
  assign wideMux_60_I1 = execute_RS1[11];
  assign wideMux_60_S0 = (execute_SRC1_CTRL == Src1CtrlEnum_RS);
  assign execute_AreaSrc_rs = (((! execute_INSTRUCTION[2]) && execute_INSTRUCTION[5]) && (execute_INSTRUCTION[6] ^ execute_INSTRUCTION[4]));
  assign execute_AreaSrc_pc = (execute_INSTRUCTION[2] && (! execute_SRC2_FORCE_ZERO));
  assign execute_AreaSrc_im = (((! execute_INSTRUCTION[2]) && (! execute_AreaSrc_rs)) && (! execute_SRC2_FORCE_ZERO));
  assign execute_AreaSrc_lowImm = (execute_INSTRUCTION[5] ? execute_INSTRUCTION[11 : 7] : execute_INSTRUCTION[24 : 20]);
  assign execute_AreaSrc_altLow = {execute_AreaSrc_lowImm[4 : 2],(execute_INSTRUCTION[2] ? 2'b00 : execute_AreaSrc_lowImm[1 : 0])};
  assign gowinLut_59_I0 = execute_AreaSrc_altLow[0];
  assign gowinLut_59_I1 = execute_RS2[0];
  always @(*) begin
    execute_AreaSrc_b[0] = gowinLut_59_F;
    execute_AreaSrc_b[1] = gowinLut_60_F;
    execute_AreaSrc_b[2] = wideMux_61_O;
    execute_AreaSrc_b[3] = wideMux_62_O;
    execute_AreaSrc_b[4] = wideMux_63_O;
    execute_AreaSrc_b[5] = wideMux_64_O;
    execute_AreaSrc_b[6] = wideMux_65_O;
    execute_AreaSrc_b[7] = wideMux_66_O;
    execute_AreaSrc_b[8] = wideMux_67_O;
    execute_AreaSrc_b[9] = wideMux_68_O;
    execute_AreaSrc_b[10] = wideMux_69_O;
    execute_AreaSrc_b[11] = gowinLut_70_F;
    execute_AreaSrc_b[12] = gowinLut_71_F;
    execute_AreaSrc_b[13] = gowinLut_72_F;
    execute_AreaSrc_b[14] = gowinLut_73_F;
    execute_AreaSrc_b[15] = gowinLut_74_F;
    execute_AreaSrc_b[16] = gowinLut_75_F;
    execute_AreaSrc_b[17] = gowinLut_76_F;
    execute_AreaSrc_b[18] = gowinLut_77_F;
    execute_AreaSrc_b[19] = gowinLut_78_F;
    execute_AreaSrc_b[20] = gowinLut_79_F;
    execute_AreaSrc_b[21] = gowinLut_80_F;
    execute_AreaSrc_b[22] = gowinLut_81_F;
    execute_AreaSrc_b[23] = gowinLut_82_F;
    execute_AreaSrc_b[24] = gowinLut_83_F;
    execute_AreaSrc_b[25] = gowinLut_84_F;
    execute_AreaSrc_b[26] = gowinLut_85_F;
    execute_AreaSrc_b[27] = gowinLut_86_F;
    execute_AreaSrc_b[28] = gowinLut_87_F;
    execute_AreaSrc_b[29] = gowinLut_88_F;
    execute_AreaSrc_b[30] = gowinLut_89_F;
    execute_AreaSrc_b[31] = gowinLut_90_F;
  end

  assign gowinLut_60_I0 = execute_AreaSrc_altLow[1];
  assign gowinLut_60_I1 = execute_RS2[1];
  assign gowinLut_61_I0 = execute_AreaSrc_altLow[2];
  assign gowinLut_61_I1 = execute_RS2[2];
  assign wideMux_61_I1 = execute_PC[2];
  assign gowinLut_62_I0 = execute_AreaSrc_altLow[3];
  assign gowinLut_62_I1 = execute_RS2[3];
  assign wideMux_62_I1 = execute_PC[3];
  assign gowinLut_63_I0 = execute_AreaSrc_altLow[4];
  assign gowinLut_63_I1 = execute_RS2[4];
  assign wideMux_63_I1 = execute_PC[4];
  assign gowinLut_64_I1 = execute_RS2[5];
  assign gowinLut_64_I3 = execute_INSTRUCTION[25];
  assign wideMux_64_I1 = execute_PC[5];
  assign gowinLut_65_I1 = execute_RS2[6];
  assign gowinLut_65_I3 = execute_INSTRUCTION[26];
  assign wideMux_65_I1 = execute_PC[6];
  assign gowinLut_66_I1 = execute_RS2[7];
  assign gowinLut_66_I3 = execute_INSTRUCTION[27];
  assign wideMux_66_I1 = execute_PC[7];
  assign gowinLut_67_I1 = execute_RS2[8];
  assign gowinLut_67_I3 = execute_INSTRUCTION[28];
  assign wideMux_67_I1 = execute_PC[8];
  assign gowinLut_68_I1 = execute_RS2[9];
  assign gowinLut_68_I3 = execute_INSTRUCTION[29];
  assign wideMux_68_I1 = execute_PC[9];
  assign gowinLut_69_I1 = execute_RS2[10];
  assign gowinLut_69_I3 = execute_INSTRUCTION[30];
  assign wideMux_69_I1 = execute_PC[10];
  assign execute_AreaSrc_fill = (! (execute_AreaSrc_rs || execute_AreaSrc_pc));
  assign execute_AreaSrc_pick = (execute_AreaSrc_rs || (execute_AreaSrc_im && execute_INSTRUCTION[31]));
  assign execute_AreaSrc_upperFill = (! (execute_AreaSrc_rs || (execute_SRC1_CTRL == Src1CtrlEnum_IMU)));
  assign gowinLut_70_I0 = execute_PC[11];
  assign gowinLut_70_I1 = execute_RS2[11];
  assign gowinLut_71_I0 = execute_PC[12];
  assign gowinLut_71_I1 = execute_RS2[12];
  assign gowinLut_72_I0 = execute_INSTRUCTION[13];
  assign gowinLut_72_I1 = execute_RS2[13];
  assign gowinLut_73_I0 = execute_INSTRUCTION[14];
  assign gowinLut_73_I1 = execute_RS2[14];
  assign gowinLut_74_I0 = execute_INSTRUCTION[15];
  assign gowinLut_74_I1 = execute_RS2[15];
  assign gowinLut_75_I0 = execute_INSTRUCTION[16];
  assign gowinLut_75_I1 = execute_RS2[16];
  assign gowinLut_76_I0 = execute_INSTRUCTION[17];
  assign gowinLut_76_I1 = execute_RS2[17];
  assign gowinLut_77_I0 = execute_INSTRUCTION[18];
  assign gowinLut_77_I1 = execute_RS2[18];
  assign gowinLut_78_I0 = execute_INSTRUCTION[19];
  assign gowinLut_78_I1 = execute_RS2[19];
  assign gowinLut_79_I0 = execute_INSTRUCTION[20];
  assign gowinLut_79_I1 = execute_RS2[20];
  assign gowinLut_80_I0 = execute_INSTRUCTION[21];
  assign gowinLut_80_I1 = execute_RS2[21];
  assign gowinLut_81_I0 = execute_INSTRUCTION[22];
  assign gowinLut_81_I1 = execute_RS2[22];
  assign gowinLut_82_I0 = execute_INSTRUCTION[23];
  assign gowinLut_82_I1 = execute_RS2[23];
  assign gowinLut_83_I0 = execute_INSTRUCTION[24];
  assign gowinLut_83_I1 = execute_RS2[24];
  assign gowinLut_84_I0 = execute_INSTRUCTION[25];
  assign gowinLut_84_I1 = execute_RS2[25];
  assign gowinLut_85_I0 = execute_INSTRUCTION[26];
  assign gowinLut_85_I1 = execute_RS2[26];
  assign gowinLut_86_I0 = execute_INSTRUCTION[27];
  assign gowinLut_86_I1 = execute_RS2[27];
  assign gowinLut_87_I0 = execute_INSTRUCTION[28];
  assign gowinLut_87_I1 = execute_RS2[28];
  assign gowinLut_88_I0 = execute_INSTRUCTION[29];
  assign gowinLut_88_I1 = execute_RS2[29];
  assign gowinLut_89_I0 = execute_INSTRUCTION[30];
  assign gowinLut_89_I1 = execute_RS2[30];
  assign gowinLut_90_I0 = execute_INSTRUCTION[31];
  assign gowinLut_90_I1 = execute_RS2[31];
  assign addSubBit_I0 = execute_AreaSrc_a[0];
  assign addSubBit_I1 = execute_AreaSrc_b[0];
  assign addSubBit_I3 = (! execute_SRC_USE_SUB_LESS);
  always @(*) begin
    execute_AreaSrc_sum[0] = addSubBit_SUM;
    execute_AreaSrc_sum[1] = addSubBit_1_SUM;
    execute_AreaSrc_sum[2] = addSubBit_2_SUM;
    execute_AreaSrc_sum[3] = addSubBit_3_SUM;
    execute_AreaSrc_sum[4] = addSubBit_4_SUM;
    execute_AreaSrc_sum[5] = addSubBit_5_SUM;
    execute_AreaSrc_sum[6] = addSubBit_6_SUM;
    execute_AreaSrc_sum[7] = addSubBit_7_SUM;
    execute_AreaSrc_sum[8] = addSubBit_8_SUM;
    execute_AreaSrc_sum[9] = addSubBit_9_SUM;
    execute_AreaSrc_sum[10] = addSubBit_10_SUM;
    execute_AreaSrc_sum[11] = addSubBit_11_SUM;
    execute_AreaSrc_sum[12] = addSubBit_12_SUM;
    execute_AreaSrc_sum[13] = addSubBit_13_SUM;
    execute_AreaSrc_sum[14] = addSubBit_14_SUM;
    execute_AreaSrc_sum[15] = addSubBit_15_SUM;
    execute_AreaSrc_sum[16] = addSubBit_16_SUM;
    execute_AreaSrc_sum[17] = addSubBit_17_SUM;
    execute_AreaSrc_sum[18] = addSubBit_18_SUM;
    execute_AreaSrc_sum[19] = addSubBit_19_SUM;
    execute_AreaSrc_sum[20] = addSubBit_20_SUM;
    execute_AreaSrc_sum[21] = addSubBit_21_SUM;
    execute_AreaSrc_sum[22] = addSubBit_22_SUM;
    execute_AreaSrc_sum[23] = addSubBit_23_SUM;
    execute_AreaSrc_sum[24] = addSubBit_24_SUM;
    execute_AreaSrc_sum[25] = addSubBit_25_SUM;
    execute_AreaSrc_sum[26] = addSubBit_26_SUM;
    execute_AreaSrc_sum[27] = addSubBit_27_SUM;
    execute_AreaSrc_sum[28] = addSubBit_28_SUM;
    execute_AreaSrc_sum[29] = addSubBit_29_SUM;
    execute_AreaSrc_sum[30] = addSubBit_30_SUM;
    execute_AreaSrc_sum[31] = addSubBit_31_SUM;
  end

  assign addSubBit_1_I0 = execute_AreaSrc_a[1];
  assign addSubBit_1_I1 = execute_AreaSrc_b[1];
  assign addSubBit_1_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_2_I0 = execute_AreaSrc_a[2];
  assign addSubBit_2_I1 = execute_AreaSrc_b[2];
  assign addSubBit_2_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_3_I0 = execute_AreaSrc_a[3];
  assign addSubBit_3_I1 = execute_AreaSrc_b[3];
  assign addSubBit_3_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_4_I0 = execute_AreaSrc_a[4];
  assign addSubBit_4_I1 = execute_AreaSrc_b[4];
  assign addSubBit_4_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_5_I0 = execute_AreaSrc_a[5];
  assign addSubBit_5_I1 = execute_AreaSrc_b[5];
  assign addSubBit_5_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_6_I0 = execute_AreaSrc_a[6];
  assign addSubBit_6_I1 = execute_AreaSrc_b[6];
  assign addSubBit_6_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_7_I0 = execute_AreaSrc_a[7];
  assign addSubBit_7_I1 = execute_AreaSrc_b[7];
  assign addSubBit_7_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_8_I0 = execute_AreaSrc_a[8];
  assign addSubBit_8_I1 = execute_AreaSrc_b[8];
  assign addSubBit_8_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_9_I0 = execute_AreaSrc_a[9];
  assign addSubBit_9_I1 = execute_AreaSrc_b[9];
  assign addSubBit_9_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_10_I0 = execute_AreaSrc_a[10];
  assign addSubBit_10_I1 = execute_AreaSrc_b[10];
  assign addSubBit_10_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_11_I0 = execute_AreaSrc_a[11];
  assign addSubBit_11_I1 = execute_AreaSrc_b[11];
  assign addSubBit_11_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_12_I0 = execute_AreaSrc_a[12];
  assign addSubBit_12_I1 = execute_AreaSrc_b[12];
  assign addSubBit_12_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_13_I0 = execute_AreaSrc_a[13];
  assign addSubBit_13_I1 = execute_AreaSrc_b[13];
  assign addSubBit_13_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_14_I0 = execute_AreaSrc_a[14];
  assign addSubBit_14_I1 = execute_AreaSrc_b[14];
  assign addSubBit_14_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_15_I0 = execute_AreaSrc_a[15];
  assign addSubBit_15_I1 = execute_AreaSrc_b[15];
  assign addSubBit_15_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_16_I0 = execute_AreaSrc_a[16];
  assign addSubBit_16_I1 = execute_AreaSrc_b[16];
  assign addSubBit_16_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_17_I0 = execute_AreaSrc_a[17];
  assign addSubBit_17_I1 = execute_AreaSrc_b[17];
  assign addSubBit_17_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_18_I0 = execute_AreaSrc_a[18];
  assign addSubBit_18_I1 = execute_AreaSrc_b[18];
  assign addSubBit_18_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_19_I0 = execute_AreaSrc_a[19];
  assign addSubBit_19_I1 = execute_AreaSrc_b[19];
  assign addSubBit_19_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_20_I0 = execute_AreaSrc_a[20];
  assign addSubBit_20_I1 = execute_AreaSrc_b[20];
  assign addSubBit_20_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_21_I0 = execute_AreaSrc_a[21];
  assign addSubBit_21_I1 = execute_AreaSrc_b[21];
  assign addSubBit_21_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_22_I0 = execute_AreaSrc_a[22];
  assign addSubBit_22_I1 = execute_AreaSrc_b[22];
  assign addSubBit_22_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_23_I0 = execute_AreaSrc_a[23];
  assign addSubBit_23_I1 = execute_AreaSrc_b[23];
  assign addSubBit_23_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_24_I0 = execute_AreaSrc_a[24];
  assign addSubBit_24_I1 = execute_AreaSrc_b[24];
  assign addSubBit_24_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_25_I0 = execute_AreaSrc_a[25];
  assign addSubBit_25_I1 = execute_AreaSrc_b[25];
  assign addSubBit_25_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_26_I0 = execute_AreaSrc_a[26];
  assign addSubBit_26_I1 = execute_AreaSrc_b[26];
  assign addSubBit_26_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_27_I0 = execute_AreaSrc_a[27];
  assign addSubBit_27_I1 = execute_AreaSrc_b[27];
  assign addSubBit_27_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_28_I0 = execute_AreaSrc_a[28];
  assign addSubBit_28_I1 = execute_AreaSrc_b[28];
  assign addSubBit_28_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_29_I0 = execute_AreaSrc_a[29];
  assign addSubBit_29_I1 = execute_AreaSrc_b[29];
  assign addSubBit_29_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_30_I0 = execute_AreaSrc_a[30];
  assign addSubBit_30_I1 = execute_AreaSrc_b[30];
  assign addSubBit_30_I3 = (! execute_SRC_USE_SUB_LESS);
  assign addSubBit_31_I0 = execute_AreaSrc_a[31];
  assign addSubBit_31_I1 = execute_AreaSrc_b[31];
  assign addSubBit_31_I3 = (! execute_SRC_USE_SUB_LESS);
  assign AreaHazard_rd = memory_INSTRUCTION[11 : 7];
  assign AreaHazard_valid = (memory_arbitration_isValid && memory_REGFILE_WRITE_VALID);
  assign AreaHazard_ready = (memory_BYPASSABLE_MEMORY_STAGE && ((! memory_MEMORY_ENABLE) || memory_arbitration_isFiring));
  assign _zz_I2 = execute_INSTRUCTION[19 : 15];
  assign gowinLut_91_I0 = AreaHazard_rd[1];
  assign gowinLut_91_I1 = AreaHazard_rd[2];
  assign gowinLut_91_I2 = _zz_I2[1];
  assign gowinLut_91_I3 = _zz_I2[2];
  assign gowinLut_92_I0 = AreaHazard_rd[3];
  assign gowinLut_92_I1 = AreaHazard_rd[4];
  assign gowinLut_92_I2 = _zz_I2[3];
  assign gowinLut_92_I3 = _zz_I2[4];
  assign _zz_memHit0 = (AreaHazard_valid && ((gowinLut_91_F && gowinLut_92_F) && (AreaHazard_rd[0] == _zz_I2[0])));
  assign memHit0 = (_zz_memHit0 && AreaHazard_ready);
  assign _zz_I3 = (execute_SRC1_CTRL == Src1CtrlEnum_RS);
  assign gowinLut_93_I0 = _zz_I0_1[0];
  assign gowinLut_93_I1 = AreaHazard_forward[0];
  always @(*) begin
    _zz_execute_RS1[0] = gowinLut_93_F;
    _zz_execute_RS1[1] = gowinLut_94_F;
    _zz_execute_RS1[2] = gowinLut_95_F;
    _zz_execute_RS1[3] = gowinLut_96_F;
    _zz_execute_RS1[4] = gowinLut_97_F;
    _zz_execute_RS1[5] = gowinLut_98_F;
    _zz_execute_RS1[6] = gowinLut_99_F;
    _zz_execute_RS1[7] = gowinLut_100_F;
    _zz_execute_RS1[8] = gowinLut_101_F;
    _zz_execute_RS1[9] = gowinLut_102_F;
    _zz_execute_RS1[10] = gowinLut_103_F;
    _zz_execute_RS1[11] = gowinLut_104_F;
    _zz_execute_RS1[12] = gowinLut_105_F;
    _zz_execute_RS1[13] = gowinLut_106_F;
    _zz_execute_RS1[14] = gowinLut_107_F;
    _zz_execute_RS1[15] = gowinLut_108_F;
    _zz_execute_RS1[16] = gowinLut_109_F;
    _zz_execute_RS1[17] = gowinLut_110_F;
    _zz_execute_RS1[18] = gowinLut_111_F;
    _zz_execute_RS1[19] = gowinLut_112_F;
    _zz_execute_RS1[20] = gowinLut_113_F;
    _zz_execute_RS1[21] = gowinLut_114_F;
    _zz_execute_RS1[22] = gowinLut_115_F;
    _zz_execute_RS1[23] = gowinLut_116_F;
    _zz_execute_RS1[24] = gowinLut_117_F;
    _zz_execute_RS1[25] = gowinLut_118_F;
    _zz_execute_RS1[26] = gowinLut_119_F;
    _zz_execute_RS1[27] = gowinLut_120_F;
    _zz_execute_RS1[28] = gowinLut_121_F;
    _zz_execute_RS1[29] = gowinLut_122_F;
    _zz_execute_RS1[30] = gowinLut_123_F;
    _zz_execute_RS1[31] = gowinLut_124_F;
  end

  assign gowinLut_94_I0 = _zz_I0_1[1];
  assign gowinLut_94_I1 = AreaHazard_forward[1];
  assign gowinLut_95_I0 = _zz_I0_1[2];
  assign gowinLut_95_I1 = AreaHazard_forward[2];
  assign gowinLut_96_I0 = _zz_I0_1[3];
  assign gowinLut_96_I1 = AreaHazard_forward[3];
  assign gowinLut_97_I0 = _zz_I0_1[4];
  assign gowinLut_97_I1 = AreaHazard_forward[4];
  assign gowinLut_98_I0 = _zz_I0_1[5];
  assign gowinLut_98_I1 = AreaHazard_forward[5];
  assign gowinLut_99_I0 = _zz_I0_1[6];
  assign gowinLut_99_I1 = AreaHazard_forward[6];
  assign gowinLut_100_I0 = _zz_I0_1[7];
  assign gowinLut_100_I1 = AreaHazard_forward[7];
  assign gowinLut_101_I0 = _zz_I0_1[8];
  assign gowinLut_101_I1 = AreaHazard_forward[8];
  assign gowinLut_102_I0 = _zz_I0_1[9];
  assign gowinLut_102_I1 = AreaHazard_forward[9];
  assign gowinLut_103_I0 = _zz_I0_1[10];
  assign gowinLut_103_I1 = AreaHazard_forward[10];
  assign gowinLut_104_I0 = _zz_I0_1[11];
  assign gowinLut_104_I1 = AreaHazard_forward[11];
  assign gowinLut_105_I0 = _zz_I0_1[12];
  assign gowinLut_105_I1 = AreaHazard_forward[12];
  assign gowinLut_106_I0 = _zz_I0_1[13];
  assign gowinLut_106_I1 = AreaHazard_forward[13];
  assign gowinLut_107_I0 = _zz_I0_1[14];
  assign gowinLut_107_I1 = AreaHazard_forward[14];
  assign gowinLut_108_I0 = _zz_I0_1[15];
  assign gowinLut_108_I1 = AreaHazard_forward[15];
  assign gowinLut_109_I0 = _zz_I0_1[16];
  assign gowinLut_109_I1 = AreaHazard_forward[16];
  assign gowinLut_110_I0 = _zz_I0_1[17];
  assign gowinLut_110_I1 = AreaHazard_forward[17];
  assign gowinLut_111_I0 = _zz_I0_1[18];
  assign gowinLut_111_I1 = AreaHazard_forward[18];
  assign gowinLut_112_I0 = _zz_I0_1[19];
  assign gowinLut_112_I1 = AreaHazard_forward[19];
  assign gowinLut_113_I0 = _zz_I0_1[20];
  assign gowinLut_113_I1 = AreaHazard_forward[20];
  assign gowinLut_114_I0 = _zz_I0_1[21];
  assign gowinLut_114_I1 = AreaHazard_forward[21];
  assign gowinLut_115_I0 = _zz_I0_1[22];
  assign gowinLut_115_I1 = AreaHazard_forward[22];
  assign gowinLut_116_I0 = _zz_I0_1[23];
  assign gowinLut_116_I1 = AreaHazard_forward[23];
  assign gowinLut_117_I0 = _zz_I0_1[24];
  assign gowinLut_117_I1 = AreaHazard_forward[24];
  assign gowinLut_118_I0 = _zz_I0_1[25];
  assign gowinLut_118_I1 = AreaHazard_forward[25];
  assign gowinLut_119_I0 = _zz_I0_1[26];
  assign gowinLut_119_I1 = AreaHazard_forward[26];
  assign gowinLut_120_I0 = _zz_I0_1[27];
  assign gowinLut_120_I1 = AreaHazard_forward[27];
  assign gowinLut_121_I0 = _zz_I0_1[28];
  assign gowinLut_121_I1 = AreaHazard_forward[28];
  assign gowinLut_122_I0 = _zz_I0_1[29];
  assign gowinLut_122_I1 = AreaHazard_forward[29];
  assign gowinLut_123_I0 = _zz_I0_1[30];
  assign gowinLut_123_I1 = AreaHazard_forward[30];
  assign gowinLut_124_I0 = _zz_I0_1[31];
  assign gowinLut_124_I1 = AreaHazard_forward[31];
  assign execute_RS1 = _zz_execute_RS1;
  assign AreaHazard_block1 = ((_zz_memHit0 && (! AreaHazard_ready)) && execute_RS1_USE);
  assign _zz_I2_1 = execute_INSTRUCTION[24 : 20];
  assign gowinLut_125_I0 = AreaHazard_rd[1];
  assign gowinLut_125_I1 = AreaHazard_rd[2];
  assign gowinLut_125_I2 = _zz_I2_1[1];
  assign gowinLut_125_I3 = _zz_I2_1[2];
  assign gowinLut_126_I0 = AreaHazard_rd[3];
  assign gowinLut_126_I1 = AreaHazard_rd[4];
  assign gowinLut_126_I2 = _zz_I2_1[3];
  assign gowinLut_126_I3 = _zz_I2_1[4];
  assign _zz_memHit1 = (AreaHazard_valid && ((gowinLut_125_F && gowinLut_126_F) && (AreaHazard_rd[0] == _zz_I2_1[0])));
  assign memHit1 = (_zz_memHit1 && AreaHazard_ready);
  assign gowinLut_127_I0 = _zz_I0[0];
  assign gowinLut_127_I1 = AreaHazard_forward[0];
  always @(*) begin
    _zz_execute_RS2[0] = gowinLut_127_F;
    _zz_execute_RS2[1] = gowinLut_128_F;
    _zz_execute_RS2[2] = gowinLut_129_F;
    _zz_execute_RS2[3] = gowinLut_130_F;
    _zz_execute_RS2[4] = gowinLut_131_F;
    _zz_execute_RS2[5] = gowinLut_132_F;
    _zz_execute_RS2[6] = gowinLut_133_F;
    _zz_execute_RS2[7] = gowinLut_134_F;
    _zz_execute_RS2[8] = gowinLut_135_F;
    _zz_execute_RS2[9] = gowinLut_136_F;
    _zz_execute_RS2[10] = gowinLut_137_F;
    _zz_execute_RS2[11] = gowinLut_138_F;
    _zz_execute_RS2[12] = gowinLut_139_F;
    _zz_execute_RS2[13] = gowinLut_140_F;
    _zz_execute_RS2[14] = gowinLut_141_F;
    _zz_execute_RS2[15] = gowinLut_142_F;
    _zz_execute_RS2[16] = gowinLut_143_F;
    _zz_execute_RS2[17] = gowinLut_144_F;
    _zz_execute_RS2[18] = gowinLut_145_F;
    _zz_execute_RS2[19] = gowinLut_146_F;
    _zz_execute_RS2[20] = gowinLut_147_F;
    _zz_execute_RS2[21] = gowinLut_148_F;
    _zz_execute_RS2[22] = gowinLut_149_F;
    _zz_execute_RS2[23] = gowinLut_150_F;
    _zz_execute_RS2[24] = gowinLut_151_F;
    _zz_execute_RS2[25] = gowinLut_152_F;
    _zz_execute_RS2[26] = gowinLut_153_F;
    _zz_execute_RS2[27] = gowinLut_154_F;
    _zz_execute_RS2[28] = gowinLut_155_F;
    _zz_execute_RS2[29] = gowinLut_156_F;
    _zz_execute_RS2[30] = gowinLut_157_F;
    _zz_execute_RS2[31] = gowinLut_158_F;
  end

  assign gowinLut_128_I0 = _zz_I0[1];
  assign gowinLut_128_I1 = AreaHazard_forward[1];
  assign gowinLut_129_I0 = _zz_I0[2];
  assign gowinLut_129_I1 = AreaHazard_forward[2];
  assign gowinLut_130_I0 = _zz_I0[3];
  assign gowinLut_130_I1 = AreaHazard_forward[3];
  assign gowinLut_131_I0 = _zz_I0[4];
  assign gowinLut_131_I1 = AreaHazard_forward[4];
  assign gowinLut_132_I0 = _zz_I0[5];
  assign gowinLut_132_I1 = AreaHazard_forward[5];
  assign gowinLut_133_I0 = _zz_I0[6];
  assign gowinLut_133_I1 = AreaHazard_forward[6];
  assign gowinLut_134_I0 = _zz_I0[7];
  assign gowinLut_134_I1 = AreaHazard_forward[7];
  assign gowinLut_135_I0 = _zz_I0[8];
  assign gowinLut_135_I1 = AreaHazard_forward[8];
  assign gowinLut_136_I0 = _zz_I0[9];
  assign gowinLut_136_I1 = AreaHazard_forward[9];
  assign gowinLut_137_I0 = _zz_I0[10];
  assign gowinLut_137_I1 = AreaHazard_forward[10];
  assign gowinLut_138_I0 = _zz_I0[11];
  assign gowinLut_138_I1 = AreaHazard_forward[11];
  assign gowinLut_139_I0 = _zz_I0[12];
  assign gowinLut_139_I1 = AreaHazard_forward[12];
  assign gowinLut_140_I0 = _zz_I0[13];
  assign gowinLut_140_I1 = AreaHazard_forward[13];
  assign gowinLut_141_I0 = _zz_I0[14];
  assign gowinLut_141_I1 = AreaHazard_forward[14];
  assign gowinLut_142_I0 = _zz_I0[15];
  assign gowinLut_142_I1 = AreaHazard_forward[15];
  assign gowinLut_143_I0 = _zz_I0[16];
  assign gowinLut_143_I1 = AreaHazard_forward[16];
  assign gowinLut_144_I0 = _zz_I0[17];
  assign gowinLut_144_I1 = AreaHazard_forward[17];
  assign gowinLut_145_I0 = _zz_I0[18];
  assign gowinLut_145_I1 = AreaHazard_forward[18];
  assign gowinLut_146_I0 = _zz_I0[19];
  assign gowinLut_146_I1 = AreaHazard_forward[19];
  assign gowinLut_147_I0 = _zz_I0[20];
  assign gowinLut_147_I1 = AreaHazard_forward[20];
  assign gowinLut_148_I0 = _zz_I0[21];
  assign gowinLut_148_I1 = AreaHazard_forward[21];
  assign gowinLut_149_I0 = _zz_I0[22];
  assign gowinLut_149_I1 = AreaHazard_forward[22];
  assign gowinLut_150_I0 = _zz_I0[23];
  assign gowinLut_150_I1 = AreaHazard_forward[23];
  assign gowinLut_151_I0 = _zz_I0[24];
  assign gowinLut_151_I1 = AreaHazard_forward[24];
  assign gowinLut_152_I0 = _zz_I0[25];
  assign gowinLut_152_I1 = AreaHazard_forward[25];
  assign gowinLut_153_I0 = _zz_I0[26];
  assign gowinLut_153_I1 = AreaHazard_forward[26];
  assign gowinLut_154_I0 = _zz_I0[27];
  assign gowinLut_154_I1 = AreaHazard_forward[27];
  assign gowinLut_155_I0 = _zz_I0[28];
  assign gowinLut_155_I1 = AreaHazard_forward[28];
  assign gowinLut_156_I0 = _zz_I0[29];
  assign gowinLut_156_I1 = AreaHazard_forward[29];
  assign gowinLut_157_I0 = _zz_I0[30];
  assign gowinLut_157_I1 = AreaHazard_forward[30];
  assign gowinLut_158_I0 = _zz_I0[31];
  assign gowinLut_158_I1 = AreaHazard_forward[31];
  assign execute_RS2 = _zz_execute_RS2;
  assign AreaHazard_block2 = ((_zz_memHit1 && (! AreaHazard_ready)) && execute_RS2_USE);
  assign rawStall = (execute_arbitration_isValid && (AreaHazard_block1 || AreaHazard_block2));
  assign execute_AreaBranch_push = (execute_arbitration_isFiring && (((execute_INSTRUCTION[6 : 0] == 7'h6f) || (execute_INSTRUCTION[6 : 0] == 7'h67)) && ((execute_INSTRUCTION[11 : 7] == 5'h01) || (execute_INSTRUCTION[11 : 7] == 5'h05))));
  assign execute_AreaBranch_decRet = ((((decode_INSTRUCTION[6 : 0] == 7'h67) && (decode_INSTRUCTION[11 : 7] == 5'h0)) && ((decode_INSTRUCTION[19 : 15] == 5'h01) || (decode_INSTRUCTION[19 : 15] == 5'h05))) && (decode_INSTRUCTION[31 : 20] == 12'h0));
  assign when_AreaFetch_l40 = (! execute_arbitration_isStuck);
  assign execute_AreaBranch_pop = (execute_arbitration_isFiring && execute_AreaBranch_exRet);
  assign _zz_AreaFetch_decodePrediction_cmd_hadBranch = ((_zz_AreaFetch_decodePrediction_cmd_hadBranch_1 && execute_AreaBranch_decRet) && (! (execute_arbitration_isValid && ((((execute_INSTRUCTION[6 : 0] == 7'h6f) || (execute_INSTRUCTION[6 : 0] == 7'h67)) && ((execute_INSTRUCTION[11 : 7] == 5'h01) || (execute_INSTRUCTION[11 : 7] == 5'h05))) || execute_AreaBranch_exRet))));
  assign when_AreaFetch_l56 = (! execute_arbitration_isStuck);
  assign execute_AreaBranch_f = execute_INSTRUCTION[14 : 12];
  assign execute_AreaBranch_equal = (! (|execute_LOGIC_DATA));
  assign execute_AreaBranch_compare = ((((! execute_AreaBranch_f[2]) && (! execute_AreaBranch_f[1])) ? execute_AreaBranch_equal : execute_SRC_LESS) ^ (execute_AreaBranch_f[0] && (execute_AreaBranch_f[2] || (! execute_AreaBranch_f[1]))));
  assign execute_AreaBranch_taken = (((execute_BRANCH_CTRL == BranchCtrlEnum_JAL) || (execute_BRANCH_CTRL == BranchCtrlEnum_JALR)) || ((execute_BRANCH_CTRL == BranchCtrlEnum_B) && execute_AreaBranch_compare));
  assign execute_AreaBranch_misaligned = 1'b0;
  assign gowinLut_159_I0 = execute_RS1[1];
  assign gowinLut_159_I1 = execute_RS1[2];
  assign gowinLut_159_I2 = _zz_AreaFetch_rasOrTrap[1];
  assign gowinLut_159_I3 = _zz_AreaFetch_rasOrTrap[2];
  assign gowinLut_160_I0 = execute_RS1[3];
  assign gowinLut_160_I1 = execute_RS1[4];
  assign gowinLut_160_I2 = _zz_AreaFetch_rasOrTrap[3];
  assign gowinLut_160_I3 = _zz_AreaFetch_rasOrTrap[4];
  assign gowinLut_161_I0 = execute_RS1[5];
  assign gowinLut_161_I1 = execute_RS1[6];
  assign gowinLut_161_I2 = _zz_AreaFetch_rasOrTrap[5];
  assign gowinLut_161_I3 = _zz_AreaFetch_rasOrTrap[6];
  assign gowinLut_162_I0 = execute_RS1[7];
  assign gowinLut_162_I1 = execute_RS1[8];
  assign gowinLut_162_I2 = _zz_AreaFetch_rasOrTrap[7];
  assign gowinLut_162_I3 = _zz_AreaFetch_rasOrTrap[8];
  assign gowinLut_163_I0 = execute_RS1[9];
  assign gowinLut_163_I1 = execute_RS1[10];
  assign gowinLut_163_I2 = _zz_AreaFetch_rasOrTrap[9];
  assign gowinLut_163_I3 = _zz_AreaFetch_rasOrTrap[10];
  assign gowinLut_164_I0 = execute_RS1[11];
  assign gowinLut_164_I1 = execute_RS1[12];
  assign gowinLut_164_I2 = _zz_AreaFetch_rasOrTrap[11];
  assign gowinLut_164_I3 = _zz_AreaFetch_rasOrTrap[12];
  assign execute_AreaBranch_rasCorrect = (((((gowinLut_159_F && gowinLut_160_F) && gowinLut_161_F) && gowinLut_162_F) && gowinLut_163_F) && gowinLut_164_F);
  assign AreaBranch_jumpInterface_valid = ((execute_arbitration_isValid && execute_BRANCH_DO) && (! execute_arbitration_isStuckByOthers));
  assign AreaBranch_jumpInterface_payload = execute_BRANCH_CALC;
  assign AreaFetch_decodePrediction_rsp_wasWrong = AreaBranch_jumpInterface_valid;
  assign execute_AreaMul_op = execute_INSTRUCTION[13 : 12];
  assign execute_AreaMul_active = (execute_SHIFT_CTRL != ShiftCtrlEnum_DISABLE_1);
  assign execute_AreaMul_left = (! execute_INSTRUCTION[14]);
  assign execute_AreaMul_amount = execute_SRC2[4 : 0];
  assign execute_AreaMul_index = (execute_AreaMul_left ? execute_AreaMul_amount : _zz_execute_AreaMul_index);
  assign execute_AreaMul_row = (8'h01 <<< execute_AreaMul_index[4 : 2]);
  assign execute_AreaMul_col = (4'b0001 <<< execute_AreaMul_index[1 : 0]);
  assign execute_AreaMul_enabledCol = (execute_AreaMul_active ? execute_AreaMul_col : 4'b0000);
  assign execute_AreaMul_zeroShift = (execute_AreaMul_row[0] && execute_AreaMul_col[0]);
  always @(*) begin
    execute_AreaMul_factor[0] = (execute_IS_MUL ? execute_RS2[0] : ((! execute_AreaMul_active) || execute_AreaMul_zeroShift));
    execute_AreaMul_factor[1] = gowinLut_165_F;
    execute_AreaMul_factor[2] = gowinLut_166_F;
    execute_AreaMul_factor[3] = gowinLut_167_F;
    execute_AreaMul_factor[4] = gowinLut_168_F;
    execute_AreaMul_factor[5] = gowinLut_169_F;
    execute_AreaMul_factor[6] = gowinLut_170_F;
    execute_AreaMul_factor[7] = gowinLut_171_F;
    execute_AreaMul_factor[8] = gowinLut_172_F;
    execute_AreaMul_factor[9] = gowinLut_173_F;
    execute_AreaMul_factor[10] = gowinLut_174_F;
    execute_AreaMul_factor[11] = gowinLut_175_F;
    execute_AreaMul_factor[12] = gowinLut_176_F;
    execute_AreaMul_factor[13] = gowinLut_177_F;
    execute_AreaMul_factor[14] = gowinLut_178_F;
    execute_AreaMul_factor[15] = gowinLut_179_F;
    execute_AreaMul_factor[16] = gowinLut_180_F;
    execute_AreaMul_factor[17] = gowinLut_181_F;
    execute_AreaMul_factor[18] = gowinLut_182_F;
    execute_AreaMul_factor[19] = gowinLut_183_F;
    execute_AreaMul_factor[20] = gowinLut_184_F;
    execute_AreaMul_factor[21] = gowinLut_185_F;
    execute_AreaMul_factor[22] = gowinLut_186_F;
    execute_AreaMul_factor[23] = gowinLut_187_F;
    execute_AreaMul_factor[24] = gowinLut_188_F;
    execute_AreaMul_factor[25] = gowinLut_189_F;
    execute_AreaMul_factor[26] = gowinLut_190_F;
    execute_AreaMul_factor[27] = gowinLut_191_F;
    execute_AreaMul_factor[28] = gowinLut_192_F;
    execute_AreaMul_factor[29] = gowinLut_193_F;
    execute_AreaMul_factor[30] = gowinLut_194_F;
    execute_AreaMul_factor[31] = gowinLut_195_F;
  end

  assign gowinLut_165_I0 = execute_AreaMul_row[0];
  assign gowinLut_165_I1 = execute_AreaMul_enabledCol[1];
  assign gowinLut_165_I2 = execute_RS2[1];
  assign gowinLut_165_I3 = (! execute_IS_MUL);
  assign gowinLut_166_I0 = execute_AreaMul_row[0];
  assign gowinLut_166_I1 = execute_AreaMul_enabledCol[2];
  assign gowinLut_166_I2 = execute_RS2[2];
  assign gowinLut_166_I3 = (! execute_IS_MUL);
  assign gowinLut_167_I0 = execute_AreaMul_row[0];
  assign gowinLut_167_I1 = execute_AreaMul_enabledCol[3];
  assign gowinLut_167_I2 = execute_RS2[3];
  assign gowinLut_167_I3 = (! execute_IS_MUL);
  assign gowinLut_168_I0 = execute_AreaMul_row[1];
  assign gowinLut_168_I1 = execute_AreaMul_enabledCol[0];
  assign gowinLut_168_I2 = execute_RS2[4];
  assign gowinLut_168_I3 = (! execute_IS_MUL);
  assign gowinLut_169_I0 = execute_AreaMul_row[1];
  assign gowinLut_169_I1 = execute_AreaMul_enabledCol[1];
  assign gowinLut_169_I2 = execute_RS2[5];
  assign gowinLut_169_I3 = (! execute_IS_MUL);
  assign gowinLut_170_I0 = execute_AreaMul_row[1];
  assign gowinLut_170_I1 = execute_AreaMul_enabledCol[2];
  assign gowinLut_170_I2 = execute_RS2[6];
  assign gowinLut_170_I3 = (! execute_IS_MUL);
  assign gowinLut_171_I0 = execute_AreaMul_row[1];
  assign gowinLut_171_I1 = execute_AreaMul_enabledCol[3];
  assign gowinLut_171_I2 = execute_RS2[7];
  assign gowinLut_171_I3 = (! execute_IS_MUL);
  assign gowinLut_172_I0 = execute_AreaMul_row[2];
  assign gowinLut_172_I1 = execute_AreaMul_enabledCol[0];
  assign gowinLut_172_I2 = execute_RS2[8];
  assign gowinLut_172_I3 = (! execute_IS_MUL);
  assign gowinLut_173_I0 = execute_AreaMul_row[2];
  assign gowinLut_173_I1 = execute_AreaMul_enabledCol[1];
  assign gowinLut_173_I2 = execute_RS2[9];
  assign gowinLut_173_I3 = (! execute_IS_MUL);
  assign gowinLut_174_I0 = execute_AreaMul_row[2];
  assign gowinLut_174_I1 = execute_AreaMul_enabledCol[2];
  assign gowinLut_174_I2 = execute_RS2[10];
  assign gowinLut_174_I3 = (! execute_IS_MUL);
  assign gowinLut_175_I0 = execute_AreaMul_row[2];
  assign gowinLut_175_I1 = execute_AreaMul_enabledCol[3];
  assign gowinLut_175_I2 = execute_RS2[11];
  assign gowinLut_175_I3 = (! execute_IS_MUL);
  assign gowinLut_176_I0 = execute_AreaMul_row[3];
  assign gowinLut_176_I1 = execute_AreaMul_enabledCol[0];
  assign gowinLut_176_I2 = execute_RS2[12];
  assign gowinLut_176_I3 = (! execute_IS_MUL);
  assign gowinLut_177_I0 = execute_AreaMul_row[3];
  assign gowinLut_177_I1 = execute_AreaMul_enabledCol[1];
  assign gowinLut_177_I2 = execute_RS2[13];
  assign gowinLut_177_I3 = (! execute_IS_MUL);
  assign gowinLut_178_I0 = execute_AreaMul_row[3];
  assign gowinLut_178_I1 = execute_AreaMul_enabledCol[2];
  assign gowinLut_178_I2 = execute_RS2[14];
  assign gowinLut_178_I3 = (! execute_IS_MUL);
  assign gowinLut_179_I0 = execute_AreaMul_row[3];
  assign gowinLut_179_I1 = execute_AreaMul_enabledCol[3];
  assign gowinLut_179_I2 = execute_RS2[15];
  assign gowinLut_179_I3 = (! execute_IS_MUL);
  assign gowinLut_180_I0 = execute_AreaMul_row[4];
  assign gowinLut_180_I1 = execute_AreaMul_enabledCol[0];
  assign gowinLut_180_I2 = execute_RS2[16];
  assign gowinLut_180_I3 = (! execute_IS_MUL);
  assign gowinLut_181_I0 = execute_AreaMul_row[4];
  assign gowinLut_181_I1 = execute_AreaMul_enabledCol[1];
  assign gowinLut_181_I2 = execute_RS2[17];
  assign gowinLut_181_I3 = (! execute_IS_MUL);
  assign gowinLut_182_I0 = execute_AreaMul_row[4];
  assign gowinLut_182_I1 = execute_AreaMul_enabledCol[2];
  assign gowinLut_182_I2 = execute_RS2[18];
  assign gowinLut_182_I3 = (! execute_IS_MUL);
  assign gowinLut_183_I0 = execute_AreaMul_row[4];
  assign gowinLut_183_I1 = execute_AreaMul_enabledCol[3];
  assign gowinLut_183_I2 = execute_RS2[19];
  assign gowinLut_183_I3 = (! execute_IS_MUL);
  assign gowinLut_184_I0 = execute_AreaMul_row[5];
  assign gowinLut_184_I1 = execute_AreaMul_enabledCol[0];
  assign gowinLut_184_I2 = execute_RS2[20];
  assign gowinLut_184_I3 = (! execute_IS_MUL);
  assign gowinLut_185_I0 = execute_AreaMul_row[5];
  assign gowinLut_185_I1 = execute_AreaMul_enabledCol[1];
  assign gowinLut_185_I2 = execute_RS2[21];
  assign gowinLut_185_I3 = (! execute_IS_MUL);
  assign gowinLut_186_I0 = execute_AreaMul_row[5];
  assign gowinLut_186_I1 = execute_AreaMul_enabledCol[2];
  assign gowinLut_186_I2 = execute_RS2[22];
  assign gowinLut_186_I3 = (! execute_IS_MUL);
  assign gowinLut_187_I0 = execute_AreaMul_row[5];
  assign gowinLut_187_I1 = execute_AreaMul_enabledCol[3];
  assign gowinLut_187_I2 = execute_RS2[23];
  assign gowinLut_187_I3 = (! execute_IS_MUL);
  assign gowinLut_188_I0 = execute_AreaMul_row[6];
  assign gowinLut_188_I1 = execute_AreaMul_enabledCol[0];
  assign gowinLut_188_I2 = execute_RS2[24];
  assign gowinLut_188_I3 = (! execute_IS_MUL);
  assign gowinLut_189_I0 = execute_AreaMul_row[6];
  assign gowinLut_189_I1 = execute_AreaMul_enabledCol[1];
  assign gowinLut_189_I2 = execute_RS2[25];
  assign gowinLut_189_I3 = (! execute_IS_MUL);
  assign gowinLut_190_I0 = execute_AreaMul_row[6];
  assign gowinLut_190_I1 = execute_AreaMul_enabledCol[2];
  assign gowinLut_190_I2 = execute_RS2[26];
  assign gowinLut_190_I3 = (! execute_IS_MUL);
  assign gowinLut_191_I0 = execute_AreaMul_row[6];
  assign gowinLut_191_I1 = execute_AreaMul_enabledCol[3];
  assign gowinLut_191_I2 = execute_RS2[27];
  assign gowinLut_191_I3 = (! execute_IS_MUL);
  assign gowinLut_192_I0 = execute_AreaMul_row[7];
  assign gowinLut_192_I1 = execute_AreaMul_enabledCol[0];
  assign gowinLut_192_I2 = execute_RS2[28];
  assign gowinLut_192_I3 = (! execute_IS_MUL);
  assign gowinLut_193_I0 = execute_AreaMul_row[7];
  assign gowinLut_193_I1 = execute_AreaMul_enabledCol[1];
  assign gowinLut_193_I2 = execute_RS2[29];
  assign gowinLut_193_I3 = (! execute_IS_MUL);
  assign gowinLut_194_I0 = execute_AreaMul_row[7];
  assign gowinLut_194_I1 = execute_AreaMul_enabledCol[2];
  assign gowinLut_194_I2 = execute_RS2[30];
  assign gowinLut_194_I3 = (! execute_IS_MUL);
  assign gowinLut_195_I0 = execute_AreaMul_row[7];
  assign gowinLut_195_I1 = execute_AreaMul_enabledCol[3];
  assign gowinLut_195_I2 = execute_RS2[31];
  assign gowinLut_195_I3 = (! execute_IS_MUL);
  assign execute_AreaMul_unit_arithmetic = execute_INSTRUCTION[30];
  assign execute_AreaMul_unit_advance = (! memory_arbitration_isStuck);
  assign when_AreaPipeline_l42 = (! execute_arbitration_isStuck);
  assign AreaPipeline_zimm = ((execute_INSTRUCTION[14] && execute_INSTRUCTION[6]) && execute_INSTRUCTION[4]);
  assign _zz_execute_SRC1_CTRL_1 = {(((! execute_INSTRUCTION[4]) && execute_INSTRUCTION[2]) || AreaPipeline_zimm),(((! execute_INSTRUCTION[6]) && execute_INSTRUCTION[2]) || AreaPipeline_zimm)};
  assign _zz_execute_SRC1_CTRL = _zz_execute_SRC1_CTRL_1;
  assign _zz_execute_SRC2_CTRL_1 = {(execute_INSTRUCTION[2] || (execute_INSTRUCTION[6 : 4] == 3'b010)),(execute_INSTRUCTION[2] || (! execute_INSTRUCTION[5]))};
  assign _zz_execute_SRC2_CTRL = _zz_execute_SRC2_CTRL_1;
  assign AreaPipeline_sub = ((((execute_INSTRUCTION & 32'h00000044) == 32'h00000040) || ((execute_INSTRUCTION & 32'h00002014) == 32'h00002010)) || ((execute_INSTRUCTION & 32'h40004034) == 32'h40000030));
  assign _zz_execute_ALU_CTRL_1 = {(((execute_INSTRUCTION & 32'h00006004) == 32'h00006000) || ((execute_INSTRUCTION & 32'h00005004) == 32'h00004000)),((execute_INSTRUCTION & 32'h00006004) == 32'h00002000)};
  assign _zz_execute_ALU_CTRL = _zz_execute_ALU_CTRL_1;
  assign _zz_execute_ALU_BITWISE_CTRL_1 = {execute_INSTRUCTION[12],(execute_INSTRUCTION[13 : 12] == 2'b10)};
  assign _zz_execute_ALU_BITWISE_CTRL = _zz_execute_ALU_BITWISE_CTRL_1;
  assign _zz_execute_BRANCH_CTRL_1 = {((execute_INSTRUCTION[6] && execute_INSTRUCTION[3]) || ((execute_INSTRUCTION & 32'h0000001c) == 32'h00000004)),((execute_INSTRUCTION & 32'h00000058) == 32'h00000040)};
  assign _zz_execute_BRANCH_CTRL = _zz_execute_BRANCH_CTRL_1;
  assign _zz_execute_SHIFT_CTRL_1 = {((execute_INSTRUCTION & 32'h00007054) == 32'h00005010),(((execute_INSTRUCTION & 32'h40003054) == 32'h40001010) || ((execute_INSTRUCTION & 32'h02007054) == 32'h00001010))};
  assign _zz_execute_SHIFT_CTRL = _zz_execute_SHIFT_CTRL_1;
  assign AreaPipeline_accept = (! execute_arbitration_isStuck);
  assign _zz_execute_ENV_CTRL_2 = _zz_execute_ENV_CTRL_1;
  assign _zz_execute_ENV_CTRL = _zz_execute_ENV_CTRL_2;
  assign AreaPipeline_opcode = execute_INSTRUCTION[6 : 0];
  assign AreaPipeline_integer = (((((AreaPipeline_opcode == 7'h13) || ((AreaPipeline_opcode == 7'h33) && (! execute_INSTRUCTION[25]))) && (execute_INSTRUCTION[13 : 12] != 2'b01)) || (AreaPipeline_opcode == 7'h37)) || (AreaPipeline_opcode == 7'h17));
  assign AreaPipeline_advance = (! memory_arbitration_isStuck);
  assign AreaPipeline_ret = (execute_ENV_CTRL == EnvCtrlEnum_XRET);
  assign _zz_memory_ENV_CTRL_1 = AreaPipeline_ret_regNextWhen;
  assign _zz_memory_ENV_CTRL = _zz_memory_ENV_CTRL_1;
  assign when_DebugPlugin_l238 = (DebugPlugin_haltIt && (! DebugPlugin_isPipBusy));
  assign DebugPlugin_allowEBreak = (DebugPlugin_debugUsed && (! DebugPlugin_disableEbreak));
  always @(*) begin
    debug_bus_cmd_ready = 1'b1;
    if(debug_bus_cmd_valid) begin
      case(switch_DebugPlugin_l280)
        6'h01 : begin
          if(debug_bus_cmd_payload_wr) begin
            debug_bus_cmd_ready = DebugPlugin_injectionPort_ready;
          end
        end
        default : begin
        end
      endcase
    end
  end

  always @(*) begin
    debug_bus_rsp_data = DebugPlugin_busReadDataReg;
    if(when_DebugPlugin_l257) begin
      debug_bus_rsp_data[0] = DebugPlugin_resetIt;
      debug_bus_rsp_data[1] = DebugPlugin_haltIt;
      debug_bus_rsp_data[2] = DebugPlugin_isPipBusy;
      debug_bus_rsp_data[3] = DebugPlugin_haltedByBreak;
      debug_bus_rsp_data[4] = DebugPlugin_stepIt;
    end
  end

  assign when_DebugPlugin_l257 = (! _zz_when_DebugPlugin_l257);
  always @(*) begin
    DebugPlugin_injectionPort_valid = 1'b0;
    if(debug_bus_cmd_valid) begin
      case(switch_DebugPlugin_l280)
        6'h01 : begin
          if(debug_bus_cmd_payload_wr) begin
            DebugPlugin_injectionPort_valid = 1'b1;
          end
        end
        default : begin
        end
      endcase
    end
  end

  assign DebugPlugin_injectionPort_payload = debug_bus_cmd_payload_data;
  assign switch_DebugPlugin_l280 = debug_bus_cmd_payload_address[7 : 2];
  assign when_DebugPlugin_l284 = debug_bus_cmd_payload_data[16];
  assign when_DebugPlugin_l284_1 = debug_bus_cmd_payload_data[24];
  assign when_DebugPlugin_l285 = debug_bus_cmd_payload_data[17];
  assign when_DebugPlugin_l285_1 = debug_bus_cmd_payload_data[25];
  assign when_DebugPlugin_l286 = debug_bus_cmd_payload_data[25];
  assign when_DebugPlugin_l287 = debug_bus_cmd_payload_data[25];
  assign when_DebugPlugin_l288 = debug_bus_cmd_payload_data[18];
  assign when_DebugPlugin_l288_1 = debug_bus_cmd_payload_data[26];
  assign when_DebugPlugin_l308 = (execute_arbitration_isValid && execute_DO_EBREAK);
  assign when_DebugPlugin_l311 = ((|memory_arbitration_isValid) == 1'b0);
  assign when_DebugPlugin_l324 = (DebugPlugin_stepIt && AreaFetch_incomingInstruction);
  assign debug_resetOut = DebugPlugin_resetIt_regNext;
  assign when_DebugPlugin_l344 = (DebugPlugin_haltIt || DebugPlugin_stepIt);
  assign when_Pipeline_l124 = (! execute_arbitration_isStuck);
  assign when_Pipeline_l124_1 = (! memory_arbitration_isStuck);
  assign when_Pipeline_l124_2 = (! memory_arbitration_isStuck);
  assign when_Pipeline_l124_3 = (! execute_arbitration_isStuck);
  assign when_Pipeline_l124_4 = (! memory_arbitration_isStuck);
  assign _zz_decode_SRC1_CTRL = _zz_decode_SRC1_CTRL_1;
  assign _zz_decode_SRC2_CTRL = _zz_decode_SRC2_CTRL_1;
  assign when_Pipeline_l124_5 = (! memory_arbitration_isStuck);
  assign _zz_decode_ENV_CTRL = _zz_decode_ENV_CTRL_1;
  assign _zz_decode_ALU_CTRL = _zz_decode_ALU_CTRL_1;
  assign _zz_decode_ALU_BITWISE_CTRL = _zz_decode_ALU_BITWISE_CTRL_1;
  assign _zz_decode_SHIFT_CTRL = _zz_decode_SHIFT_CTRL_1;
  assign _zz_decode_BRANCH_CTRL_1 = _zz_decode_BRANCH_CTRL;
  assign when_Pipeline_l124_6 = (! execute_arbitration_isStuck);
  assign when_Pipeline_l124_7 = (! memory_arbitration_isStuck);
  assign decode_arbitration_isFlushed = ((|{memory_arbitration_flushNext,execute_arbitration_flushNext}) || (|{memory_arbitration_flushIt,{execute_arbitration_flushIt,decode_arbitration_flushIt}}));
  assign execute_arbitration_isFlushed = ((|memory_arbitration_flushNext) || (|{memory_arbitration_flushIt,execute_arbitration_flushIt}));
  assign memory_arbitration_isFlushed = (1'b0 || (|memory_arbitration_flushIt));
  assign decode_arbitration_isStuckByOthers = (decode_arbitration_haltByOther || ((1'b0 || execute_arbitration_isStuck) || memory_arbitration_isStuck));
  assign decode_arbitration_isStuck = (decode_arbitration_haltItself || decode_arbitration_isStuckByOthers);
  assign decode_arbitration_isMoving = ((! decode_arbitration_isStuck) && (! decode_arbitration_removeIt));
  assign decode_arbitration_isFiring = ((decode_arbitration_isValid && (! decode_arbitration_isStuck)) && (! decode_arbitration_removeIt));
  assign execute_arbitration_isStuckByOthers = (execute_arbitration_haltByOther || (1'b0 || memory_arbitration_isStuck));
  assign execute_arbitration_isStuck = (execute_arbitration_haltItself || execute_arbitration_isStuckByOthers);
  assign execute_arbitration_isMoving = ((! execute_arbitration_isStuck) && (! execute_arbitration_removeIt));
  assign execute_arbitration_isFiring = ((execute_arbitration_isValid && (! execute_arbitration_isStuck)) && (! execute_arbitration_removeIt));
  assign memory_arbitration_isStuckByOthers = (memory_arbitration_haltByOther || 1'b0);
  assign memory_arbitration_isStuck = (memory_arbitration_haltItself || memory_arbitration_isStuckByOthers);
  assign memory_arbitration_isMoving = ((! memory_arbitration_isStuck) && (! memory_arbitration_removeIt));
  assign memory_arbitration_isFiring = ((memory_arbitration_isValid && (! memory_arbitration_isStuck)) && (! memory_arbitration_removeIt));
  assign when_Pipeline_l151 = ((! execute_arbitration_isStuck) || execute_arbitration_removeIt);
  assign when_Pipeline_l154 = ((! decode_arbitration_isStuck) && (! decode_arbitration_removeIt));
  assign when_Pipeline_l151_1 = ((! memory_arbitration_isStuck) || memory_arbitration_removeIt);
  assign when_Pipeline_l154_1 = ((! execute_arbitration_isStuck) && (! execute_arbitration_removeIt));
  always @(*) begin
    AreaCsr_csrMapping_readDataInit = 32'h0;
    case(execute_AreaCsr_csrAddress)
      12'h300 : begin
        AreaCsr_csrMapping_readDataInit[7 : 7] = AreaCsr_mstatus_MPIE;
        AreaCsr_csrMapping_readDataInit[3 : 3] = AreaCsr_mstatus_MIE;
        AreaCsr_csrMapping_readDataInit[12 : 11] = AreaCsr_mstatus_MPP;
      end
      12'h344 : begin
        AreaCsr_csrMapping_readDataInit[11 : 11] = AreaCsr_mip_MEIP;
        AreaCsr_csrMapping_readDataInit[7 : 7] = AreaCsr_mip_MTIP;
        AreaCsr_csrMapping_readDataInit[3 : 3] = AreaCsr_mip_MSIP;
      end
      12'h304 : begin
        AreaCsr_csrMapping_readDataInit[11 : 11] = AreaCsr_mie_MEIE;
        AreaCsr_csrMapping_readDataInit[7 : 7] = AreaCsr_mie_MTIE;
        AreaCsr_csrMapping_readDataInit[3 : 3] = AreaCsr_mie_MSIE;
      end
      12'h342 : begin
        AreaCsr_csrMapping_readDataInit[31 : 31] = AreaCsr_mcause_interrupt;
        AreaCsr_csrMapping_readDataInit[3 : 0] = AreaCsr_mcause_exceptionCode;
      end
      default : begin
      end
    endcase
  end

  assign switch_CsrPlugin_l1031 = AreaCsr_csrMapping_writeDataSignal[12 : 11];
  assign when_CsrPlugin_l1702 = ((execute_arbitration_isValid && execute_IS_CSR) && (({execute_AreaCsr_csrAddress[11 : 2],2'b00} == 12'h3a0) || ({execute_AreaCsr_csrAddress[11 : 4],4'b0000} == 12'h3b0)));
  assign _zz_when_CsrPlugin_l1709 = (execute_AreaCsr_csrAddress & 12'hf60);
  assign when_CsrPlugin_l1709 = (((execute_arbitration_isValid && execute_IS_CSR) && (5'h03 <= execute_AreaCsr_csrAddress[4 : 0])) && (((_zz_when_CsrPlugin_l1709 == 12'hb00) || (((_zz_when_CsrPlugin_l1709 == 12'hc00) && (! execute_AreaCsr_writeInstruction)) && (CsrPlugin_privilege == 2'b11))) || ((execute_AreaCsr_csrAddress & 12'hfe0) == 12'h320)));
  always @(*) begin
    when_CsrPlugin_l1719 = AreaCsr_csrMapping_doForceFailCsr;
    if(when_CsrPlugin_l1717) begin
      when_CsrPlugin_l1719 = 1'b1;
    end
  end

  assign when_CsrPlugin_l1717 = (CsrPlugin_privilege < execute_AreaCsr_csrAddress[9 : 8]);
  assign when_CsrPlugin_l1725 = ((! execute_arbitration_isValid) || (! execute_IS_CSR));
  assign _zz_io_debugPc = _zz__zz_io_debugPc[15 : 0];
  always @(posedge io_mainClk or posedge resetCtrl_systemReset) begin
    if(resetCtrl_systemReset) begin
      AreaFetch_fetchPc_pcReg <= 32'h0;
      AreaFetch_fetchPc_correctionReg <= 1'b0;
      AreaFetch_fetchPc_booted <= 1'b0;
      AreaFetch_fetchPc_inc <= 1'b0;
      _zz_AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_valid <= 1'b0;
      AreaFetch_injector_nextPcCalc_valids_0 <= 1'b0;
      AreaFetch_injector_nextPcCalc_valids_1 <= 1'b0;
      AreaFetch_injector_nextPcCalc_valids_2 <= 1'b0;
      _zz_AreaFetch_rasOrTrap <= 13'h0;
      AreaCsr_mstatus_MIE <= 1'b0;
      AreaCsr_mstatus_MPIE <= 1'b0;
      AreaCsr_mstatus_MPP <= 2'b11;
      AreaCsr_mie_MEIE <= 1'b0;
      AreaCsr_mie_MTIE <= 1'b0;
      AreaCsr_mie_MSIE <= 1'b0;
      AreaCsr_mcycle <= 64'h0;
      AreaCsr_minstret <= 64'h0;
      AreaCsr_interrupt_valid <= 1'b0;
      AreaCsr_pipelineLiberator_pcValids_0 <= 1'b0;
      AreaCsr_pipelineLiberator_pcValids_1 <= 1'b0;
      AreaCsr_hadException <= 1'b0;
      execute_AreaCsr_wfiWake <= 1'b0;
      _zz_AreaFetch_decodePrediction_cmd_hadBranch_1 <= 1'b0;
      execute_AreaBranch_rasPred <= 1'b0;
      execute_arbitration_isValid <= 1'b0;
      memory_arbitration_isValid <= 1'b0;
    end else begin
      if(AreaFetch_fetchPc_correction) begin
        AreaFetch_fetchPc_correctionReg <= 1'b1;
      end
      if(AreaFetch_fetchPc_output_fire) begin
        AreaFetch_fetchPc_correctionReg <= 1'b0;
      end
      AreaFetch_fetchPc_booted <= 1'b1;
      if(when_Fetcher_l133) begin
        AreaFetch_fetchPc_inc <= 1'b0;
      end
      if(AreaFetch_fetchPc_output_fire) begin
        AreaFetch_fetchPc_inc <= 1'b1;
      end
      if(when_Fetcher_l133_1) begin
        AreaFetch_fetchPc_inc <= 1'b0;
      end
      if(when_Fetcher_l160) begin
        AreaFetch_fetchPc_pcReg <= AreaFetch_fetchPc_pc;
      end
      if(AreaFetch_iBusRsp_flush) begin
        _zz_AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_valid <= 1'b0;
      end
      if(AreaFetch_iBusRsp_stages_0_output_toEvent_ready) begin
        _zz_AreaFetch_iBusRsp_stages_0_output_toEvent_m2sPipe_valid <= (AreaFetch_iBusRsp_stages_0_output_toEvent_valid && (! 1'b0));
      end
      if(AreaFetch_fetchPc_flushed) begin
        AreaFetch_injector_nextPcCalc_valids_0 <= 1'b0;
      end
      if(when_Fetcher_l331) begin
        AreaFetch_injector_nextPcCalc_valids_0 <= 1'b1;
      end
      if(AreaFetch_fetchPc_flushed) begin
        AreaFetch_injector_nextPcCalc_valids_1 <= 1'b0;
      end
      if(when_Fetcher_l331_1) begin
        AreaFetch_injector_nextPcCalc_valids_1 <= AreaFetch_injector_nextPcCalc_valids_0;
      end
      if(AreaFetch_fetchPc_flushed) begin
        AreaFetch_injector_nextPcCalc_valids_1 <= 1'b0;
      end
      if(AreaFetch_fetchPc_flushed) begin
        AreaFetch_injector_nextPcCalc_valids_2 <= 1'b0;
      end
      if(when_Fetcher_l331_2) begin
        AreaFetch_injector_nextPcCalc_valids_2 <= AreaFetch_injector_nextPcCalc_valids_1;
      end
      if(AreaFetch_fetchPc_flushed) begin
        AreaFetch_injector_nextPcCalc_valids_2 <= 1'b0;
      end
      AreaCsr_mcycle <= (AreaCsr_mcycle + 64'h0000000000000001);
      if(memory_arbitration_isFiring) begin
        AreaCsr_minstret <= (AreaCsr_minstret + 64'h0000000000000001);
      end
      AreaCsr_interrupt_valid <= 1'b0;
      if(when_CsrPlugin_l1296) begin
        if(when_CsrPlugin_l1302) begin
          AreaCsr_interrupt_valid <= 1'b1;
        end
        if(when_CsrPlugin_l1302_1) begin
          AreaCsr_interrupt_valid <= 1'b1;
        end
        if(when_CsrPlugin_l1302_2) begin
          AreaCsr_interrupt_valid <= 1'b1;
        end
      end
      if(AreaCsr_pipelineLiberator_active) begin
        if(when_CsrPlugin_l1335) begin
          AreaCsr_pipelineLiberator_pcValids_0 <= 1'b1;
        end
        if(when_CsrPlugin_l1335_1) begin
          AreaCsr_pipelineLiberator_pcValids_1 <= AreaCsr_pipelineLiberator_pcValids_0;
        end
      end
      if(when_CsrPlugin_l1340) begin
        AreaCsr_pipelineLiberator_pcValids_0 <= 1'b0;
        AreaCsr_pipelineLiberator_pcValids_1 <= 1'b0;
      end
      if(AreaCsr_interruptJump) begin
        AreaCsr_interrupt_valid <= 1'b0;
      end
      AreaCsr_hadException <= AreaCsr_exception;
      if(when_CsrPlugin_l1390) begin
        if(when_CsrPlugin_l1398) begin
          case(AreaCsr_targetPrivilege)
            2'b11 : begin
              AreaCsr_mstatus_MIE <= 1'b0;
              AreaCsr_mstatus_MPIE <= AreaCsr_mstatus_MIE;
              AreaCsr_mstatus_MPP <= CsrPlugin_privilege;
            end
            default : begin
            end
          endcase
        end
      end
      if(when_CsrPlugin_l1456) begin
        case(switch_CsrPlugin_l1460)
          2'b11 : begin
            AreaCsr_mstatus_MPP <= 2'b00;
            AreaCsr_mstatus_MIE <= AreaCsr_mstatus_MPIE;
            AreaCsr_mstatus_MPIE <= 1'b1;
          end
          default : begin
          end
        endcase
      end
      execute_AreaCsr_wfiWake <= ((|{_zz_when_CsrPlugin_l1302_2,{_zz_when_CsrPlugin_l1302_1,_zz_when_CsrPlugin_l1302}}) || AreaCsr_thirdPartyWake);
      if(execute_AreaBranch_push) begin
        _zz_AreaFetch_rasOrTrap <= {execute_SRC_ADD_SUB[12 : 2],2'b00};
        _zz_AreaFetch_decodePrediction_cmd_hadBranch_1 <= 1'b1;
      end else begin
        if(execute_AreaBranch_pop) begin
          _zz_AreaFetch_decodePrediction_cmd_hadBranch_1 <= 1'b0;
        end
      end
      if(when_AreaFetch_l56) begin
        execute_AreaBranch_rasPred <= _zz_AreaFetch_decodePrediction_cmd_hadBranch;
      end
      if(when_Pipeline_l151) begin
        execute_arbitration_isValid <= 1'b0;
      end
      if(when_Pipeline_l154) begin
        execute_arbitration_isValid <= decode_arbitration_isValid;
      end
      if(when_Pipeline_l151_1) begin
        memory_arbitration_isValid <= 1'b0;
      end
      if(when_Pipeline_l154_1) begin
        memory_arbitration_isValid <= execute_arbitration_isValid;
      end
      case(execute_AreaCsr_csrAddress)
        12'h300 : begin
          if(execute_AreaCsr_writeEnable) begin
            AreaCsr_mstatus_MPIE <= AreaCsr_csrMapping_writeDataSignal[7];
            AreaCsr_mstatus_MIE <= AreaCsr_csrMapping_writeDataSignal[3];
            case(switch_CsrPlugin_l1031)
              2'b11 : begin
                AreaCsr_mstatus_MPP <= 2'b11;
              end
              default : begin
              end
            endcase
          end
        end
        12'h304 : begin
          if(execute_AreaCsr_writeEnable) begin
            AreaCsr_mie_MEIE <= AreaCsr_csrMapping_writeDataSignal[11];
            AreaCsr_mie_MTIE <= AreaCsr_csrMapping_writeDataSignal[7];
            AreaCsr_mie_MSIE <= AreaCsr_csrMapping_writeDataSignal[3];
          end
        end
        default : begin
        end
      endcase
    end
  end

  always @(posedge io_mainClk) begin
    AreaCsr_mip_MEIP <= externalInterrupt;
    AreaCsr_mip_MTIP <= timerInterrupt;
    AreaCsr_mip_MSIP <= softwareInterrupt;
    if(when_CsrPlugin_l1296) begin
      if(when_CsrPlugin_l1302) begin
        AreaCsr_interrupt_code <= 4'b0111;
        AreaCsr_interrupt_targetPrivilege <= 2'b11;
      end
      if(when_CsrPlugin_l1302_1) begin
        AreaCsr_interrupt_code <= 4'b0011;
        AreaCsr_interrupt_targetPrivilege <= 2'b11;
      end
      if(when_CsrPlugin_l1302_2) begin
        AreaCsr_interrupt_code <= 4'b1011;
        AreaCsr_interrupt_targetPrivilege <= 2'b11;
      end
    end
    if(when_CsrPlugin_l1390) begin
      if(when_CsrPlugin_l1398) begin
        case(AreaCsr_targetPrivilege)
          2'b11 : begin
            AreaCsr_mcause_interrupt <= (! AreaCsr_hadException);
            AreaCsr_mcause_exceptionCode <= AreaCsr_trapCause;
            AreaCsr_mepc <= decode_PC;
          end
          default : begin
          end
        endcase
      end
    end
    if(when_AreaFetch_l40) begin
      execute_AreaBranch_exRet <= execute_AreaBranch_decRet;
    end
    if(when_AreaPipeline_l42) begin
      AreaPipeline_saved <= AreaPipeline_di[31 : 2];
    end
    if(AreaPipeline_accept) begin
      _zz_execute_MEMORY_ENABLE <= ((AreaPipeline_di & 32'h00000058) == 32'h0);
    end
    if(AreaPipeline_accept) begin
      _zz_execute_ENV_CTRL_1 <= ((AreaPipeline_di & 32'h00103050) == 32'h00000050);
    end
    if(AreaPipeline_accept) begin
      _zz_execute_IS_CSR <= ((AreaPipeline_di[6] && AreaPipeline_di[4]) && (|AreaPipeline_di[13 : 12]));
    end
    if(AreaPipeline_advance) begin
      AreaPipeline_ret_regNextWhen <= AreaPipeline_ret;
    end
    if(AreaPipeline_advance) begin
      _zz_memory_MEMORY_ENABLE <= (execute_MEMORY_ENABLE && (! execute_MEMORY_STORE));
    end
    if(when_Pipeline_l124) begin
      decode_to_execute_PC <= decode_PC;
    end
    if(when_Pipeline_l124_1) begin
      execute_to_memory_PC <= execute_PC;
    end
    if(when_Pipeline_l124_2) begin
      execute_to_memory_INSTRUCTION <= execute_INSTRUCTION;
    end
    if(when_Pipeline_l124_3) begin
      decode_to_execute_FORMAL_PC_NEXT <= _zz_decode_to_execute_FORMAL_PC_NEXT;
    end
    if(when_Pipeline_l124_4) begin
      execute_to_memory_FORMAL_PC_NEXT <= _zz_execute_to_memory_FORMAL_PC_NEXT;
    end
    if(when_Pipeline_l124_5) begin
      execute_to_memory_REGFILE_WRITE_VALID <= execute_REGFILE_WRITE_VALID;
    end
    if(when_Pipeline_l124_6) begin
      decode_to_execute_DO_EBREAK <= decode_DO_EBREAK;
    end
    if(when_Pipeline_l124_7) begin
      execute_to_memory_SUBTYPE <= execute_SUBTYPE;
    end
    case(execute_AreaCsr_csrAddress)
      12'h344 : begin
        if(execute_AreaCsr_writeEnable) begin
          AreaCsr_mip_MSIP <= AreaCsr_csrMapping_writeDataSignal[3];
        end
      end
      default : begin
      end
    endcase
  end

  always @(posedge io_mainClk) begin
    DebugPlugin_firstCycle <= 1'b0;
    if(debug_bus_cmd_ready) begin
      DebugPlugin_firstCycle <= 1'b1;
    end
    DebugPlugin_secondCycle <= DebugPlugin_firstCycle;
    DebugPlugin_isPipBusy <= ((|{memory_arbitration_isValid,{execute_arbitration_isValid,decode_arbitration_isValid}}) || AreaFetch_incomingInstruction);
    if(memory_arbitration_isValid) begin
      DebugPlugin_busReadDataReg <= AreaHazard_forward;
    end
    _zz_when_DebugPlugin_l257 <= debug_bus_cmd_payload_address[2];
    if(when_DebugPlugin_l308) begin
      DebugPlugin_busReadDataReg <= execute_PC;
    end
    DebugPlugin_resetIt_regNext <= DebugPlugin_resetIt;
  end

  always @(posedge io_mainClk or posedge resetCtrl_mainClkReset) begin
    if(resetCtrl_mainClkReset) begin
      DebugPlugin_resetIt <= 1'b0;
      DebugPlugin_haltIt <= 1'b0;
      DebugPlugin_stepIt <= 1'b0;
      DebugPlugin_godmode <= 1'b0;
      DebugPlugin_haltedByBreak <= 1'b0;
      DebugPlugin_debugUsed <= 1'b0;
      DebugPlugin_disableEbreak <= 1'b0;
    end else begin
      if(when_DebugPlugin_l238) begin
        DebugPlugin_godmode <= 1'b1;
      end
      if(debug_bus_cmd_valid) begin
        DebugPlugin_debugUsed <= 1'b1;
      end
      if(debug_bus_cmd_valid) begin
        case(switch_DebugPlugin_l280)
          6'h0 : begin
            if(debug_bus_cmd_payload_wr) begin
              DebugPlugin_stepIt <= debug_bus_cmd_payload_data[4];
              if(when_DebugPlugin_l284) begin
                DebugPlugin_resetIt <= 1'b1;
              end
              if(when_DebugPlugin_l284_1) begin
                DebugPlugin_resetIt <= 1'b0;
              end
              if(when_DebugPlugin_l285) begin
                DebugPlugin_haltIt <= 1'b1;
              end
              if(when_DebugPlugin_l285_1) begin
                DebugPlugin_haltIt <= 1'b0;
              end
              if(when_DebugPlugin_l286) begin
                DebugPlugin_haltedByBreak <= 1'b0;
              end
              if(when_DebugPlugin_l287) begin
                DebugPlugin_godmode <= 1'b0;
              end
              if(when_DebugPlugin_l288) begin
                DebugPlugin_disableEbreak <= 1'b1;
              end
              if(when_DebugPlugin_l288_1) begin
                DebugPlugin_disableEbreak <= 1'b0;
              end
            end
          end
          default : begin
          end
        endcase
      end
      if(when_DebugPlugin_l308) begin
        if(when_DebugPlugin_l311) begin
          DebugPlugin_haltIt <= 1'b1;
          DebugPlugin_haltedByBreak <= 1'b1;
        end
      end
      if(when_DebugPlugin_l324) begin
        if(decode_arbitration_isValid) begin
          DebugPlugin_haltIt <= 1'b1;
        end
      end
    end
  end


endmodule

module BufferCC_2 (
  input  wire          io_dataIn,
  output wire          io_dataOut,
  input  wire          io_mainClk
);

  (* async_reg = "true" *) reg                 buffers_0;
  (* async_reg = "true" *) reg                 buffers_1;

  assign io_dataOut = buffers_1;
  always @(posedge io_mainClk) begin
    buffers_0 <= io_dataIn;
    buffers_1 <= buffers_0;
  end


endmodule

module BufferCC_1 (
  input  wire [0:0]    io_dataIn,
  output wire [0:0]    io_dataOut,
  input  wire          io_mainClk,
  input  wire          resetCtrl_systemReset
);

  (* async_reg = "true" *) reg        [0:0]    buffers_0;
  (* async_reg = "true" *) reg        [0:0]    buffers_1;

  assign io_dataOut = buffers_1;
  always @(posedge io_mainClk) begin
    buffers_0 <= io_dataIn;
    buffers_1 <= buffers_0;
  end


endmodule

module FlowCCUnsafeByToggle (
  input  wire          io_input_valid,
  input  wire          io_input_payload_last,
  input  wire [0:0]    io_input_payload_fragment,
  output wire          io_output_valid,
  output wire          io_output_payload_last,
  output wire [0:0]    io_output_payload_fragment,
  input  wire          io_jtag_tck,
  input  wire          io_mainClk,
  input  wire          resetCtrl_mainClkReset
);

  wire                inputArea_target_buffercc_io_dataOut;
  (* altera_attribute = "-name ADV_NETLIST_OPT_ALLOWED NEVER_ALLOW" *) reg                 inputArea_target;
  (* altera_attribute = "-name ADV_NETLIST_OPT_ALLOWED NEVER_ALLOW" *) reg                 inputArea_data_last;
  (* altera_attribute = "-name ADV_NETLIST_OPT_ALLOWED NEVER_ALLOW" *) reg        [0:0]    inputArea_data_fragment;
  wire                outputArea_target;
  (* altera_attribute = "-name ADV_NETLIST_OPT_ALLOWED NEVER_ALLOW" *) reg                 outputArea_hit;
  wire                outputArea_flow_valid;
  wire                outputArea_flow_payload_last;
  wire       [0:0]    outputArea_flow_payload_fragment;
  (* altera_attribute = "-name ADV_NETLIST_OPT_ALLOWED NEVER_ALLOW" *) reg                 outputArea_flow_m2sPipe_valid;
  (* async_reg = "true" , altera_attribute = "-name ADV_NETLIST_OPT_ALLOWED NEVER_ALLOW" *) reg                 outputArea_flow_m2sPipe_payload_last;
  (* async_reg = "true" , altera_attribute = "-name ADV_NETLIST_OPT_ALLOWED NEVER_ALLOW" *) reg        [0:0]    outputArea_flow_m2sPipe_payload_fragment;

  (* keep_hierarchy = "TRUE" *) BufferCC inputArea_target_buffercc (
    .io_dataIn              (inputArea_target                    ), //i
    .io_dataOut             (inputArea_target_buffercc_io_dataOut), //o
    .io_mainClk             (io_mainClk                          ), //i
    .resetCtrl_mainClkReset (resetCtrl_mainClkReset              )  //i
  );
  assign outputArea_target = inputArea_target_buffercc_io_dataOut;
  assign outputArea_flow_valid = (outputArea_target != outputArea_hit);
  assign outputArea_flow_payload_last = inputArea_data_last;
  assign outputArea_flow_payload_fragment = inputArea_data_fragment;
  assign io_output_valid = outputArea_flow_m2sPipe_valid;
  assign io_output_payload_last = outputArea_flow_m2sPipe_payload_last;
  assign io_output_payload_fragment = outputArea_flow_m2sPipe_payload_fragment;
  always @(posedge io_jtag_tck) begin
    if(io_input_valid) begin
      inputArea_target <= (! inputArea_target);
      inputArea_data_last <= io_input_payload_last;
      inputArea_data_fragment <= io_input_payload_fragment;
    end
  end

  always @(posedge io_mainClk) begin
    outputArea_hit <= outputArea_target;
    if(outputArea_flow_valid) begin
      outputArea_flow_m2sPipe_payload_last <= outputArea_flow_payload_last;
      outputArea_flow_m2sPipe_payload_fragment <= outputArea_flow_payload_fragment;
    end
  end

  always @(posedge io_mainClk or posedge resetCtrl_mainClkReset) begin
    if(resetCtrl_mainClkReset) begin
      outputArea_flow_m2sPipe_valid <= 1'b0;
    end else begin
      outputArea_flow_m2sPipe_valid <= outputArea_flow_valid;
    end
  end


endmodule

module ExMulShift (
  input  wire [31:0]   logicData,
  input  wire [31:0]   csrData,
  input  wire [31:0]   sum,
  input  wire [31:0]   factor,
  input  wire          useLogic,
  input  wire          slt,
  input  wire          less,
  input  wire          fill,
  input  wire          sign,
  input  wire [1:0]    op,
  input  wire          zeroShift,
  input  wire          mul,
  input  wire          shift,
  input  wire          left,
  input  wire          arithmetic,
  input  wire          ordinaryReady,
  input  wire          advance,
  output reg  [31:0]   writeData,
  output wire          readyInMem,
  input  wire          io_mainClk,
  input  wire          resetCtrl_systemReset
);

  wire                wideMux_I0;
  wire                wideMux_I1;
  wire                wideMux_1_I0;
  wire                wideMux_1_I1;
  wire                wideMux_2_I0;
  wire                wideMux_2_I1;
  wire                wideMux_3_I0;
  wire                wideMux_3_I1;
  wire                wideMux_4_I0;
  wire                wideMux_4_I1;
  wire                wideMux_5_I0;
  wire                wideMux_5_I1;
  wire                wideMux_6_I0;
  wire                wideMux_6_I1;
  wire                wideMux_7_I0;
  wire                wideMux_7_I1;
  wire                wideMux_8_I0;
  wire                wideMux_8_I1;
  wire                wideMux_9_I0;
  wire                wideMux_9_I1;
  wire                wideMux_10_I0;
  wire                wideMux_10_I1;
  wire                wideMux_11_I0;
  wire                wideMux_11_I1;
  wire                wideMux_12_I0;
  wire                wideMux_12_I1;
  wire                wideMux_13_I0;
  wire                wideMux_13_I1;
  wire                wideMux_14_I0;
  wire                wideMux_14_I1;
  wire                wideMux_15_I0;
  wire                wideMux_15_I1;
  wire                wideMux_16_I0;
  wire                wideMux_16_I1;
  wire                wideMux_17_I0;
  wire                wideMux_17_I1;
  wire                wideMux_18_I0;
  wire                wideMux_18_I1;
  wire                wideMux_19_I0;
  wire                wideMux_19_I1;
  wire                wideMux_20_I0;
  wire                wideMux_20_I1;
  wire                wideMux_21_I0;
  wire                wideMux_21_I1;
  wire                wideMux_22_I0;
  wire                wideMux_22_I1;
  wire                wideMux_23_I0;
  wire                wideMux_23_I1;
  wire                wideMux_24_I0;
  wire                wideMux_24_I1;
  wire                wideMux_25_I0;
  wire                wideMux_25_I1;
  wire                wideMux_26_I0;
  wire                wideMux_26_I1;
  wire                wideMux_27_I0;
  wire                wideMux_27_I1;
  wire                wideMux_28_I0;
  wire                wideMux_28_I1;
  wire                wideMux_29_I0;
  wire                wideMux_29_I1;
  wire                wideMux_30_I0;
  wire                wideMux_30_I1;
  wire                wideMux_31_I0;
  wire                wideMux_31_I1;
  wire       [35:0]   unit_A;
  wire       [35:0]   unit_B;
  wire                gowinLut_I0;
  wire                gowinLut_I1;
  wire                gowinLut_1_I0;
  wire                gowinLut_1_I1;
  wire                gowinLut_2_I0;
  wire                gowinLut_2_I1;
  wire                gowinLut_3_I0;
  wire                gowinLut_3_I1;
  wire                gowinLut_4_I0;
  wire                gowinLut_4_I1;
  wire                gowinLut_5_I0;
  wire                gowinLut_5_I1;
  wire                gowinLut_6_I0;
  wire                gowinLut_6_I1;
  wire                gowinLut_7_I0;
  wire                gowinLut_7_I1;
  wire                gowinLut_8_I0;
  wire                gowinLut_8_I1;
  wire                gowinLut_9_I0;
  wire                gowinLut_9_I1;
  wire                gowinLut_10_I0;
  wire                gowinLut_10_I1;
  wire                gowinLut_11_I0;
  wire                gowinLut_11_I1;
  wire                gowinLut_12_I0;
  wire                gowinLut_12_I1;
  wire                gowinLut_13_I0;
  wire                gowinLut_13_I1;
  wire                gowinLut_14_I0;
  wire                gowinLut_14_I1;
  wire                gowinLut_15_I0;
  wire                gowinLut_15_I1;
  wire                gowinLut_16_I0;
  wire                gowinLut_16_I1;
  wire                gowinLut_17_I0;
  wire                gowinLut_17_I1;
  wire                gowinLut_18_I0;
  wire                gowinLut_18_I1;
  wire                gowinLut_19_I0;
  wire                gowinLut_19_I1;
  wire                gowinLut_20_I0;
  wire                gowinLut_20_I1;
  wire                gowinLut_21_I0;
  wire                gowinLut_21_I1;
  wire                gowinLut_22_I0;
  wire                gowinLut_22_I1;
  wire                gowinLut_23_I0;
  wire                gowinLut_23_I1;
  wire                gowinLut_24_I0;
  wire                gowinLut_24_I1;
  wire                gowinLut_25_I0;
  wire                gowinLut_25_I1;
  wire                gowinLut_26_I0;
  wire                gowinLut_26_I1;
  wire                gowinLut_27_I0;
  wire                gowinLut_27_I1;
  wire                gowinLut_28_I0;
  wire                gowinLut_28_I1;
  wire                gowinLut_29_I0;
  wire                gowinLut_29_I1;
  wire                gowinLut_30_I0;
  wire                gowinLut_30_I1;
  wire                gowinLut_31_I0;
  wire                gowinLut_31_I1;
  wire                wideMux_O;
  wire                wideMux_1_O;
  wire                wideMux_2_O;
  wire                wideMux_3_O;
  wire                wideMux_4_O;
  wire                wideMux_5_O;
  wire                wideMux_6_O;
  wire                wideMux_7_O;
  wire                wideMux_8_O;
  wire                wideMux_9_O;
  wire                wideMux_10_O;
  wire                wideMux_11_O;
  wire                wideMux_12_O;
  wire                wideMux_13_O;
  wire                wideMux_14_O;
  wire                wideMux_15_O;
  wire                wideMux_16_O;
  wire                wideMux_17_O;
  wire                wideMux_18_O;
  wire                wideMux_19_O;
  wire                wideMux_20_O;
  wire                wideMux_21_O;
  wire                wideMux_22_O;
  wire                wideMux_23_O;
  wire                wideMux_24_O;
  wire                wideMux_25_O;
  wire                wideMux_26_O;
  wire                wideMux_27_O;
  wire                wideMux_28_O;
  wire                wideMux_29_O;
  wire                wideMux_30_O;
  wire                wideMux_31_O;
  wire       [71:0]   unit_DOUT;
  wire                gowinLut_F;
  wire                gowinLut_1_F;
  wire                gowinLut_2_F;
  wire                gowinLut_3_F;
  wire                gowinLut_4_F;
  wire                gowinLut_5_F;
  wire                gowinLut_6_F;
  wire                gowinLut_7_F;
  wire                gowinLut_8_F;
  wire                gowinLut_9_F;
  wire                gowinLut_10_F;
  wire                gowinLut_11_F;
  wire                gowinLut_12_F;
  wire                gowinLut_13_F;
  wire                gowinLut_14_F;
  wire                gowinLut_15_F;
  wire                gowinLut_16_F;
  wire                gowinLut_17_F;
  wire                gowinLut_18_F;
  wire                gowinLut_19_F;
  wire                gowinLut_20_F;
  wire                gowinLut_21_F;
  wire                gowinLut_22_F;
  wire                gowinLut_23_F;
  wire                gowinLut_24_F;
  wire                gowinLut_25_F;
  wire                gowinLut_26_F;
  wire                gowinLut_27_F;
  wire                gowinLut_28_F;
  wire                gowinLut_29_F;
  wire                gowinLut_30_F;
  wire                gowinLut_31_F;
  reg        [31:0]   selected;
  wire       [31:0]   a;
  wire                signedA;
  wire                signedB;
  wire                extend;
  wire                low;
  reg                 lowReg;
  wire                pick;

  MUX2_LUT5 wideMux (
    .I0 (wideMux_I0), //i
    .I1 (wideMux_I1), //i
    .S0 (useLogic  ), //i
    .O  (wideMux_O )  //o
  );
  MUX2_LUT5 wideMux_1 (
    .I0 (wideMux_1_I0), //i
    .I1 (wideMux_1_I1), //i
    .S0 (useLogic    ), //i
    .O  (wideMux_1_O )  //o
  );
  MUX2_LUT5 wideMux_2 (
    .I0 (wideMux_2_I0), //i
    .I1 (wideMux_2_I1), //i
    .S0 (useLogic    ), //i
    .O  (wideMux_2_O )  //o
  );
  MUX2_LUT5 wideMux_3 (
    .I0 (wideMux_3_I0), //i
    .I1 (wideMux_3_I1), //i
    .S0 (useLogic    ), //i
    .O  (wideMux_3_O )  //o
  );
  MUX2_LUT5 wideMux_4 (
    .I0 (wideMux_4_I0), //i
    .I1 (wideMux_4_I1), //i
    .S0 (useLogic    ), //i
    .O  (wideMux_4_O )  //o
  );
  MUX2_LUT5 wideMux_5 (
    .I0 (wideMux_5_I0), //i
    .I1 (wideMux_5_I1), //i
    .S0 (useLogic    ), //i
    .O  (wideMux_5_O )  //o
  );
  MUX2_LUT5 wideMux_6 (
    .I0 (wideMux_6_I0), //i
    .I1 (wideMux_6_I1), //i
    .S0 (useLogic    ), //i
    .O  (wideMux_6_O )  //o
  );
  MUX2_LUT5 wideMux_7 (
    .I0 (wideMux_7_I0), //i
    .I1 (wideMux_7_I1), //i
    .S0 (useLogic    ), //i
    .O  (wideMux_7_O )  //o
  );
  MUX2_LUT5 wideMux_8 (
    .I0 (wideMux_8_I0), //i
    .I1 (wideMux_8_I1), //i
    .S0 (useLogic    ), //i
    .O  (wideMux_8_O )  //o
  );
  MUX2_LUT5 wideMux_9 (
    .I0 (wideMux_9_I0), //i
    .I1 (wideMux_9_I1), //i
    .S0 (useLogic    ), //i
    .O  (wideMux_9_O )  //o
  );
  MUX2_LUT5 wideMux_10 (
    .I0 (wideMux_10_I0), //i
    .I1 (wideMux_10_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_10_O )  //o
  );
  MUX2_LUT5 wideMux_11 (
    .I0 (wideMux_11_I0), //i
    .I1 (wideMux_11_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_11_O )  //o
  );
  MUX2_LUT5 wideMux_12 (
    .I0 (wideMux_12_I0), //i
    .I1 (wideMux_12_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_12_O )  //o
  );
  MUX2_LUT5 wideMux_13 (
    .I0 (wideMux_13_I0), //i
    .I1 (wideMux_13_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_13_O )  //o
  );
  MUX2_LUT5 wideMux_14 (
    .I0 (wideMux_14_I0), //i
    .I1 (wideMux_14_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_14_O )  //o
  );
  MUX2_LUT5 wideMux_15 (
    .I0 (wideMux_15_I0), //i
    .I1 (wideMux_15_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_15_O )  //o
  );
  MUX2_LUT5 wideMux_16 (
    .I0 (wideMux_16_I0), //i
    .I1 (wideMux_16_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_16_O )  //o
  );
  MUX2_LUT5 wideMux_17 (
    .I0 (wideMux_17_I0), //i
    .I1 (wideMux_17_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_17_O )  //o
  );
  MUX2_LUT5 wideMux_18 (
    .I0 (wideMux_18_I0), //i
    .I1 (wideMux_18_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_18_O )  //o
  );
  MUX2_LUT5 wideMux_19 (
    .I0 (wideMux_19_I0), //i
    .I1 (wideMux_19_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_19_O )  //o
  );
  MUX2_LUT5 wideMux_20 (
    .I0 (wideMux_20_I0), //i
    .I1 (wideMux_20_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_20_O )  //o
  );
  MUX2_LUT5 wideMux_21 (
    .I0 (wideMux_21_I0), //i
    .I1 (wideMux_21_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_21_O )  //o
  );
  MUX2_LUT5 wideMux_22 (
    .I0 (wideMux_22_I0), //i
    .I1 (wideMux_22_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_22_O )  //o
  );
  MUX2_LUT5 wideMux_23 (
    .I0 (wideMux_23_I0), //i
    .I1 (wideMux_23_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_23_O )  //o
  );
  MUX2_LUT5 wideMux_24 (
    .I0 (wideMux_24_I0), //i
    .I1 (wideMux_24_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_24_O )  //o
  );
  MUX2_LUT5 wideMux_25 (
    .I0 (wideMux_25_I0), //i
    .I1 (wideMux_25_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_25_O )  //o
  );
  MUX2_LUT5 wideMux_26 (
    .I0 (wideMux_26_I0), //i
    .I1 (wideMux_26_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_26_O )  //o
  );
  MUX2_LUT5 wideMux_27 (
    .I0 (wideMux_27_I0), //i
    .I1 (wideMux_27_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_27_O )  //o
  );
  MUX2_LUT5 wideMux_28 (
    .I0 (wideMux_28_I0), //i
    .I1 (wideMux_28_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_28_O )  //o
  );
  MUX2_LUT5 wideMux_29 (
    .I0 (wideMux_29_I0), //i
    .I1 (wideMux_29_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_29_O )  //o
  );
  MUX2_LUT5 wideMux_30 (
    .I0 (wideMux_30_I0), //i
    .I1 (wideMux_30_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_30_O )  //o
  );
  MUX2_LUT5 wideMux_31 (
    .I0 (wideMux_31_I0), //i
    .I1 (wideMux_31_I1), //i
    .S0 (useLogic     ), //i
    .O  (wideMux_31_O )  //o
  );
  MULT36X36 #(
    .AREG            (1'b0  ),
    .BREG            (1'b0  ),
    .PIPE_REG        (1'b0  ),
    .OUT0_REG        (1'b1  ),
    .OUT1_REG        (1'b0  ),
    .MULT_RESET_MODE ("SYNC")
  ) unit (
    .A     (unit_A[35:0]   ), //i
    .B     (unit_B[35:0]   ), //i
    .ASIGN (1'b1           ), //i
    .BSIGN (1'b1           ), //i
    .CLK   (io_mainClk     ), //i
    .CE    (advance        ), //i
    .RESET (1'b0           ), //i
    .DOUT  (unit_DOUT[71:0])  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut (
    .I0 (gowinLut_I0), //i
    .I1 (gowinLut_I1), //i
    .I2 (lowReg     ), //i
    .I3 (1'b0       ), //i
    .F  (gowinLut_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_1 (
    .I0 (gowinLut_1_I0), //i
    .I1 (gowinLut_1_I1), //i
    .I2 (lowReg       ), //i
    .I3 (1'b0         ), //i
    .F  (gowinLut_1_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_2 (
    .I0 (gowinLut_2_I0), //i
    .I1 (gowinLut_2_I1), //i
    .I2 (lowReg       ), //i
    .I3 (1'b0         ), //i
    .F  (gowinLut_2_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_3 (
    .I0 (gowinLut_3_I0), //i
    .I1 (gowinLut_3_I1), //i
    .I2 (lowReg       ), //i
    .I3 (1'b0         ), //i
    .F  (gowinLut_3_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_4 (
    .I0 (gowinLut_4_I0), //i
    .I1 (gowinLut_4_I1), //i
    .I2 (lowReg       ), //i
    .I3 (1'b0         ), //i
    .F  (gowinLut_4_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_5 (
    .I0 (gowinLut_5_I0), //i
    .I1 (gowinLut_5_I1), //i
    .I2 (lowReg       ), //i
    .I3 (1'b0         ), //i
    .F  (gowinLut_5_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_6 (
    .I0 (gowinLut_6_I0), //i
    .I1 (gowinLut_6_I1), //i
    .I2 (lowReg       ), //i
    .I3 (1'b0         ), //i
    .F  (gowinLut_6_F )  //o
  );
  LUT4 #(
    .INIT (16'hcaca)
  ) gowinLut_7 (
    .I0 (gowinLut_7_I0), //i
    .I1 (gowinLut_7_I1), //i
    .I2 (lowReg       ), //i
    .I3 (1'b0         ), //i
    .F  (gowinLut_7_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_8 (
    .I0 (gowinLut_8_I0), //i
    .I1 (gowinLut_8_I1), //i
    .I2 (pick         ), //i
    .I3 (fill         ), //i
    .F  (gowinLut_8_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_9 (
    .I0 (gowinLut_9_I0), //i
    .I1 (gowinLut_9_I1), //i
    .I2 (pick         ), //i
    .I3 (fill         ), //i
    .F  (gowinLut_9_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_10 (
    .I0 (gowinLut_10_I0), //i
    .I1 (gowinLut_10_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_10_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_11 (
    .I0 (gowinLut_11_I0), //i
    .I1 (gowinLut_11_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_11_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_12 (
    .I0 (gowinLut_12_I0), //i
    .I1 (gowinLut_12_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_12_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_13 (
    .I0 (gowinLut_13_I0), //i
    .I1 (gowinLut_13_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_13_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_14 (
    .I0 (gowinLut_14_I0), //i
    .I1 (gowinLut_14_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_14_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_15 (
    .I0 (gowinLut_15_I0), //i
    .I1 (gowinLut_15_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_15_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_16 (
    .I0 (gowinLut_16_I0), //i
    .I1 (gowinLut_16_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_16_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_17 (
    .I0 (gowinLut_17_I0), //i
    .I1 (gowinLut_17_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_17_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_18 (
    .I0 (gowinLut_18_I0), //i
    .I1 (gowinLut_18_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_18_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_19 (
    .I0 (gowinLut_19_I0), //i
    .I1 (gowinLut_19_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_19_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_20 (
    .I0 (gowinLut_20_I0), //i
    .I1 (gowinLut_20_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_20_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_21 (
    .I0 (gowinLut_21_I0), //i
    .I1 (gowinLut_21_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_21_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_22 (
    .I0 (gowinLut_22_I0), //i
    .I1 (gowinLut_22_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_22_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_23 (
    .I0 (gowinLut_23_I0), //i
    .I1 (gowinLut_23_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_23_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_24 (
    .I0 (gowinLut_24_I0), //i
    .I1 (gowinLut_24_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_24_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_25 (
    .I0 (gowinLut_25_I0), //i
    .I1 (gowinLut_25_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_25_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_26 (
    .I0 (gowinLut_26_I0), //i
    .I1 (gowinLut_26_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_26_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_27 (
    .I0 (gowinLut_27_I0), //i
    .I1 (gowinLut_27_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_27_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_28 (
    .I0 (gowinLut_28_I0), //i
    .I1 (gowinLut_28_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_28_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_29 (
    .I0 (gowinLut_29_I0), //i
    .I1 (gowinLut_29_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_29_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_30 (
    .I0 (gowinLut_30_I0), //i
    .I1 (gowinLut_30_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_30_F )  //o
  );
  LUT4 #(
    .INIT (16'hf0ca)
  ) gowinLut_31 (
    .I0 (gowinLut_31_I0), //i
    .I1 (gowinLut_31_I1), //i
    .I2 (pick          ), //i
    .I3 (fill          ), //i
    .F  (gowinLut_31_F )  //o
  );
  assign wideMux_I0 = sum[0];
  assign wideMux_I1 = logicData[0];
  always @(*) begin
    selected[0] = wideMux_O;
    selected[1] = wideMux_1_O;
    selected[2] = wideMux_2_O;
    selected[3] = wideMux_3_O;
    selected[4] = wideMux_4_O;
    selected[5] = wideMux_5_O;
    selected[6] = wideMux_6_O;
    selected[7] = wideMux_7_O;
    selected[8] = wideMux_8_O;
    selected[9] = wideMux_9_O;
    selected[10] = wideMux_10_O;
    selected[11] = wideMux_11_O;
    selected[12] = wideMux_12_O;
    selected[13] = wideMux_13_O;
    selected[14] = wideMux_14_O;
    selected[15] = wideMux_15_O;
    selected[16] = wideMux_16_O;
    selected[17] = wideMux_17_O;
    selected[18] = wideMux_18_O;
    selected[19] = wideMux_19_O;
    selected[20] = wideMux_20_O;
    selected[21] = wideMux_21_O;
    selected[22] = wideMux_22_O;
    selected[23] = wideMux_23_O;
    selected[24] = wideMux_24_O;
    selected[25] = wideMux_25_O;
    selected[26] = wideMux_26_O;
    selected[27] = wideMux_27_O;
    selected[28] = wideMux_28_O;
    selected[29] = wideMux_29_O;
    selected[30] = wideMux_30_O;
    selected[31] = wideMux_31_O;
  end

  assign wideMux_1_I0 = sum[1];
  assign wideMux_1_I1 = logicData[1];
  assign wideMux_2_I0 = sum[2];
  assign wideMux_2_I1 = logicData[2];
  assign wideMux_3_I0 = sum[3];
  assign wideMux_3_I1 = logicData[3];
  assign wideMux_4_I0 = sum[4];
  assign wideMux_4_I1 = logicData[4];
  assign wideMux_5_I0 = sum[5];
  assign wideMux_5_I1 = logicData[5];
  assign wideMux_6_I0 = sum[6];
  assign wideMux_6_I1 = logicData[6];
  assign wideMux_7_I0 = sum[7];
  assign wideMux_7_I1 = logicData[7];
  assign wideMux_8_I0 = sum[8];
  assign wideMux_8_I1 = logicData[8];
  assign wideMux_9_I0 = sum[9];
  assign wideMux_9_I1 = logicData[9];
  assign wideMux_10_I0 = sum[10];
  assign wideMux_10_I1 = logicData[10];
  assign wideMux_11_I0 = sum[11];
  assign wideMux_11_I1 = logicData[11];
  assign wideMux_12_I0 = sum[12];
  assign wideMux_12_I1 = logicData[12];
  assign wideMux_13_I0 = sum[13];
  assign wideMux_13_I1 = logicData[13];
  assign wideMux_14_I0 = sum[14];
  assign wideMux_14_I1 = logicData[14];
  assign wideMux_15_I0 = sum[15];
  assign wideMux_15_I1 = logicData[15];
  assign wideMux_16_I0 = sum[16];
  assign wideMux_16_I1 = logicData[16];
  assign wideMux_17_I0 = sum[17];
  assign wideMux_17_I1 = logicData[17];
  assign wideMux_18_I0 = sum[18];
  assign wideMux_18_I1 = logicData[18];
  assign wideMux_19_I0 = sum[19];
  assign wideMux_19_I1 = logicData[19];
  assign wideMux_20_I0 = sum[20];
  assign wideMux_20_I1 = logicData[20];
  assign wideMux_21_I0 = sum[21];
  assign wideMux_21_I1 = logicData[21];
  assign wideMux_22_I0 = sum[22];
  assign wideMux_22_I1 = logicData[22];
  assign wideMux_23_I0 = sum[23];
  assign wideMux_23_I1 = logicData[23];
  assign wideMux_24_I0 = sum[24];
  assign wideMux_24_I1 = logicData[24];
  assign wideMux_25_I0 = sum[25];
  assign wideMux_25_I1 = logicData[25];
  assign wideMux_26_I0 = sum[26];
  assign wideMux_26_I1 = logicData[26];
  assign wideMux_27_I0 = sum[27];
  assign wideMux_27_I1 = logicData[27];
  assign wideMux_28_I0 = sum[28];
  assign wideMux_28_I1 = logicData[28];
  assign wideMux_29_I0 = sum[29];
  assign wideMux_29_I1 = logicData[29];
  assign wideMux_30_I0 = sum[30];
  assign wideMux_30_I1 = logicData[30];
  assign wideMux_31_I0 = sum[31];
  assign wideMux_31_I1 = logicData[31];
  assign a = (selected | csrData);
  assign signedA = ((shift && arithmetic) || (mul && (^op)));
  assign signedB = (mul && (! op[1]));
  assign extend = (signedA && a[31]);
  assign unit_A = {{(extend ? 3'b111 : 3'b000),(extend || (slt && less))},a};
  assign unit_B = {((signedB && factor[31]) ? 4'b1111 : 4'b0000),factor};
  assign low = ((! slt) && (! ((mul && (|op)) || ((shift && (! left)) && (! zeroShift)))));
  assign pick = (fill ? sign : lowReg);
  assign gowinLut_I0 = unit_DOUT[32];
  assign gowinLut_I1 = unit_DOUT[0];
  always @(*) begin
    writeData[0] = gowinLut_F;
    writeData[1] = gowinLut_1_F;
    writeData[2] = gowinLut_2_F;
    writeData[3] = gowinLut_3_F;
    writeData[4] = gowinLut_4_F;
    writeData[5] = gowinLut_5_F;
    writeData[6] = gowinLut_6_F;
    writeData[7] = gowinLut_7_F;
    writeData[8] = gowinLut_8_F;
    writeData[9] = gowinLut_9_F;
    writeData[10] = gowinLut_10_F;
    writeData[11] = gowinLut_11_F;
    writeData[12] = gowinLut_12_F;
    writeData[13] = gowinLut_13_F;
    writeData[14] = gowinLut_14_F;
    writeData[15] = gowinLut_15_F;
    writeData[16] = gowinLut_16_F;
    writeData[17] = gowinLut_17_F;
    writeData[18] = gowinLut_18_F;
    writeData[19] = gowinLut_19_F;
    writeData[20] = gowinLut_20_F;
    writeData[21] = gowinLut_21_F;
    writeData[22] = gowinLut_22_F;
    writeData[23] = gowinLut_23_F;
    writeData[24] = gowinLut_24_F;
    writeData[25] = gowinLut_25_F;
    writeData[26] = gowinLut_26_F;
    writeData[27] = gowinLut_27_F;
    writeData[28] = gowinLut_28_F;
    writeData[29] = gowinLut_29_F;
    writeData[30] = gowinLut_30_F;
    writeData[31] = gowinLut_31_F;
  end

  assign gowinLut_1_I0 = unit_DOUT[33];
  assign gowinLut_1_I1 = unit_DOUT[1];
  assign gowinLut_2_I0 = unit_DOUT[34];
  assign gowinLut_2_I1 = unit_DOUT[2];
  assign gowinLut_3_I0 = unit_DOUT[35];
  assign gowinLut_3_I1 = unit_DOUT[3];
  assign gowinLut_4_I0 = unit_DOUT[36];
  assign gowinLut_4_I1 = unit_DOUT[4];
  assign gowinLut_5_I0 = unit_DOUT[37];
  assign gowinLut_5_I1 = unit_DOUT[5];
  assign gowinLut_6_I0 = unit_DOUT[38];
  assign gowinLut_6_I1 = unit_DOUT[6];
  assign gowinLut_7_I0 = unit_DOUT[39];
  assign gowinLut_7_I1 = unit_DOUT[7];
  assign gowinLut_8_I0 = unit_DOUT[40];
  assign gowinLut_8_I1 = unit_DOUT[8];
  assign gowinLut_9_I0 = unit_DOUT[41];
  assign gowinLut_9_I1 = unit_DOUT[9];
  assign gowinLut_10_I0 = unit_DOUT[42];
  assign gowinLut_10_I1 = unit_DOUT[10];
  assign gowinLut_11_I0 = unit_DOUT[43];
  assign gowinLut_11_I1 = unit_DOUT[11];
  assign gowinLut_12_I0 = unit_DOUT[44];
  assign gowinLut_12_I1 = unit_DOUT[12];
  assign gowinLut_13_I0 = unit_DOUT[45];
  assign gowinLut_13_I1 = unit_DOUT[13];
  assign gowinLut_14_I0 = unit_DOUT[46];
  assign gowinLut_14_I1 = unit_DOUT[14];
  assign gowinLut_15_I0 = unit_DOUT[47];
  assign gowinLut_15_I1 = unit_DOUT[15];
  assign gowinLut_16_I0 = unit_DOUT[48];
  assign gowinLut_16_I1 = unit_DOUT[16];
  assign gowinLut_17_I0 = unit_DOUT[49];
  assign gowinLut_17_I1 = unit_DOUT[17];
  assign gowinLut_18_I0 = unit_DOUT[50];
  assign gowinLut_18_I1 = unit_DOUT[18];
  assign gowinLut_19_I0 = unit_DOUT[51];
  assign gowinLut_19_I1 = unit_DOUT[19];
  assign gowinLut_20_I0 = unit_DOUT[52];
  assign gowinLut_20_I1 = unit_DOUT[20];
  assign gowinLut_21_I0 = unit_DOUT[53];
  assign gowinLut_21_I1 = unit_DOUT[21];
  assign gowinLut_22_I0 = unit_DOUT[54];
  assign gowinLut_22_I1 = unit_DOUT[22];
  assign gowinLut_23_I0 = unit_DOUT[55];
  assign gowinLut_23_I1 = unit_DOUT[23];
  assign gowinLut_24_I0 = unit_DOUT[56];
  assign gowinLut_24_I1 = unit_DOUT[24];
  assign gowinLut_25_I0 = unit_DOUT[57];
  assign gowinLut_25_I1 = unit_DOUT[25];
  assign gowinLut_26_I0 = unit_DOUT[58];
  assign gowinLut_26_I1 = unit_DOUT[26];
  assign gowinLut_27_I0 = unit_DOUT[59];
  assign gowinLut_27_I1 = unit_DOUT[27];
  assign gowinLut_28_I0 = unit_DOUT[60];
  assign gowinLut_28_I1 = unit_DOUT[28];
  assign gowinLut_29_I0 = unit_DOUT[61];
  assign gowinLut_29_I1 = unit_DOUT[29];
  assign gowinLut_30_I0 = unit_DOUT[62];
  assign gowinLut_30_I1 = unit_DOUT[30];
  assign gowinLut_31_I0 = unit_DOUT[63];
  assign gowinLut_31_I1 = unit_DOUT[31];
  assign readyInMem = ((ordinaryReady || mul) || shift);
  always @(posedge io_mainClk) begin
    if(advance) begin
      lowReg <= low;
    end
  end


endmodule

module BufferCC (
  input  wire          io_dataIn,
  output wire          io_dataOut,
  input  wire          io_mainClk,
  input  wire          resetCtrl_mainClkReset
);

  (* async_reg = "true" , altera_attribute = "-name ADV_NETLIST_OPT_ALLOWED NEVER_ALLOW" *) reg                 buffers_0;
  (* altera_attribute = "-name ADV_NETLIST_OPT_ALLOWED NEVER_ALLOW" , async_reg = "true" *) reg                 buffers_1;

  assign io_dataOut = buffers_1;
  always @(posedge io_mainClk) begin
    buffers_0 <= io_dataIn;
    buffers_1 <= buffers_0;
  end


endmodule
