open_project MuraxV4.8.16.gprj
set_option -verilog_std sysv2017
set_option -top_module murax_tangnano4k_jtag
set_option -use_jtag_as_gpio 0
set_option -bit_security 0
set_option -gen_verilog_sim_netlist 1
set_option -place_option 2
set_option -route_option 2
run all
exit
