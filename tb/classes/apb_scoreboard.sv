`ifndef apb_scoreboard
`define apb_scoreboard
class apb_scoreboard extends uvm_scoreboard;

// Factory registration
`uvm_component_utils(apb_scoreboard)

//Tlm analysis fifo port
uvm_tlm_analysis_fifo#(apb_transaction) scoreboard_port;

//Handle for transaction
apb_transaction apb_transaction_h;

//Virtual handle for interface


// Match the slave's original address map and reset values.
bit [31:0] mem [0:256];

function new(string name ="apb_scoreboard", uvm_component parent=null);
  super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
  super.build_phase(phase);
  scoreboard_port = new("scoreboard_port",this);
endfunction

function void reset_model();
  foreach (mem[i]) mem[i] = i;
  mem[0] = 0;
  mem[4] = 32'hcafe_1234;
  mem[8] = 32'hface_5678;
  mem[12] = 0;
endfunction

task run_phase(uvm_phase phase);
  apb_transaction tr;
  bit expected_error;
  super.run_phase(phase);
  reset_model();
  forever begin
    scoreboard_port.get(tr);
    expected_error = tr.paddr > 256;
    if (tr.pslverr !== expected_error) begin
      `uvm_error("SCOREBOARD", $sformatf("PSLVERR mismatch at %h: expected %0b got %0b", tr.paddr, expected_error, tr.pslverr))
    end
    if (expected_error) continue;
    if (tr.pwrite) begin
      case (tr.paddr)
        0: mem[0] = {28'b0, tr.pwdata[3:0]};
        12: mem[12] = {30'b0, tr.pwdata[1:0]};
        default: mem[tr.paddr] = tr.pwdata;
      endcase
    end else if (tr.prdata !== mem[tr.paddr]) begin
      `uvm_error("SCOREBOARD", $sformatf("Read mismatch at %h: expected %h got %h", tr.paddr, mem[tr.paddr], tr.prdata))
    end else begin
      `uvm_info("SCOREBOARD", $sformatf("Read matched at %h", tr.paddr), UVM_LOW)
    end
  end
endtask

endclass
`endif
