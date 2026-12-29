`ifndef apb_read_test
`define apb_read_test


class apb_read_test extends apb_test;

// Factory registration
`uvm_component_utils(apb_read_test);

//Handle for sequence
apb_sequence apb_sequence_h;

//Construct
function new(string name = "apb_read_sequence" ,uvm_component parent =null);
super.new(name,parent);
endfunction

//Build phase
virtual function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction

//Run phase
virtual task run_phase(uvm_phase phase);
phase.raise_objection(this);
#20;
apb_sequence_h = apb_sequence :: type_id :: create("apb_sequence_h");
apb_sequence_h.count = 10;
apb_sequence_h.read_write = 0;
apb_sequence_h.pwrite = 0;
apb_sequence_h.error = 0;
apb_sequence_h.start(apb_env_h.apb_agent_h.apb_sequencer_h);
phase.drop_objection(this);
endtask

endclass
`endif
