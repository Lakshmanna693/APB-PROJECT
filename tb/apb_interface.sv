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
default input #2 output #3;
output presetn;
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
default input #2 output #3;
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



/********************* ASERTION ***************************/


property  apb_protocal_validation;
@(posedge pclk)
disable iff(!presetn)
$rose(psel) ##1 penable |=> ##[0:5]pready;

endproperty

apb_label:assert property(apb_protocal_validation);

property p1;
@(posedge pclk)
disable iff(!presetn)
(psel && !pready) |=> $stable(paddr);
endproperty
a1: assert property(p1);

property p2;
@(posedge pclk)
disable iff(!presetn)
(psel && !pready) |=> $stable(pwrite);
endproperty

a2: assert property(p2);

property p3;
@(posedge pclk)
disable iff(!presetn)
(psel && !pready) |=> $stable(pwdata);
endproperty
a3:assert property(p3);

endinterface
`endif
