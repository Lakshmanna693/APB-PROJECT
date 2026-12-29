`ifndef apb_env
`define apb_env


class apb_env extends uvm_env;

// Factory registration
`uvm_component_utils(apb_env);

//Handles for agent,scoreboard and coverage
apb_agent apb_agent_h;
apb_scoreboard apb_scoreboard_h;
apb_coverage apb_coverage_h;

//construct
function new(string name ="apb_env",uvm_component parent=null);
super.new(name,parent);
endfunction :new

//Build phase
function void build_phase(uvm_phase phase);
super.build_phase(phase);
apb_agent_h = apb_agent::type_id::create("apb_agent_h",this);
apb_scoreboard_h = apb_scoreboard::type_id::create("apb_scoreboard_h",this);
apb_coverage_h = apb_coverage::type_id::create("apb_coverage_h",this);
endfunction

//Connect phase
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
apb_agent_h.apb_monitor_h.mon_ap.connect(apb_scoreboard_h.scoreboard_port.analysis_export);
apb_agent_h.apb_monitor_h.mon_ap.connect(apb_coverage_h.analysis_export);
endfunction

endclass:apb_env

`endif
