create_clock -name clk27M -period 37.037 -waveform {0 18.518} [get_ports {clk27M}]
create_clock -name jtag_tck -period 1000 [get_ports {tck_pad_i}]
# TCK and the board oscillator are asynchronous. The loader synchronizes
# control signals and transfers the stable debug snapshot through two flops.
set_false_path -from [get_clocks {clk27M}] -to [get_clocks {jtag_tck}]
set_false_path -from [get_clocks {jtag_tck}] -to [get_clocks {clk27M}]

# Data RAM output to instruction RAM read-address input
set_max_delay -from [get_pins {murax/system_spRam/gowinSp16*/DO*}] -to [get_pins {murax/system_instructionRam/ram_symbol*/ADB*}] 36
# Data RAM output to fetch PC clock enable
set_max_delay -from [get_pins {murax/system_spRam/gowinSp16*/DO*}] -to [get_pins {murax/system_cpu/IBusSimplePlugin_fetchPc_pcReg_*_s0/CE}] 36
