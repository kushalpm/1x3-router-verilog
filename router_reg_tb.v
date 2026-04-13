module router_reg_tb;

parameter cycle = 10;

reg clock;
reg resetn;
reg pkt_valid;
reg fifo_full;
reg rst_int_reg;
reg detect_add;
reg ld_state;
reg laf_state;
reg lfd_state;
reg full_state;
reg [7:0] data_in;

wire parity_done;
wire err;
wire low_pkt_valid;
wire [7:0] dout;

router_reg DUT (
   .clock(clock),
   .resetn(resetn),
   .pkt_valid(pkt_valid),
   .data_in(data_in),
   .fifo_full(fifo_full),
   .rst_int_reg(rst_int_reg),
   .detect_add(detect_add),
   .ld_state(ld_state),
   .laf_state(laf_state),
   .lfd_state(lfd_state),
   .full_state(full_state),
   .low_pkt_valid(low_pkt_valid),
   .parity_done(parity_done),
   .err(err),
   .dout(dout)
);

// clock generation
initial
begin
   clock = 1'b0;
   forever #(cycle/2) clock = ~clock;
end

// reset task
task initialize;
begin
   resetn      = 1'b0;
   pkt_valid   = 1'b0;
   fifo_full   = 1'b0;
   rst_int_reg = 1'b0;
   detect_add  = 1'b0;
   ld_state    = 1'b0;
   laf_state   = 1'b0;
   lfd_state   = 1'b0;
   full_state  = 1'b0;
   data_in     = 8'b0;
end
endtask

task reset_dut;
begin
   @(negedge clock);
   resetn = 1'b0;
   @(negedge clock);
   resetn = 1'b1;
end
endtask

// task to send header
task send_header(input [7:0] header);
begin
   @(negedge clock);
   detect_add = 1'b1;
   pkt_valid  = 1'b1;
   data_in    = header;

   @(negedge clock);
   detect_add = 1'b0;
   lfd_state  = 1'b1;

   @(negedge clock);
   lfd_state  = 1'b0;
end
endtask

// task to send normal payload byte
task send_payload(input [7:0] payload);
begin
   @(negedge clock);
   ld_state   = 1'b1;
   pkt_valid  = 1'b1;
   fifo_full  = 1'b0;
   data_in    = payload;
end
endtask

// task to send parity byte in normal flow
task send_parity(input [7:0] parity);
begin
   @(negedge clock);
   ld_state   = 1'b1;
   pkt_valid  = 1'b0;
   fifo_full  = 1'b0;
   data_in    = parity;

   @(negedge clock);
   ld_state   = 1'b0;
end
endtask

// task to create fifo full condition and store one payload byte
task fifo_full_payload(input [7:0] payload);
begin
   @(negedge clock);
   ld_state   = 1'b1;
   pkt_valid  = 1'b1;
   fifo_full  = 1'b1;
   data_in    = payload;

   @(negedge clock);
   fifo_full  = 1'b0;
   ld_state   = 1'b0;
end
endtask

// task to move stored byte in laf_state
task load_after_full;
begin
   @(negedge clock);
   laf_state = 1'b1;

   @(negedge clock);
   laf_state = 1'b0;
end
endtask

// task to apply internal reset
task apply_rst_int_reg;
begin
   @(negedge clock);
   rst_int_reg = 1'b1;

   @(negedge clock);
   rst_int_reg = 1'b0;
end
endtask

initial
begin
   initialize;
   reset_dut;

   // Test 1: normal packet flow
   // header = 8'h21
   // payload1 = 8'hAA
   // payload2 = 8'h55
   // parity  = 21 ^ AA ^ 55 = DE
   send_header(8'h21);
   send_payload(8'hAA);
   send_payload(8'h55);
   send_parity(8'hDE);

   repeat(2) @(negedge clock);
   apply_rst_int_reg;

   // Test 2: fifo full case with correct parity
   // header = 8'h42
   // payload1 = 8'h11
   // payload2 goes during fifo full = 8'h22
   // parity = 42 ^ 11 ^ 22 = 71
   send_header(8'h42);
   send_payload(8'h11);
   fifo_full_payload(8'h22);

   // parity arrives while packet valid is low
   @(negedge clock);
   ld_state   = 1'b1;
   pkt_valid  = 1'b0;
   fifo_full  = 1'b0;
   data_in    = 8'h71;

   @(negedge clock);
   ld_state   = 1'b0;

   // now release stored data
   load_after_full();

   repeat(2) @(negedge clock);
   apply_rst_int_reg;

   // Test 3: error case
   // header = 8'h12
   // payload = 8'h34
   // correct parity = 26, give wrong parity = 00
   send_header(8'h12);
   send_payload(8'h34);
   send_parity(8'h00);

   repeat(5) @(negedge clock);
   $finish;
end

initial
begin
   $monitor("time=%0t resetn=%b pkt_valid=%b detect_add=%b lfd_state=%b ld_state=%b laf_state=%b fifo_full=%b data_in=%h dout=%h low_pkt_valid=%b parity_done=%b err=%b internal_parity=%h packet_parity=%h",
             $time, resetn, pkt_valid, detect_add, lfd_state, ld_state, laf_state, fifo_full, data_in, dout, low_pkt_valid, parity_done, err, DUT.internal_parity, DUT.packet_parity);
end

endmodule