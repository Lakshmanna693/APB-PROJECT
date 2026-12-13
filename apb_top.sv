/*%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
CLASS        : apb_top.sv
START DATE   : 10/11/2026
DESCRIPTION  : Instantiation and connects the DUT and TB
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%*/
`ifndef apb_top
`define apb_top



import uvm_pkg::*;
`include "uvm_macros.svh"

`include "apb_interface.sv"
`include "apb_transaction.sv"
`include "apb_sequence.sv"
`include "apb_sequencer.sv"
`include "apb_driver.sv"
`include "apb_monitor.sv"
`include "apb_scoreboard.sv"
`include "apb_coverage.sv"
`include "apb_agent.sv"
`include "apb_env.sv"
`include "apb_base_test.sv"
`include "apb_test.sv"
//`include "apb_read_test.sv"
//`include "apb_write_test.sv"
//`include "apb_read_write_test.sv"
//`include "apb_slverr_test.sv"
`include "apb_slave_design.sv"



module apb_top;

//declaring clock
reg clk;
//Interface instantiation
apb_interface intf(clk);
//DUT  instantiation
apb_slave dut(intf);
//Test instantiation

//clock genration of 100MHz
always #5 clk = ~clk;


initial begin
clk = 1'b0;
//Driving reset
intf.presetn = 1'b0;
@(posedge clk);
@(posedge clk);
intf.presetn = 1'b1;
//    @(posedge clk);
//    @(posedge clk);
//    intf.presetn = 1'b1;
end

// Set virtual interface and passing it to lower hierarchy
initial begin
uvm_config_db#(virtual apb_interface)::set(null ,"uvm_test_top.apb_env_h.*","vif",intf);
run_test("apb_test");
end

/*initial begin
#1250 intf.presetn = 1'b0;
#30 intf.presetn = 1'b1;
end
initial begin
#3000 $finish;
end*/

endmodule
`endif
