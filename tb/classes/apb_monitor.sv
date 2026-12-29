`ifndef apb_monitor
`define apb_monitor

// Define monitor clocking block
`define vint apb_interface_h.monitor_cb

class apb_monitor extends uvm_monitor;

// Factory registration
`uvm_component_utils(apb_monitor);

// virtual handle for interface
virtual apb_interface apb_interface_h;

//Declaring analysis port
uvm_analysis_port#(apb_transaction) mon_ap;
uvm_analysis_port#(apb_transaction) cov_ap;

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
cov_ap = new("cov_ap",this);
//configration object for monitor
if(!uvm_config_db#(virtual apb_interface )::get(this,"","vif",apb_interface_h))begin
`uvm_fatal(get_full_name(),{" VIRTUAL INTERFACE MUST BE SET: ","vif"});
end
endfunction

//Connect phase
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction

//Run phasse
task run_phase(uvm_phase phase);
super.run_phase(phase);
fork
monitor();
cov_sample();
join
endtask

//Monitor logic
task monitor();
forever begin
@(`vint);

//setup phase
if(apb_interface_h.psel && !apb_interface_h.penable)begin
@(`vint);
//access phase
if(!apb_interface_h.penable)
`uvm_error("MON","penable not asserted in access phase")
else begin
wait_cycle=0;
while(!apb_interface_h.pready)begin
if(wait_cycle>5)begin
`uvm_error("MON","pready timeout")
break;
end
wait_cycle++;
@(`vint);
end
if(apb_interface_h.pready)begin
apb_transaction_h.psel    = apb_interface_h.psel;
apb_transaction_h.penable     = apb_interface_h.penable;
apb_transaction_h.pready    = apb_interface_h.pready;
apb_transaction_h.pwrite    = apb_interface_h.pwrite;
apb_transaction_h.paddr     = apb_interface_h.paddr;
apb_transaction_h.pwdata    = apb_interface_h.pwdata;
apb_transaction_h.prdata    = apb_interface_h.prdata;
apb_transaction_h.pslverr   = apb_interface_h.pslverr;

// apb_transaction_h.display("MONITOR");
`uvm_info("MONITOR",$sformatf("|pwrite=%0d |paddr=%0d | pradta=%0d | pwdata=%0d |pready=%0d |pslverr=%0d",apb_transaction_h.pwrite,apb_transaction_h.paddr,apb_transaction_h.prdata,apb_transaction_h.pwdata,apb_transaction_h.pready,apb_transaction_h.pslverr),UVM_LOW)
mon_ap.write(apb_transaction_h);
end
end
end
end
endtask


task cov_sample();
apb_transaction t;
forever begin
@(`vint);
t=apb_transaction::type_id::create("t");
t.psel =apb_interface_h.psel;
t.penable =apb_interface_h.penable;
t.pready =apb_interface_h.pready;
t.pwrite =apb_interface_h.pwrite;
t.paddr =apb_interface_h.paddr;
t.pslverr =apb_interface_h.pslverr;
cov_ap.write(t);
end
endtask

endclass
`endif
