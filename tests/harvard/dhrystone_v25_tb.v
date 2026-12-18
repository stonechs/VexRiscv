`timescale 1ns/1ps
module harvard_dhrystone_tb;
  reg clk = 0, rst = 1;
  wire [39:0] mailbox;
  integer wall_cycles = 0;
  reg loader_hold=1, loader_cyc=0;
  reg [31:0] loader_addr=0, loader_data=0;
  reg [7:0] d0[0:1023], d1[0:1023], d2[0:1023], d3[0:1023];
  integer index;
  always #10 clk = ~clk;
  always @(posedge clk) if (!rst) wall_cycles = wall_cycles + 1;
  MuraxJtag dut (
    .io_mainClk(clk), .io_asyncReset(rst),
    .io_loaderHold(loader_hold), .io_loaderCyc(loader_cyc), .io_loaderWe(1'b1),
    .io_loaderAdr(loader_addr), .io_loaderDat(loader_data), .io_loaderSel(4'hf),
    .io_jtag_tms(1'b0), .io_jtag_tdi(1'b0), .io_jtag_tck(1'b0),
    .io_gpioA_read(32'd0), .io_debugMailbox(mailbox)
  );
`ifdef HARVARD
  integer simultaneous = 0;
  always @(posedge clk)
    if (!rst && dut.system_instructionRam.io_bus_cmd_valid && dut.system_ram.io_bus_cmd_valid)
      simultaneous = simultaneous + 1;
`endif
  initial begin
    #1;
    $readmemh("i0.hex", dut.system_instructionRam.ram_symbol0);
    $readmemh("i1.hex", dut.system_instructionRam.ram_symbol1);
    $readmemh("i2.hex", dut.system_instructionRam.ram_symbol2);
    $readmemh("i3.hex", dut.system_instructionRam.ram_symbol3);
    $readmemh("d0.hex", d0);
    $readmemh("d1.hex", d1);
    $readmemh("d2.hex", d2);
    $readmemh("d3.hex", d3);
    for (index=0; index<1024; index=index+1) begin
      @(negedge clk);
      loader_cyc=1;
      loader_addr=32'h2000 + index*4;
      loader_data={d3[index],d2[index],d1[index],d0[index]};
    end
    @(negedge clk);
    loader_cyc=0;
    loader_hold=0;
    repeat (5) @(negedge clk);
    rst = 0;
    wait (mailbox[39:32] != 0);
    if (mailbox[31:30] !== 2'b10)
      $fatal(1, "Dhrystone failed: %h", mailbox);
    if (mailbox[29:0] == 0 || mailbox[29:0] > wall_cycles)
      $fatal(1, "Invalid benchmark cycle count: %0d (elapsed %0d)", mailbox[29:0], wall_cycles);
    $display("PASS Dhrystone cycles=%0d", mailbox[29:0]);
`ifdef HARVARD
    $display("Simultaneous instruction/data RAM requests=%0d", simultaneous);
`endif
    $finish;
  end
  initial begin
    #10000000;
    $fatal(1, "Dhrystone timeout: %h", mailbox);
  end
  // Opt in with +WAVEFORM. Keep normal regressions free of trace I/O.
  initial if ($test$plusargs("WAVEFORM")) begin
    $dumpfile("dhrystone.vcd");
    $dumpvars(1, harvard_dhrystone_tb);
    $dumpvars(1, dut.system_cpu);
  end
endmodule
