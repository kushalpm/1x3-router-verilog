module router_reg(clock, resetn, pkt_valid, data_in, fifo_full, rst_int_reg, detect_add, ld_state, laf_state, lfd_state, full_state, low_pkt_valid, parity_done, err, dout);
input clock, resetn, pkt_valid, fifo_full, rst_int_reg, detect_add, ld_state, laf_state, lfd_state, full_state;
input [7:0]data_in;
output reg  parity_done, err, low_pkt_valid;
output reg [7:0]dout;
reg [7:0] header_byte, fifo_full_state_byte, internal_parity, packet_parity;
always @(posedge clock)
begin
   if(!resetn)
      header_byte <= 8'b0;
   else if( pkt_valid && detect_add )
      header_byte <= data_in;
end
always @(posedge clock)
begin
   if(!resetn)
      fifo_full_state_byte <= 8'b0;
   else if( ld_state && fifo_full )
      fifo_full_state_byte <= data_in;
end
always @(posedge clock)
begin
   if(!resetn)
      dout <= 8'b0;
   else
   begin
      if( lfd_state )
         dout <= header_byte;
      else if( laf_state )
         dout <= fifo_full_state_byte;
      else if( ld_state && !fifo_full )
         dout <= data_in;
      else
         dout <= dout;
   end
end

always @(posedge clock)
begin
   if(!resetn)
      internal_parity <= 8'b0;
   else if( detect_add )
      internal_parity <= 8'b0;
   else if( lfd_state )
      internal_parity <= internal_parity ^ header_byte;
   else if( ld_state && pkt_valid && !fifo_full )
      internal_parity <= internal_parity ^ data_in;
   else if( laf_state )
      internal_parity <= internal_parity ^ fifo_full_state_byte;
end

always @(posedge clock)
begin
   if(!resetn)
      packet_parity <= 8'b0;
   else if( !pkt_valid && ( ld_state || laf_state ) )
      packet_parity <= data_in;
end

always @(posedge clock)
begin
   if(!resetn)
      low_pkt_valid <= 1'b0;
   else if( rst_int_reg )
      low_pkt_valid <= 1'b0;
   else if( ld_state && !pkt_valid )
      low_pkt_valid <= 1'b1;
end

always @(posedge clock)
begin
   if(!resetn)
      parity_done <= 1'b0;
   else if( detect_add )
      parity_done <= 1'b0;
   else if( !pkt_valid && ld_state && !fifo_full )
      parity_done <= 1'b1;
   else if( laf_state && low_pkt_valid && !parity_done )
      parity_done <= 1'b1;
end

always @(posedge clock)
begin
   if(!resetn)
      err <= 1'b0;
   else if( parity_done )
   begin
      if( internal_parity != packet_parity )
         err <= 1'b1;
      else
         err <= 1'b0;
   end
end
endmodule