`ifndef apb_slverr_test
`define apb_slverr_test


class apb_slverr_test extends apb_test;

// Factory registration
`uvm_component_utils(apb_slverr_test);

//Construct
function new(string name = "apb_slverr_sequence" ,uvm_component parent =null);
super.new(name,parent);
endfunction

//Build phase
virtual function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction

//Run phase
virtual task run_phase(uvm_phase phase);
//`uvm_info("apb_read_sequence","inside runtask of test",UVM_LOW);
//`uvm_info("apb_read_sequence","Before calling run task of env",UVM_LOW);
apb_sequence_h = apb_sequence::type_id::create("apb_sequence_h");
phase.raise_objection(this);
apb_sequence_h.count = 10;
apb_sequence_h.read_write = 0;
apb_sequence_h.pwrite = 0;
apb_sequence_h.error = 1;
apb_sequence_h.start(apb_env_h.apb_agent_h.apb_sequencer_h);
phase.drop_objection(this);
endtask

endclass
`endif
