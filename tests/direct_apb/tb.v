module tb;
reg clk=0,rst=1,v=0,wr=0,ready=0; always #5 clk=~clk;
reg [31:0] addr=0,wd=0,rd=0;
wire cr,rv,en,aw; wire [0:0] sel; wire [7:0] pa; wire [31:0] q,pd;
DirectApbBridge dut(.io_pipelinedMemoryBus_cmd_valid(v),.io_pipelinedMemoryBus_cmd_ready(cr),.io_pipelinedMemoryBus_cmd_payload_write(wr),.io_pipelinedMemoryBus_cmd_payload_address(addr),.io_pipelinedMemoryBus_cmd_payload_data(wd),.io_pipelinedMemoryBus_cmd_payload_mask(4'hf),.io_pipelinedMemoryBus_rsp_valid(rv),.io_pipelinedMemoryBus_rsp_payload_data(q),.io_apb_PADDR(pa),.io_apb_PSEL(sel),.io_apb_PENABLE(en),.io_apb_PREADY(ready),.io_apb_PWRITE(aw),.io_apb_PWDATA(pd),.io_apb_PRDATA(rd),.io_apb_PSLVERROR(1'b0),.io_mainClk(clk),.resetCtrl_systemReset(rst));
task transact(input bit writeop,input [7:0] a,input [31:0] data,input integer waits);
integer i;
begin
 @(negedge clk); v=1; wr=writeop; addr=a; wd=data; ready=0; rd=data^32'h55aa1234;
 #1; if(!sel || en || cr || pa!==a || aw!==writeop || pd!==data) $fatal(1,"setup");
 @(negedge clk); if(!sel || !en || cr) $fatal(1,"access");
 repeat(waits) begin @(negedge clk); if(!sel || !en || cr || pa!==a || pd!==data) $fatal(1,"wait"); end
 ready=1; #1; if(!cr) $fatal(1,"ready");
 @(negedge clk); v=0; ready=0; #1;
 if(rv!==!writeop) $fatal(1,"response valid");
 if(!writeop && q!==(data^32'h55aa1234)) $fatal(1,"response data");
end endtask
initial begin repeat(2) @(negedge clk); rst=0;
 transact(0,8'h04,32'h12345678,3); transact(1,8'h20,32'hdeadbeef,2);
 transact(0,8'h08,32'h98765432,0); transact(1,8'h00,32'h123,0);
 $display("PASS APB setup/access wait read write response"); $finish;
end
endmodule