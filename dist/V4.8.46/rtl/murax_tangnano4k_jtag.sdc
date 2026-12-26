create_clock -name input_clk -period 37.037 [get_ports {clk27M}]
create_clock -name sys_clk -period 37.037 [get_pins {pll_inst/CLKOUT}]
create_clock -name jtag_tck -period 1000 [get_ports {tck_pad_i}]
set_false_path -from [get_clocks {sys_clk}] -to [get_clocks {jtag_tck}]
set_false_path -from [get_clocks {jtag_tck}] -to [get_clocks {sys_clk}]
set_max_delay -from [get_pins {murax/system_spRam/gowinSp16*/DO*}] -to [get_pins {murax/system_instructionRam/ram_ram_*/AD*}] 33.5
