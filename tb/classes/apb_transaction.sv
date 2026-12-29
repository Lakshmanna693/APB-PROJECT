`ifndef apb_transaction
`define apb_transaction

class apb_transaction extends uvm_sequence_item;
//generate values in 0's and 1's =>2 state data type bit

//GLOBAL SIGNAL LIST OF APB 3 VERSION 2.0
bit         presetn;

//CONTROL SIGNAL LIST OF APB 3 VERSION 2.0
bit         psel;
bit         penable;
bit         pready;

//SIDE BAND SIGNAL LIST OF APB 3 VERSION 2.0
rand bit         pwrite;
rand bit[31:0] paddr;
rand bit[31:0] pwdata;
bit[31:0] prdata;
bit         pslverr;
//  logic[ADDAR_WIDTH-1:0]   paddr;
//  logic[DATA_WIDTH-1:0]    pdata;
// logic[ADDAR_WIDTH-1:0]   pwdata;

//Feild Macros fot signals
`uvm_object_utils_begin(apb_transaction)
`uvm_field_int(psel,UVM_ALL_ON)
`uvm_field_int(presetn,UVM_ALL_ON)
`uvm_field_int(penable,UVM_ALL_ON)
`uvm_field_int(pwrite,UVM_ALL_ON)
`uvm_field_int(paddr,UVM_ALL_ON)
`uvm_field_int(pwdata,UVM_ALL_ON)
`uvm_field_int(prdata,UVM_ALL_ON)
`uvm_field_int(pready,UVM_ALL_ON)
`uvm_field_int(pslverr,UVM_ALL_ON)
`uvm_object_utils_end

//Construct
function new(string name ="apb_transaction" );
super.new(name);
endfunction

//constrtaint
constraint c_paddr{soft paddr inside {[0:255]};}
constraint c_pwrite{soft pwrite inside {0,1};}
constraint c_read {solve pwrite before pwdata;
if(!pwrite)pwdata ==0;}

//Display
function void  display(string name);
$display("[%S]pwrite=%0d | paddr=%0d | prdata=%0d | pwdata=%0d | pready=%d | pslverr=%0d ",name,pwrite,paddr,prdata,pwdata,pready,pslverr);
endfunction


endclass : apb_transaction


`endif
