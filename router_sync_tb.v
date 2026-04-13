module router_sync_tb();
reg detect_add, write_enb_reg, clock, resetn, read_enb_0, read_enb_1, read_enb_2, empty_0, empty_1, empty_2, full_0, full_1, full_2;
reg [1:0] data_in;
wire vld_out_0, vld_out_1, vld_out_2;
wire soft_reset_0, soft_reset_1, soft_reset_2;
wire fifo_full;
wire [2:0] write_enb;
parameter cycle=10;
router_sync dut (.detect_add(detect_add), .write_enb_reg(write_enb_reg), .clock(clock), .resetn(resetn), .read_enb_0(read_enb_0), .read_enb_1(read_enb_1), .read_enb_2(read_enb_2), .empty_0(empty_0), .empty_1(empty_1), .empty_2(empty_2), .full_0(full_0), .full_1(full_1), .full_2(full_2), .data_in(data_in), .vld_out_0(vld_out_0), .vld_out_1(vld_out_1), .vld_out_2(vld_out_2), .soft_reset_0(soft_reset_0), .soft_reset_1(soft_reset_1), .soft_reset_2(soft_reset_2), .fifo_full(fifo_full), .write_enb(write_enb));
initial clock=0;
always #(cycle/2)
clock= ~clock;

task initialize;
	begin
		detect_add=1'b0;
		data_in=2'b00;
		write_enb_reg=1'b0;
		read_enb_0=1'b0;
		read_enb_1=1'b0;
		read_enb_2=1'b0;
		empty_0=1'b0;
		empty_1=1'b1;
		empty_2=1'b1;
		full_0=1'b0;
		full_1=1'b0;
		full_2=1'b0;
		resetn=1'b0;
	end
endtask

task reset_dut;
	begin
		resetn=1'b0;
		@(posedge clock);
		@(posedge clock);
		resetn=1'b1;
	end
endtask

task address_phase(input [1:0]data);
	begin
		detect_add=1'b1;
		data_in=data;
		@(posedge clock);
		detect_add=1'b0;
	end
endtask

task write_enable;
	begin
		write_enb_reg=1'b1;
		@(posedge clock);
		write_enb_reg=1'b0;
	end
endtask

task full_control(input [2:0]full_val);
	begin
		{full_2,full_1,full_0}=full_val;
		@(posedge clock);
		{full_2,full_1,full_0}=3'b000;
	end
endtask

task empty_control(input [2:0]empty_val);
	begin
		{empty_2,empty_1,empty_0}=empty_val;
		@(posedge clock);
	end
endtask

task soft_reset_0_test;
	integer i;
	begin
		empty_0=1'b0;
		empty_1=1'b1;
		empty_2=1'b1;
		read_enb_0=1'b0;
		read_enb_1=1'b0;
		read_enb_2=1'b0;
		for(i=0;i<30;i=i+1)
			@(posedge clock);
		@(posedge clock);
	end
endtask

initial
begin
	initialize;
	reset_dut;
	address_phase(2'b01);
	write_enable;
	full_control(3'b010);
	empty_control(3'b001);
	soft_reset_0_test;
	#30;
	$finish;
end
initial
begin
	$monitor("time=%0t, detect_add=%b, data_in=%b, write_enb_reg=%b, write_enb=%b, fifo_full=%b, full_0=%b, full_1=%b, full_2=%b, empty_0=%b, empty_1=%b, empty_2=%b, read_enb_0=%b, read_enb_1=%b, read_enb_2=%b, soft_reset_0=%b, soft_reset_1=%b, soft_reset_2=%b, vld_out_0=%b, vld_out_1=%b, vld_out_2=%b", $time, detect_add, data_in, write_enb_reg, write_enb, fifo_full, full_0, full_1, full_2, empty_0, empty_1, empty_2, read_enb_0, read_enb_1, read_enb_2, soft_reset_0, soft_reset_1, soft_reset_2, vld_out_0, vld_out_1, vld_out_2);
end
endmodule


