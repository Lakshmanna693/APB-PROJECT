`ifndef apb_driver
`define apb_driver

// Define master clocking block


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

// Drive one APB setup cycle followed by an access phase.
task run_phase(uvm_phase phase);
  super.run_phase(phase);
  wait (apb_interface_h.presetn === 1'b1);
  @(apb_interface_h.master_cb);
  apb_interface_h.master_cb.psel <= 0;
  apb_interface_h.master_cb.penable <= 0;
  apb_interface_h.master_cb.pwrite <= 0;
  apb_interface_h.master_cb.paddr <= 0;
  apb_interface_h.master_cb.pwdata <= 0;
  forever begin
    seq_item_port.get_next_item(apb_transaction_h);
    @(apb_interface_h.master_cb);
    apb_interface_h.master_cb.psel <= 1;
    apb_interface_h.master_cb.penable <= 0;
    apb_interface_h.master_cb.pwrite <= apb_transaction_h.pwrite;
    apb_interface_h.master_cb.paddr <= apb_transaction_h.paddr;
    apb_interface_h.master_cb.pwdata <= apb_transaction_h.pwdata;
    @(apb_interface_h.master_cb);
    apb_interface_h.master_cb.penable <= 1;
    do begin
      @(apb_interface_h.master_cb);
      if (apb_interface_h.master_cb.presetn !== 1'b1)
        `uvm_fatal("DRIVER", "Reset asserted during an APB transfer")
    end while (apb_interface_h.master_cb.pready !== 1'b1);
    apb_interface_h.master_cb.psel <= 0;
    apb_interface_h.master_cb.penable <= 0;
    seq_item_port.item_done();
  end
endtask

endclass
`endif
