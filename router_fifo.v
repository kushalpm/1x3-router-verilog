module router_fifo(clock, resetn, write_enb, soft_reset, read_enb, data_in, lfd_state, empty, full, data_out);
input clock, resetn, write_enb, soft_reset, read_enb, lfd_state;
input [7:0] data_in;
output empty, full;
output reg [7:0] data_out;

parameter depth=16;
parameter width=9;
reg [width-1:0] mem [depth-1:0];
reg [3:0] wr_ptr;
reg [3:0] rd_ptr;
reg [6:0] count;

always @(posedge clock)
begin
   if(~resetn)
   begin
      wr_ptr <= 4'b0000;
      rd_ptr <= 4'b0000;
      count  <= 7'b0000000;
   end
   else if(soft_reset)
   begin
      wr_ptr <= 4'b0000;
      rd_ptr <= 4'b0000;
      count  <= 7'b0000000;
   end
   else
   begin
      if(write_enb && !full)
      begin
         mem[wr_ptr] <= {lfd_state, data_in};
         wr_ptr <= wr_ptr + 1'b1;
      end

      if(read_enb && !empty)
      begin
         if(mem[rd_ptr][8] == 1'b1)
            count <= mem[rd_ptr][7:2] + 1'b1;
         else if(count != 0)
            count <= count - 1'b1;

         rd_ptr <= rd_ptr + 1'b1;
      end
   end
end

always @(posedge clock)
begin
   if(~resetn)
   begin
      data_out <= 8'b00000000;
   end
   else if(soft_reset)
   begin
      data_out <= 8'bzzzzzzzz;
   end
   else if(read_enb && !empty)
   begin
      data_out <= mem[rd_ptr][7:0];
   end
   else if(count == 0)
   begin
      data_out <= 8'bzzzzzzzz;
   end
end

assign empty = (wr_ptr == rd_ptr);
assign full  = ((wr_ptr + 1'b1) == rd_ptr);

endmodule
