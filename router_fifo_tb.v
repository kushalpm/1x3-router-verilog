module router_fifo_tb();
reg clock, resetn, write_enb, read_enb, soft_reset, lfd_state;
reg [7:0]data_in;
wire empty, full;
wire [7:0]data_out;
router_fifo dut(.clock(clock), .resetn(resetn), .write_enb(write_enb), .read_enb(read_enb), .soft_reset(soft_reset), .data_in(data_in), .lfd_state(lfd_state), .empty(empty), .full(full), .data_out(data_out));
parameter cycle=10;
initial clock=0;
always #(cycle/2)
clock=~clock;
task initialize;
	begin
		resetn=1'b0;
		soft_reset=1'b0;
		write_enb=1'b0;
		read_enb=1'b0;
		data_in=8'h00;
		lfd_state=1'b0;
	end
endtask
task reset_dut;
	begin
		resetn=1'b0;
		@(negedge clock);
		@(negedge clock);
		resetn=1'b1;
	end
endtask
task write_dut(input [7:0]data, lfd);
	begin
		@(posedge clock);
		write_enb=1'b1;
		data_in=data;
		lfd_state=lfd;
		//@(posedge clock);
		//#1;
		@(posedge clock);
		write_enb=1'b0;
		lfd_state=1'b0;
	end
endtask
task read_dut;
	begin
		@(posedge clock);
		read_enb=1'b1;
		//@(posedge clock);
		//#1;
		$display("read @%0t data_out=%h wr_ptr=%0d rd_ptr=%0d count=%0d empty=%b",$time, data_out, dut.wr_ptr, dut.rd_ptr, dut.count, empty);
		@(posedge clock);
		read_enb=1'b0;
	end
endtask
initial 
begin
	initialize;
	reset_dut;
	//@(posedge clock);
	write_dut(8'b00001001,1'b1);
	write_dut(8'hAA,1'b0);
	write_dut(8'hBB,1'b0);
	write_dut(8'hCC,1'b0);
	//@(posedge clock);
	read_dut;
	read_dut;
	read_dut;
	read_dut;
	//@(negedge clock);
	#200;
	$finish;
end
initial
begin
	$monitor("time=%t, resetn=%b, write_enb=%b, read_enb=%b, soft_reset=%b, data_in=%b, lfd_state=%b, empty=%b, full=%b, data_out=%b", $time, resetn, write_enb, read_enb, soft_reset, data_in, lfd_state, empty, full, data_out);
end
endmodule
