`ifndef apb_sequencer
`define apb_sequencer


class apb_sequencer extends uvm_sequencer#(apb_transaction);

// Factory registration
`uvm_component_utils(apb_sequencer);

//construct
function new(string name ="apb_sequencer",uvm_component parent=null);
super.new(name,parent);
endfunction

endclass
`endif
