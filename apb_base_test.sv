`ifndef apb_base_test
`define apb_base_test


class apb_base_test extends uvm_test;

// Factory registration
`uvm_component_utils(apb_base_test)
// Handle for sequence and env
apb_env apb_env_h;
apb_sequence apb_sequence_h;


function new(string name = "apb_base_test",uvm_component parent = null);
super.new(name,parent);

endfunction : new

function void build_phase(uvm_phase phase);
super.build_phase(phase);
apb_env_h=apb_env::type_id::create("apb_env_h",this);
apb_sequence_h=apb_sequence::type_id::create("apb_sequence_h");

endfunction : build_phase
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
print();
endfunction : connect_phase

//write only
task set_write_config();

apb_sequence_h.count = 10;
apb_sequence_h.read_write = 0;
apb_sequence_h.pwrite = 1;
apb_sequence_h.error = 0;

endtask

//read only
task set_read_config();

apb_sequence_h.count = 10;
apb_sequence_h.read_write = 0;
apb_sequence_h.pwrite = 0;
apb_sequence_h.error = 0;

endtask

//read and write  only
task set_read_write_config();

apb_sequence_h.count = 10;
apb_sequence_h.read_write = 1;
apb_sequence_h.pwrite = 0;
apb_sequence_h.error = 0;

endtask

//slverr only
task set_slverr_config();

apb_sequence_h.count = 10;
apb_sequence_h.read_write = 0;
apb_sequence_h.pwrite = 0;
apb_sequence_h.error = 1;

endtask

task run_seq();
apb_sequence_h.start(apb_env_h.apb_agent_h.apb_sequencer_h);
endtask

endclass
`endif
