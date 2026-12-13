`ifndef apb_test
`define apb_test


class apb_test extends apb_base_test;

// Factory registration
`uvm_component_utils(apb_test);

//Construct
function new(string name ="apb_test",uvm_component parent=null);
super.new(name,parent);
`uvm_info("apb_test","This is apb_test class",UVM_LOW);
endfunction

//Run phase
virtual task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);

//Call write config
set_write_config();
run_seq();

//Call read config
set_read_config();
run_seq();

//Call read and write config
set_read_write_config();
run_seq();

//Call slverr config
set_slverr_config();
run_seq();

phase.drop_objection(this);


endtask

endclass
`endif
