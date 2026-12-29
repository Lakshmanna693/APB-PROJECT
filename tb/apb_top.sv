`timescale 1ns/1ps
module apb_top;
  import uvm_pkg::*;
  import apb_uvm_pkg::*;

  bit clk = 0;
  always #5 clk = ~clk;
  apb_interface intf(clk);
  apb_slave dut(intf);

  initial begin
    intf.presetn = 0;
    repeat (2) @(posedge clk);
    @(negedge clk);
    intf.presetn = 1;
  end

  initial begin
    uvm_config_db#(virtual apb_interface)::set(null, "uvm_test_top.apb_env_h.*", "vif", intf);
    run_test("apb_test");
  end
endmodule
