module router_fsm_tb();
  reg clock, resetn;
  reg pkt_valid, parity_done, fifo_full;
  reg soft_reset_0, soft_reset_1, soft_reset_2;
  reg low_pkt_valid;
  reg fifo_empty_0, fifo_empty_1, fifo_empty_2;
  reg [1:0] data_in;
  wire busy, detect_add, ld_state, laf_state, full_state;
  wire write_enb_reg, rst_int_reg, lfd_state;
  parameter cycle = 10;
  router_fsm dut (
    .clock(clock),.resetn(resetn),.pkt_valid(pkt_valid),.parity_done(parity_done),.fifo_full(fifo_full),.soft_reset_0(soft_reset_0),.soft_reset_1(soft_reset_1),.soft_reset_2(soft_reset_2),.low_pkt_valid(low_pkt_valid),.fifo_empty_0(fifo_empty_0),.fifo_empty_1(fifo_empty_1),.fifo_empty_2(fifo_empty_2),.data_in(data_in),.busy(busy),.detect_add(detect_add),.ld_state(ld_state),.laf_state(laf_state),.full_state(full_state),.write_enb_reg(write_enb_reg),.rst_int_reg(rst_int_reg),.lfd_state(lfd_state));

  initial
    clock = 0;

  always #(cycle/2) clock = ~clock;

  task initialize;
    begin
      resetn       = 0;
      pkt_valid    = 0;
      parity_done  = 0;
      fifo_full    = 0;
      soft_reset_0 = 0;
      soft_reset_1 = 0;
      soft_reset_2 = 0;
      low_pkt_valid= 0;
      fifo_empty_0 = 1;
      fifo_empty_1 = 1;
      fifo_empty_2 = 1;
      data_in      = 2'b00;
    end
  endtask

  task reset_dut;
    begin
      @(negedge clock);
      resetn = 0;
      @(negedge clock);
      resetn = 1;
    end
  endtask

  task pkt_to_fifo0_normal;
    begin
      @(negedge clock);
      pkt_valid    = 1;
      data_in      = 2'b00;
      fifo_empty_0 = 1;

      @(negedge clock); 
      @(negedge clock); 
      @(negedge clock);
      pkt_valid = 0;    

      @(negedge clock); 
      @(negedge clock); 
    end
  endtask

  task pkt_to_fifo1_wait_till_empty;
    begin
      @(negedge clock);
      pkt_valid    = 1;
      data_in      = 2'b01;
      fifo_empty_1 = 0; 

      @(negedge clock);

      @(negedge clock);
      fifo_empty_1 = 1; 

      @(negedge clock); 
      @(negedge clock); 

      @(negedge clock);
      pkt_valid = 0;

      @(negedge clock);
      @(negedge clock);
    end
  endtask

  task fifo_full_recovery_to_load_data;
    begin
      @(negedge clock);
      pkt_valid    = 1;
      data_in      = 2'b10;
      fifo_empty_2 = 1;

      @(negedge clock); 
      @(negedge clock); 

      @(negedge clock);
      fifo_full = 1; 

      @(negedge clock);
      fifo_full = 0;  

      @(negedge clock);
      low_pkt_valid = 0;
      parity_done   = 0; 

      @(negedge clock);
      pkt_valid = 0;   

      @(negedge clock);
      @(negedge clock);
    end
  endtask

  task fifo_full_recovery_to_load_parity;
    begin
      @(negedge clock);
      pkt_valid    = 1;
      data_in      = 2'b00;
      fifo_empty_0 = 1;

      @(negedge clock); 
      @(negedge clock); 

      @(negedge clock);
      fifo_full = 1;   

      @(negedge clock);
      fifo_full = 0;    

      @(negedge clock);
      low_pkt_valid = 1;
      parity_done   = 0; 

      @(negedge clock); 
      low_pkt_valid = 0;
      @(negedge clock); 
    end
  endtask

  task fifo_full_recovery_done;
    begin
      @(negedge clock);
      pkt_valid    = 1;
      data_in      = 2'b01;
      fifo_empty_1 = 1;

      @(negedge clock); 
      @(negedge clock); 

      @(negedge clock);
      fifo_full = 1;

      @(negedge clock);
      fifo_full = 0;

      @(negedge clock);
      parity_done = 1;  

      @(negedge clock);
      parity_done = 0;
      pkt_valid   = 0;
    end
  endtask

  task soft_reset_fifo0;
    begin
      @(negedge clock);
      pkt_valid    = 1;
      data_in      = 2'b00;
      fifo_empty_0 = 1;

      @(negedge clock); 
      @(negedge clock); 

      @(negedge clock);
      soft_reset_0 = 1; 

      @(negedge clock);
      soft_reset_0 = 0;
      pkt_valid    = 0;
    end
  endtask

  task check_parity_with_fifo_full;
    begin
      @(negedge clock);
      pkt_valid    = 1;
      data_in      = 2'b10;
      fifo_empty_2 = 1;

      @(negedge clock); 
      @(negedge clock); 

      @(negedge clock);
      pkt_valid = 0;    

      @(negedge clock);
      fifo_full = 1;    

      @(negedge clock);
      fifo_full = 0;    

      @(negedge clock);
      parity_done = 1;  

      @(negedge clock);
      parity_done = 0;
    end
  endtask

  initial begin
    $monitor("time=%0t state_signals: detect_add=%b lfd=%b ld=%b laf=%b full=%b write_enb=%b rst_int=%b busy=%b | inputs: pkt_valid=%b parity_done=%b low_pkt_valid=%b fifo_full=%b soft0=%b soft1=%b soft2=%b data_in=%b empty0=%b empty1=%b empty2=%b",
      $time, detect_add, lfd_state, ld_state, laf_state, full_state, write_enb_reg, rst_int_reg, busy,
      pkt_valid, parity_done, low_pkt_valid, fifo_full,
      soft_reset_0, soft_reset_1, soft_reset_2, data_in,
      fifo_empty_0, fifo_empty_1, fifo_empty_2);
  end

  initial begin
    initialize;
    reset_dut;

    pkt_to_fifo0_normal;
    initialize; reset_dut;

    pkt_to_fifo1_wait_till_empty;
    initialize; reset_dut;

    fifo_full_recovery_to_load_data;
    initialize; reset_dut;

    fifo_full_recovery_to_load_parity;
    initialize; reset_dut;

    fifo_full_recovery_done;
    initialize; reset_dut;

    soft_reset_fifo0;
    initialize; reset_dut;

    check_parity_with_fifo_full;

    repeat(5) @(negedge clock);
    $finish;
  end

endmodule
