// Drive complete USER1 tokens after the synchronizer. Check the actual
// board ACK/error gates and both RAM enables, without a physical TAP.
`timescale 1ns/1ps
module bounds_board_tb #(parameter CHECKED=0);
  GSR GSR(.GSRI(1'b1));
  reg clk=0, reset=1, hold=1, valid=0;
  reg [32:0] token=0;
  murax_tangnano4k_jtag dut(.clk27M(1'b0),.reset_n(1'b1),
    .tck_pad_i(1'b0),.tms_pad_i(1'b0),.tdi_pad_i(1'b0));
  task tick;
    begin #20; clk=1; #20; clk=0; #10; end
  endtask
  task control(input [7:0] op, input [23:0] a, input bad);
    begin
      token={1'b1,op,a}; valid=1; tick(); valid=0;
      if(dut.loader.address_error_set!==bad || dut.loader_cyc!==0)
        $fatal(1,"control %h error mismatch",token);
      tick();
    end
  endtask
  // Reject in the protocol, reject on the board, or select exactly one RAM.
  task write_word(input [31:0] address, input addr_err, input wb_err);
    begin
      token={1'b0,32'h76543210}; valid=1; #2;
      if(dut.loader_adr!==address || dut.loader_cyc!==!addr_err ||
         dut.loader_error!==wb_err || dut.loader_ack!==0)
        $fatal(1,"request %h addr=%h cyc=%b error=%b",address,dut.loader_adr,dut.loader_cyc,dut.loader_error);
      if(dut.murax.system_ramBus_cmd_valid!==(!addr_err && !wb_err && address[13]) ||
         dut.murax.system_instructionRam_io_loaderEnable!==(!addr_err && !wb_err && !address[13]))
        $fatal(1,"RAM selection %h",address);
      tick(); valid=0; #2;
      if(dut.loader.address_error_set!==addr_err || dut.loader_ack!==(!addr_err && !wb_err))
        $fatal(1,"address error or ACK %h",address);
      tick();
      if(dut.loader.wb_error_set!==wb_err || dut.loader_cyc!==0)
        $fatal(1,"bus completion %h",address);
      tick();
    end
  endtask
  initial begin
    force dut.sys_clk=clk;
    force dut.sys_rst=reset;
    force dut.hold_soc=hold;
    force dut.loader.scan_shift_user1=token;
    force dut.loader.token_valid=valid;
    repeat(6) tick(); reset=0; tick();
    if(dut.BOUNDS_CHECK!==CHECKED || dut.loader.ram_controller.BOUNDS_CHECK!==CHECKED)
      $fatal(1,"bounds parameter mismatch");
    control(1,'h2ffc,0); control(2,0,0);
    write_word('h2ffc,0,0);
    write_word('h3000,0,CHECKED);
    control(1,'h3004,CHECKED); control(2,0,0); write_word('h3004,CHECKED,0);
    control(1,'h4000,CHECKED); control(2,0,0); write_word(0,CHECKED,0);
    if(!CHECKED) begin
      control(1,'h3ffc,0); control(2,0,0);
      write_word('h3ffc,0,0); write_word(0,0,0);
    end
    control(1,'h2001,1); control(2,0,0); write_word('h2000,1,0);
    control(1,'h2000,0); control(2,0,0); hold=0;
    // The CPU remains in reset until the reset stretcher expires.
    write_word('h2000,0,1);
    $display("PASS board BoundsCheck=%0d",CHECKED);
    $finish;
  end
endmodule
