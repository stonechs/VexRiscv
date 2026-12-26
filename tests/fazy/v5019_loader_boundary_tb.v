// Check the loader address against the protocol range, independently of
// board-level decoding. In particular 0x3000 must reach Wishbone.
`timescale 1ns/1ps
module loader_boundary_tb;
  wire [3:0] done;
  boundary_case #(12292,12,1) board(done[0]);
  boundary_case #(12292,12,0) immediate(done[1]);
  boundary_case #(16384,12,1) full_range(done[2]);
  boundary_case #(16384,10,0) narrow(done[3]);
  initial begin
    wait (&done);
    $display("PASS loader boundary: four configurations");
    $finish;
  end
  initial #10000 $fatal(1,"timeout");
endmodule

module boundary_case #(parameter BYTES=12292, WIDTH=12, DEFER=1)(output reg done);
  localparam LIMIT = (1<<WIDTH)*4;
  localparam LAST = (BYTES < LIMIT ? BYTES : LIMIT)-4;
  reg clk=0,rst=1,capture=0,valid=0,wr=0,ack=0,err=0;
  reg [32:0] token=0;
  wire [31:0] addr;
  wire cyc,addr_error,bus_error;
  jtag_user1_word_loader_ram #(.MEM_BYTES(BYTES),.WORD_ADDR_WIDTH(WIDTH),
    .DEFER_READ_ADDRESS_INCREMENT(DEFER),.BOUNDS_CHECK(1)) dut (
    .i_clk(clk),.i_rst(rst),.i_read_capture(capture),.i_token(token),
    .i_token_valid(valid),.i_write_mode(wr),.i_read_mode(1'b0),
    .o_wb_adr(addr),.o_wb_cyc(cyc),.i_wb_rdt(32'd1),.i_wb_ack(ack),
    .i_wb_error(err),.o_address_error_set(addr_error),.o_wb_error_set(bus_error));
  task tick;
    begin #5; clk=1; #5; clk=0; end
  endtask
  task set_addr(input [23:0] value,input bad);
    begin
      token={1'b1,8'h01,value}; valid=1; tick(); valid=0;
      if(addr_error!==bad || cyc!==0) $fatal(1,"SET_ADDR %h",value);
    end
  endtask
  task request(input write,input bad);
    begin
      wr=write; token=write ? 33'd0 : {1'b1,8'h03,24'd0}; valid=1;
      #1; if(cyc!==!bad) $fatal(1,"immediate request %h",addr);
      tick(); valid=0;
      if(addr_error!==bad || cyc!==!bad) $fatal(1,"pending request %h",addr);
    end
  endtask
  integer i;
  initial begin
    done=0; tick(); rst=0;
    for(i=0;i<2;i=i+1) begin
      set_addr(LAST-4,0);
      request(i,0); ack=1; tick(); ack=0;
      if(DEFER && !i) begin
        if(addr!==LAST-4) $fatal(1,"advanced before capture");
        capture=1; tick(); capture=0;
      end
      if(addr!==LAST) $fatal(1,"missed last word");
      request(i,0); err=1; tick(); err=0;
      if(!bus_error || addr!==LAST) $fatal(1,"error advanced address");
      request(i,0); ack=1; tick(); ack=0;
      if(DEFER && !i) begin capture=1; tick(); capture=0; end
      request(i,1);
      set_addr(LAST+4,1); request(i,1);
      set_addr(2,1); request(i,1);
      set_addr(0,0); request(i,0); err=1; tick(); err=0;
    end
    done=1;
  end
endmodule
