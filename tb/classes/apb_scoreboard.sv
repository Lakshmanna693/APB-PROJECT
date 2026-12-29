`ifndef apb_scoreboard
`define apb_scoreboard
class apb_scoreboard extends uvm_scoreboard;

// Factory registration
`uvm_component_utils(apb_scoreboard);

//Tlm analysis fifo port
uvm_tlm_analysis_fifo#(apb_transaction) scoreboard_port;

//Handle for transaction
apb_transaction apb_transaction_h;

//Virtual handle for interface
virtual apb_interface apb_interface_h;

//Men declaration
bit[31:0] mem [0:255];

//construct
function new(string name ="apb_scoreboard",uvm_component parent=null);
super.new(name,parent);
endfunction

//Build phase
function void build_phase(uvm_phase phase);
super.build_phase(phase);
//configaration object for scoreboard
if(!uvm_config_db#(virtual apb_interface)::get(this,"","vif",apb_interface_h))begin
`uvm_fatal(get_full_name(),{"NO INTERFACE IS NOT CONNECTED","vif"});
end
// create mem for fifo port
scoreboard_port= new("scoreboard_port",this);
endfunction

//Run phase
task run_phase(uvm_phase phase);
foreach (mem[i])mem[i]=i;
forever begin
scoreboard_port.get(apb_transaction_h);
if(apb_transaction_h.paddr>255)continue;
if(apb_transaction_h.pwrite)begin
`uvm_info("SCOREBOARD",$sformatf("WRITE STORED |paddr=%0d |pwdata=%0d",apb_transaction_h.paddr,apb_transaction_h.pwdata),UVM_LOW)
mem[apb_transaction_h.paddr] = apb_transaction_h.pwdata;
end
else if(mem[apb_transaction_h.paddr] == apb_transaction_h.prdata)
`uvm_info("SCOREBOARD",$sformatf("DATA MATCH |paddr=%0d |prdata=%0d",apb_transaction_h.paddr,apb_transaction_h.prdata),UVM_LOW)

else
`uvm_error("SCOREBOARD",$sformatf("DATA MISMATCH | paddr=%0d exp=%0d got=%0d |",apb_transaction_h.paddr,mem[apb_transaction_h.paddr],apb_transaction_h.prdata))
end

endtask


endclass

`endif
