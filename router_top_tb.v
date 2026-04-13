module router_top_tb;

parameter cycle = 10;

reg clock;
reg resetn;
reg pkt_valid;
reg read_enb_0, read_enb_1, read_enb_2;
reg [7:0] data_in;

wire [7:0] data_out_0, data_out_1, data_out_2;
wire vld_out_0, vld_out_1, vld_out_2;
wire err, busy;

integer i;

router_top DUT (
    .clock(clock),
    .resetn(resetn),
    .read_enb_0(read_enb_0),
    .read_enb_1(read_enb_1),
    .read_enb_2(read_enb_2),
    .pkt_valid(pkt_valid),
    .data_in(data_in),
    .data_out_0(data_out_0),
    .data_out_1(data_out_1),
    .data_out_2(data_out_2),
    .vld_out_0(vld_out_0),
    .vld_out_1(vld_out_1),
    .vld_out_2(vld_out_2),
    .err(err),
    .busy(busy)
);

///////////////////////////
// clock generation
///////////////////////////
initial
begin
    clock = 1'b0;
    forever #(cycle/2) clock = ~clock;
end

///////////////////////////
// initialize task
///////////////////////////
task initialize;
begin
    resetn     = 1'b0;
    pkt_valid  = 1'b0;
    read_enb_0 = 1'b0;
    read_enb_1 = 1'b0;
    read_enb_2 = 1'b0;
    data_in    = 8'b0;
end
endtask

///////////////////////////
// reset task
///////////////////////////
task reset_dut;
begin
    @(negedge clock);
    resetn = 1'b0;
    @(negedge clock);
    resetn = 1'b1;
end
endtask

///////////////////////////
// wait until busy = 0
///////////////////////////
task wait_busy_low;
begin
    while(busy)
        @(negedge clock);
end
endtask

///////////////////////////
// send one packet task
// addr = 2'b00 -> FIFO0
// addr = 2'b01 -> FIFO1
// addr = 2'b10 -> FIFO2
///////////////////////////
task send_packet;
input [1:0] addr;
input [5:0] len;
reg [7:0] header;
reg [7:0] parity;
begin
    header = {len, addr};
    parity = header;

    wait_busy_low;
    @(negedge clock);
    pkt_valid = 1'b1;
    data_in   = header;

    // payload bytes
    for(i = 1; i <= len; i = i + 1)
    begin
        wait_busy_low;
        @(negedge clock);
        data_in  = i;
        parity   = parity ^ i;
        pkt_valid = 1'b1;
    end

    // parity byte
    wait_busy_low;
    @(negedge clock);
    pkt_valid = 1'b0;
    data_in   = parity;

    @(negedge clock);
    data_in   = 8'b0;
end
endtask

///////////////////////////
// read from FIFO0
///////////////////////////
task read_fifo0;
input integer n;
integer j;
begin
    for(j = 0; j < n; j = j + 1)
    begin
        @(negedge clock);
        read_enb_0 = 1'b1;
        @(negedge clock);
        read_enb_0 = 1'b0;
    end
end
endtask

///////////////////////////
// read from FIFO1
///////////////////////////
task read_fifo1;
input integer n;
integer j;
begin
    for(j = 0; j < n; j = j + 1)
    begin
        @(negedge clock);
        read_enb_1 = 1'b1;
        @(negedge clock);
        read_enb_1 = 1'b0;
    end
end
endtask

///////////////////////////
// read from FIFO2
///////////////////////////
task read_fifo2;
input integer n;
integer j;
begin
    for(j = 0; j < n; j = j + 1)
    begin
        @(negedge clock);
        read_enb_2 = 1'b1;
        @(negedge clock);
        read_enb_2 = 1'b0;
    end
end
endtask

///////////////////////////
// monitor
///////////////////////////
initial
begin
    $monitor("time=%0t resetn=%b busy=%b pkt_valid=%b data_in=%h read0=%b read1=%b read2=%b vld0=%b vld1=%b vld2=%b data_out_0=%h data_out_1=%h data_out_2=%h err=%b",
              $time, resetn, busy, pkt_valid, data_in, read_enb_0, read_enb_1, read_enb_2,
              vld_out_0, vld_out_1, vld_out_2, data_out_0, data_out_1, data_out_2, err);
end

///////////////////////////
// stimulus
///////////////////////////
initial
begin
    initialize;
    reset_dut;

    // packet to FIFO0
    // len = 3 payload bytes
    send_packet(2'b00, 6'd3);

    repeat(5) @(negedge clock);
    read_fifo0(4);   // header + 3 payload bytes

    repeat(10) @(negedge clock);

    // packet to FIFO1
    // len = 2 payload bytes
    send_packet(2'b01, 6'd2);

    repeat(5) @(negedge clock);
    read_fifo1(3);   // header + 2 payload bytes

    repeat(10) @(negedge clock);

    // packet to FIFO2
    // len = 4 payload bytes
    send_packet(2'b10, 6'd4);

    repeat(5) @(negedge clock);
    read_fifo2(5);   // header + 4 payload bytes

    repeat(20) @(negedge clock);
    $finish;
end

endmodule