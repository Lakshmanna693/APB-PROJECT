`ifndef apb_coverage
`define apb_coverage
class apb_coverage extends uvm_subscriber#(apb_transaction);

// Factory registration
`uvm_component_utils(apb_coverage)

//Handle for transaction
apb_transaction apb_transaction_h;

function new(string name="apb_coverage",uvm_component parent=null);
super.new(name,parent);
cg = new();
endfunction

covergroup cg;
option.per_instance =1;

//read and write
coverpoint apb_transaction_h.pwrite{ bins pwrite={1'b1};
bins pread ={1'b0};}

//select coverage
coverpoint apb_transaction_h.psel{ bins psel_1 ={1'b1};
bins psel_0 ={1'b0};}

//enable coverage
coverpoint apb_transaction_h.penable{ bins setup  ={1'b0};
bins access ={1'b1};}

//ready coverage
coverpoint apb_transaction_h.pready{ bins pready={1'b1};
bins wait_state ={1'b0};}

//error coverage
coverpoint apb_transaction_h.pslverr{ bins no_error={1'b0};
bins  error  ={1'b1};}

//address coverage
coverpoint apb_transaction_h.paddr{bins low_range={[32'h0000_0000:32'h0000_FFFF]};
bins high_range={[32'hFFFF_0000:32'hFFFF_FFFF]};}

endgroup

function void write(apb_transaction t);
apb_transaction_h= t;
cg.sample();
endfunction

endclass
`endif
