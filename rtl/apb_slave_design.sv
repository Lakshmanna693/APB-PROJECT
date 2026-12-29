/*****************************************************
/*
DESIGN BY CHIPEDGE TECHNOLOGIES PVT LTD

*/
//*****************************************************
`ifndef apb_slave
`define apb_slave
module apb_slave(apb_interface dif);

logic [31:0] mem [0:256];
logic [1:0] apb_st;
localparam logic [1:0] SETUP=0;
localparam logic [1:0] W_ENABLE=1;
localparam logic [1:0] R_ENABLE=2;
reg                   busy_rand_enable = 1; //enable random busy
integer               busy_min         = 0; //min busy cycles
integer               busy_max         = 5; //max busy cycles
integer               busy_delay       = 1; //fixed delay for
reg                  err_enable       = 1;
reg [31:0] err_addr = {32{1'b1}};         //error address

// Register map retained from the original APB design.
reg [3:0]  ctl_reg;
reg [1:0]  stat_reg;
reg [31:0] timer_0, timer_1;
integer wait_left;

initial begin
  if ($test$plusargs("zerowaitstate")) begin
    busy_rand_enable = 0;
    busy_delay = 0;
  end
end

task set_random_delay(input integer delay_min, input integer delay_max);
  busy_rand_enable = 1;
  busy_min = delay_min;
  busy_max = delay_max;
endtask

task set_fixed_delay(input integer delay);
  busy_rand_enable = 0;
  busy_delay = delay;
endtask

task set_slverr(input logic [31:0] addr);
  err_enable = 1;
  err_addr = addr;
endtask

// Drive the response during the access phase so the master samples it
// on the same rising edge as PREADY.
always_comb begin
  dif.pready = dif.presetn && dif.psel && dif.penable &&
               ((apb_st == W_ENABLE) || (apb_st == R_ENABLE)) && (wait_left == 0);
  dif.pslverr = dif.psel && dif.penable &&
                ((dif.paddr > 256) || (err_enable && dif.paddr == err_addr));
  dif.prdata = '0;
  if (dif.psel && dif.penable && !dif.pwrite && !dif.pslverr) begin
    case (dif.paddr)
      'h0: dif.prdata = {28'b0, ctl_reg};
      'h4: dif.prdata = timer_0;
      'h8: dif.prdata = timer_1;
      'hc: dif.prdata = {30'b0, stat_reg};
      default: dif.prdata = mem[dif.paddr];
    endcase
  end
end

always @(posedge dif.pclk or negedge dif.presetn) begin
  if (!dif.presetn) begin
    apb_st <= SETUP;
    wait_left <= 0;
    ctl_reg <= '0;
    stat_reg <= '0;
    timer_0 <= 32'hcafe_1234;
    timer_1 <= 32'hface_5678;
    for (int i = 0; i <= 256; i++) mem[i] <= i;
  end else begin
    case (apb_st)
      SETUP: if (dif.psel && !dif.penable) begin
        apb_st <= dif.pwrite ? W_ENABLE : R_ENABLE;
        wait_left <= busy_rand_enable ? $urandom_range(busy_max, busy_min) : busy_delay;
      end
      W_ENABLE, R_ENABLE: begin
        if (!dif.psel) begin
          apb_st <= SETUP;
        end else if (dif.penable) begin
          if (wait_left > 0) begin
            wait_left <= wait_left - 1;
          end else begin
            if (apb_st == W_ENABLE && !dif.pslverr) begin
              case (dif.paddr)
                'h0: ctl_reg <= dif.pwdata[3:0];
                'h4: timer_0 <= dif.pwdata;
                'h8: timer_1 <= dif.pwdata;
                'hc: stat_reg <= dif.pwdata[1:0];
                default: mem[dif.paddr] <= dif.pwdata;
              endcase
            end
            apb_st <= SETUP;
          end
        end
      end
      default: apb_st <= SETUP;
    endcase
  end
end
endmodule
`endif
