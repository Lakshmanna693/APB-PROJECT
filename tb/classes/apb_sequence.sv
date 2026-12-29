`ifndef apb_sequence
`define apb_sequence


class apb_sequence extends uvm_sequence#(apb_transaction);

// Factory registration
`uvm_object_utils(apb_sequence);

//Handle for transaction
apb_transaction apb_transaction_h;

//varible dec for read_write and error operation
bit [7:0]count;
bit read_write;
bit error;
bit pwrite;

//Construct
function new(string name ="apb_sequence");
super.new(name);
endfunction

//Body Method
task body ();
apb_transaction_h=apb_transaction::type_id::create("apb_transaction_h");
//  forever begin
repeat(count)begin
if(pwrite && !error && !read_write)begin
start_item(apb_transaction_h);
$display($time,"Randomizing with write operation");
if (!apb_transaction_h.randomize() with {pwrite == 1;})
  `uvm_fatal("SEQ", "Write randomization failed")
apb_transaction_h.display("SEQUENCE");
finish_item(apb_transaction_h);
end
else if(!pwrite && !error && !read_write)begin
start_item(apb_transaction_h);
$display($time,"Randomizing with read operation");
if (!apb_transaction_h.randomize() with {pwrite == 0;})
  `uvm_fatal("SEQ", "Read randomization failed")
apb_transaction_h.display("SEQUENCE");
finish_item(apb_transaction_h);
end
else if(!pwrite && !error && read_write)begin
start_item(apb_transaction_h);
$display($time,"Randomizing with write and read operation");
if (!apb_transaction_h.randomize() with {pwrite == 1;})
  `uvm_fatal("SEQ", "Write randomization failed")
apb_transaction_h.display("SEQUENCE");
finish_item(apb_transaction_h);
// Read back the same address after the write completes.
start_item(apb_transaction_h);
apb_transaction_h.pwrite = 0;
apb_transaction_h.pwdata = 0;
finish_item(apb_transaction_h);
end
else begin
start_item(apb_transaction_h);
$display($time,"Randomizing with error");
if (!apb_transaction_h.randomize() with {paddr == 32'hffff_ffff;})
  `uvm_fatal("SEQ", "Error randomization failed")
apb_transaction_h.display("SEQUENCE");
finish_item(apb_transaction_h);
end
end

endtask


endclass

`endif
