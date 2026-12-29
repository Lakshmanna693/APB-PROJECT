`ifndef apb_driver
`define apb_driver

// Define master clocking block
`define vintf apb_interface_h.master_cb

class apb_driver extends uvm_driver#(apb_transaction);

// Factory registration
`uvm_component_utils(apb_driver)

//virtual handle for interface
virtual apb_interface apb_interface_h;

//Handle for transaction
apb_transaction apb_transaction_h;

//varible dec for wait count
int wait_count =0;

//construct
function new(string name ="apb_driver",uvm_component parent=null);
super.new(name,parent);
`uvm_info("apb_driver","This is apb_driver class",UVM_LOW);
endfunction :new

//Build phase
function void build_phase(uvm_phase phase);
super.build_phase(phase);
//configration for driver
if(!uvm_config_db#(virtual apb_interface)::get(this,"","vif",apb_interface_h))begin
`uvm_fatal(get_full_name(),{"NO INTERFACE IS NOT CONNECTED","vif"});
end
apb_transaction_h=apb_transaction::type_id::create("apb_transaction_h");
endfunction

//run phase
task run_phase(uvm_phase phase);
super.run_phase(phase);
reset_logic();
forever begin
seq_item_port.get_next_item(apb_transaction_h);
driver_logic();
seq_item_port.item_done();
end
endtask

//reset logic
task reset_logic();
do begin
$display("inside reset logic");
apb_interface_h.psel      <=1'b0;
apb_interface_h.penable   <=1'b0;
apb_interface_h.pwrite    <=1'b0;
apb_interface_h.paddr     <=1'b0;
apb_interface_h.pwdata    <=1'b0;
@(`vintf);
end
while(apb_interface_h.presetn==1'b0 || apb_interface_h.presetn ==1'bx ||apb_interface_h.presetn==1'bz);

endtask

//driver logic
task driver_logic();
`uvm_info("DRIVER",$sformatf("   |pwrite=%0d |paddr=%0d |prdata=%0d | pwdata=%0d | pready=%0d |  pslverr=%0d",apb_transaction_h.pwrite,apb_transaction_h.paddr,apb_transaction_h.prdata,apb_transaction_h.pwdata,apb_transaction_h.pready,apb_transaction_h.pslverr),UVM_LOW)
//setup phase
`vintf.psel <=1'b1;
if(apb_transaction_h.pwrite)begin
`vintf.pwrite  <= apb_transaction_h.pwrite;
`vintf.paddr   <= apb_transaction_h.paddr;
`vintf.pwdata  <= apb_transaction_h.pwdata;
end
else begin
`vintf.pwrite  <= apb_transaction_h.pwrite;
`vintf.paddr   <= apb_transaction_h.paddr;
end
@(`vintf);
if(!apb_interface_h.presetn==1 || $isunknown(apb_interface_h.presetn))begin
reset_logic();
end
else begin
`vintf.penable <= 1'b1;
@(`vintf);
end

//access state
while(! apb_interface_h.pready)begin
if(!apb_interface_h.presetn==1 || $isunknown(apb_interface_h.presetn))begin
reset_logic();
end
else begin
if(wait_count <=5)begin
wait_count++;
end
end
@(`vintf);
end
wait_count=0;
// $display($time,"after while loop");
if(!apb_interface_h.presetn || $isunknown(apb_interface_h.presetn))begin
reset_logic();
end
else begin
`vintf.psel <=1'b0;
`vintf.penable <=1'b0;
@(`vintf);
end
endtask

endclass

`endif
