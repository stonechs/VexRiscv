`timescale 1ns/1ps
module case_mode #(parameter B=0, D=0, A=0)(input clk, output reg done=0);
reg rst=1, valid=0, wr=1, rd=0, ack=0, cap=0;
reg [32:0] tok=0;
wire [31:0] adr,dat,rdata;
wire [3:0] sel;
wire we,cyc,toggle,complete,busy,ae,be,ov,wd;
integer checks=0;
jtag_user1_word_loader_ram #(.MEM_BYTES(32),.WORD_ADDR_WIDTH(4),
 .BOUNDS_CHECK(B),.CHECK_ALIGNMENT(A),.DEFER_READ_ADDRESS_INCREMENT(D)) dut
 (.i_clk(clk),.i_rst(rst),.i_read_capture(cap),.i_token(tok),.i_token_valid(valid),
 .i_write_mode(wr),.i_read_mode(rd),.o_wb_adr(adr),.o_wb_dat(dat),.o_wb_sel(sel),
 .o_wb_we(we),.o_wb_cyc(cyc),.i_wb_rdt(32'h12345678),.i_wb_ack(ack),
 .i_wb_error(1'b0),.o_read_data(rdata),.o_read_data_toggle(toggle),
 .o_read_complete(complete),.o_data_busy(busy),.o_address_error_set(ae),
 .o_wb_error_set(be),.o_overflow_set(ov),.o_write_done(wd));
task check(input condition, input integer id);
begin checks=checks+1; if(condition !== 1'b1) $fatal(1,"B=%0d D=%0d check=%0d adr=%h cyc=%b ae=%b wd=%b",B,D,id,adr,cyc,ae,wd); end
endtask
task setaddr(input [23:0] a,input exp_error);
begin
 @(negedge clk); tok={1'b1,8'h01,a}; valid=1;
 @(posedge clk); #1; check(ae===exp_error,10);
 @(negedge clk); valid=0;
end endtask
task transfer(input [31:0] expected,input expect_ok,input isread);
begin
 @(negedge clk); tok=isread? {1'b1,8'h03,24'd0} : {1'b0,32'hdeadbeef};
 valid=1; wr=!isread; rd=isread; #1;
 check(cyc===expect_ok,20);
 if(expect_ok) begin check(adr===expected,21); check(we===!isread,22); end
 @(posedge clk); #1; check(ae===!expect_ok,23);
 @(negedge clk); valid=0;
 if(expect_ok) begin
   ack=1; @(posedge clk); #1;
   check(wd===!isread,24); check(cyc===0,25);
   @(negedge clk); ack=0;
   if(isread && D) begin cap=1; @(posedge clk); #1; @(negedge clk); cap=0; end
 end
end endtask
initial begin
 repeat(2) @(posedge clk); @(negedge clk); rst=0;
 setaddr(24'd28,0); transfer(28,1,0);
 transfer(32,!B,0);
 setaddr(24'd32,B); transfer(32,!B,0);
 setaddr(24'd3,A); transfer(0,!A,0);
 setaddr(24'd64,B); transfer(0,!B,0);
 setaddr(24'd24,0); transfer(24,1,1); transfer(28,1,1);
 transfer(32,!B,1);
 setaddr(24'd60,B); transfer(60,!B,0);
 if(!B) transfer(0,1,0);
 $display("PASS bounds=%0d defer=%0d alignment=%0d checks=%0d",B,D,A,checks); done=1;
end
endmodule
module bounds_tb;
reg clk=0; always #5 clk=!clk;
wire [7:0] done;
genvar b,d,a;
generate for(b=0;b<2;b=b+1) begin
 for(d=0;d<2;d=d+1) begin
  for(a=0;a<2;a=a+1) begin
   case_mode #(b,d,a) u(clk,done[b*4+d*2+a]);
  end
 end
end endgenerate
initial begin wait(&done); $display("PASS all bounds/alignment modes"); $finish; end
initial begin #100000; $fatal(1,"timeout"); end
endmodule
