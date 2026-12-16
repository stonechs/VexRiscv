# Tang Nano 4K external oscillator is 27 MHz.
create_clock -name clk27M -period 37.037 -waveform {0 18.518} [get_ports {clk27M}]
