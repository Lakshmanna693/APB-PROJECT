`timescale 1ns/1ps
`ifndef apb_interface
`define apb_interface


//interface apb_interface #(DATA_WIDTH-32,ADDR_WIDTH-32);
interface apb_interface (input reg pclk);


//GLOBAL SIGNAL LIST OF APB 3 VERSION 2.0
logic                       presetn;

//CONTROL SIGNAL LIST OF APB 3 VERSION 2.0

logic                       psel;
logic                       penable;
logic                       pready;

//SIDE BAND SIGNAL LIST OF APB 3 VERSION 2.0

logic                      pwrite;
//  logic[ADDAR_WIDTH-1:0]   paddr;
//  logic[DATA_WIDTH-1:0]    pdata;
//  logic[ADDAR_WIDTH-1:0]   pwdata;
logic   [31:0]            paddr;
logic   [31:0]            prdata;
logic   [31:0]            pwdata;


// logic                      prdata;
logic                      pslverr;

//FOR APB 3 VERSION 2.0

// logic                      pprot;
//  logic                     pstrb;



//CLOCKING BLOCK FOR SYNCRONIZATION
clocking master_cb @(posedge pclk);
default input #1step output #0;
input  presetn;
output psel;
output penable;
output pwrite;
output paddr;
output pwdata;

input  prdata;
input  pslverr;
input  pready;
endclocking : master_cb
clocking monitor_cb @(posedge pclk);
default input #1step output #0;
input presetn;
input psel;
input penable;
input pwrite;
input paddr;
input pwdata;

input  prdata;
input  pslverr;
input  pready;
endclocking : monitor_cb


// MODPORT FOR DUT

modport slave_mp (
input presetn,
input psel,
input penable,
input pwrite,
input paddr,
input pwdata,

output  prdata,
output  pslverr,
output  pready
);
//endmodport



// Check setup-to-access sequencing and stable controls during wait states.
property setup_to_access;
  @(posedge pclk) disable iff (!presetn)
  (psel && !penable) |=> (psel && penable && $stable(paddr) &&
    $stable(pwrite) && (!$past(pwrite) || $stable(pwdata)));
endproperty
a_setup: assert property (setup_to_access);

property stable_during_wait;
  @(posedge pclk) disable iff (!presetn)
  (psel && penable && !pready) |=> (psel && penable && $stable(paddr) &&
    $stable(pwrite) && (!$past(pwrite) || $stable(pwdata)));
endproperty
a_wait: assert property (stable_during_wait);

a_select: assert property (@(posedge pclk) disable iff (!presetn) penable |-> psel);
endinterface
`endif
