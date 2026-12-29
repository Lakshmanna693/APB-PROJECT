`ifndef apb_monitor
`define apb_monitor

// Define monitor clocking block


class apb_monitor extends uvm_monitor;

// Factory registration
`uvm_component_utils(apb_monitor);

// virtual handle for interface
virtual apb_interface apb_interface_h;

//Declaring analysis port
uvm_analysis_port#(apb_transaction) mon_ap;


//handle for transaction class
apb_transaction apb_transaction_h;

//varibles for dec for wait cycle
int wait_cycle;
int a;

//Construct
function new(string name ="apb_monitor",uvm_component parent=null);
super.new(name,parent);
endfunction

//Build phase
function void build_phase(uvm_phase phase);
super.build_phase(phase);
apb_transaction_h = apb_transaction::type_id::create("apb_transaction_h");
//Mem for analysis ports
mon_ap = new("mon_ap",this);

//configration object for monitor
if(!uvm_config_db#(virtual apb_interface )::get(this,"","vif",apb_interface_h))begin
`uvm_fatal(get_full_name(),{" VIRTUAL INTERFACE MUST BE SET: ","vif"});
end
endfunction

//Connect phase
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction

// Publish a fresh transaction only when an access completes.
task run_phase(uvm_phase phase);
  apb_transaction tr;
  super.run_phase(phase);
  forever begin
    @(apb_interface_h.monitor_cb);
    if (apb_interface_h.monitor_cb.presetn === 1'b1 &&
        apb_interface_h.monitor_cb.psel === 1'b1 &&
        apb_interface_h.monitor_cb.penable === 1'b1 &&
        apb_interface_h.monitor_cb.pready === 1'b1) begin
      tr = apb_transaction::type_id::create("tr");
      tr.presetn = apb_interface_h.monitor_cb.presetn;
      tr.psel = apb_interface_h.monitor_cb.psel;
      tr.penable = apb_interface_h.monitor_cb.penable;
      tr.pready = apb_interface_h.monitor_cb.pready;
      tr.pwrite = apb_interface_h.monitor_cb.pwrite;
      tr.paddr = apb_interface_h.monitor_cb.paddr;
      tr.pwdata = apb_interface_h.monitor_cb.pwdata;
      tr.prdata = apb_interface_h.monitor_cb.prdata;
      tr.pslverr = apb_interface_h.monitor_cb.pslverr;
      mon_ap.write(tr);
    end
  end
endtask

endclass
`endif
