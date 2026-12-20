create_clock -name clk27M -period 37.037 -waveform {0 18.518} [get_ports {clk27M}]
create_clock -name jtag_tck -period 1000 [get_ports {tck_pad_i}]
# TCK and the board oscillator are asynchronous. The loader synchronizes
# control signals and transfers the stable debug snapshot through two flops.
set_false_path -from [get_clocks {clk27M}] -to [get_clocks {jtag_tck}]
set_false_path -from [get_clocks {jtag_tck}] -to [get_clocks {clk27M}]
