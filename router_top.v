module router_top(
    clock,
    resetn,
    read_enb_0,
    read_enb_1,
    read_enb_2,
    pkt_valid,
    data_in,
    data_out_0,
    data_out_1,
    data_out_2,
    vld_out_0,
    vld_out_1,
    vld_out_2,
    err,
    busy
);

input clock, resetn;
input read_enb_0, read_enb_1, read_enb_2;
input pkt_valid;
input [7:0] data_in;

output [7:0] data_out_0, data_out_1, data_out_2;
output vld_out_0, vld_out_1, vld_out_2;
output err, busy;

wire [7:0] dout;
wire [2:0] write_enb;

wire fifo_full;
wire full_0, full_1, full_2;
wire empty_0, empty_1, empty_2;

wire detect_add;
wire ld_state;
wire laf_state;
wire full_state;
wire lfd_state;
wire write_enb_reg;
wire rst_int_reg;

wire parity_done;
wire low_pkt_valid;
wire soft_reset_0, soft_reset_1, soft_reset_2;

router_fsm FSM (
    .clock(clock),
    .resetn(resetn),
    .pkt_valid(pkt_valid),
    .parity_done(parity_done),
    .fifo_full(fifo_full),
    .soft_reset_0(soft_reset_0),
    .soft_reset_1(soft_reset_1),
    .soft_reset_2(soft_reset_2),
    .low_pkt_valid(low_pkt_valid),
    .fifo_empty_0(empty_0),
    .fifo_empty_1(empty_1),
    .fifo_empty_2(empty_2),
    .data_in(data_in[1:0]),
    .busy(busy),
    .detect_add(detect_add),
    .ld_state(ld_state),
    .laf_state(laf_state),
    .full_state(full_state),
    .write_enb_reg(write_enb_reg),
    .rst_int_reg(rst_int_reg),
    .lfd_state(lfd_state)
);

router_reg REG (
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

router_sync SYNC (
    .detect_add(detect_add),
    .data_in(data_in[1:0]),
    .write_enb_reg(write_enb_reg),
    .clock(clock),
    .resetn(resetn),
    .read_enb_0(read_enb_0),
    .read_enb_1(read_enb_1),
    .read_enb_2(read_enb_2),
    .empty_0(empty_0),
    .empty_1(empty_1),
    .empty_2(empty_2),
    .full_0(full_0),
    .full_1(full_1),
    .full_2(full_2),
    .write_enb(write_enb),
    .fifo_full(fifo_full),
    .vld_out_0(vld_out_0),
    .vld_out_1(vld_out_1),
    .vld_out_2(vld_out_2),
    .soft_reset_0(soft_reset_0),
    .soft_reset_1(soft_reset_1),
    .soft_reset_2(soft_reset_2)
);

router_fifo FIFO0 (
    .clock(clock),
    .resetn(resetn),
    .write_enb(write_enb[0]),
    .soft_reset(soft_reset_0),
    .read_enb(read_enb_0),
    .data_in(dout),
    .lfd_state(lfd_state),
    .empty(empty_0),
    .full(full_0),
    .data_out(data_out_0)
);

router_fifo FIFO1 (
    .clock(clock),
    .resetn(resetn),
    .write_enb(write_enb[1]),
    .soft_reset(soft_reset_1),
    .read_enb(read_enb_1),
    .data_in(dout),
    .lfd_state(lfd_state),
    .empty(empty_1),
    .full(full_1),
    .data_out(data_out_1)
);

router_fifo FIFO2 (
    .clock(clock),
    .resetn(resetn),
    .write_enb(write_enb[2]),
    .soft_reset(soft_reset_2),
    .read_enb(read_enb_2),
    .data_in(dout),
    .lfd_state(lfd_state),
    .empty(empty_2),
    .full(full_2),
    .data_out(data_out_2)
);

endmodule