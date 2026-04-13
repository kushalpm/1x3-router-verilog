module router_fsm(    clock,resetn,pkt_valid,parity_done,fifo_full,soft_reset_0,soft_reset_1,soft_reset_2,low_pkt_valid,fifo_empty_0,fifo_empty_1,fifo_empty_2,data_in,busy,detect_add,ld_state,laf_state,full_state,write_enb_reg,rst_int_reg,lfd_state);

    input clock, resetn, pkt_valid, parity_done, fifo_full;
    input soft_reset_0, soft_reset_1, soft_reset_2;
    input low_pkt_valid, fifo_empty_0, fifo_empty_1, fifo_empty_2;
    input [1:0] data_in;

    output reg busy, detect_add, ld_state, laf_state;
    output reg full_state, write_enb_reg, rst_int_reg, lfd_state;

    reg [2:0] state, next_state;
    reg [1:0] addr;

    parameter DECODE_ADDRESS    = 3'b000,
              LOAD_FIRST_DATA   = 3'b001,
              LOAD_DATA         = 3'b010,
              FIFO_FULL_STATE   = 3'b011,
              LOAD_AFTER_FULL   = 3'b100,
              LOAD_PARITY       = 3'b101,
              CHECK_PARITY_ERROR= 3'b110,
              WAIT_TILL_EMPTY   = 3'b111;

    always @(posedge clock)
    begin
        if (!resetn)
            state <= DECODE_ADDRESS;
        else
            state <= next_state;
    end

    always @(posedge clock)
    begin
        if (!resetn)
            addr <= 2'b00;
        else if (state == DECODE_ADDRESS && pkt_valid)
            addr <= data_in;
    end

    always @(*)
    begin
        if ((addr == 2'b00 && soft_reset_0) ||
            (addr == 2'b01 && soft_reset_1) ||
            (addr == 2'b10 && soft_reset_2))
            next_state = DECODE_ADDRESS;
        else
        begin
            next_state = state;

            case (state)
                DECODE_ADDRESS:
                begin
                    if (pkt_valid && data_in == 2'b00 && fifo_empty_0)
                        next_state = LOAD_FIRST_DATA;
                    else if (pkt_valid && data_in == 2'b01 && fifo_empty_1)
                        next_state = LOAD_FIRST_DATA;
                    else if (pkt_valid && data_in == 2'b10 && fifo_empty_2)
                        next_state = LOAD_FIRST_DATA;
                    else if (pkt_valid && data_in == 2'b00 && !fifo_empty_0)
                        next_state = WAIT_TILL_EMPTY;
                    else if (pkt_valid && data_in == 2'b01 && !fifo_empty_1)
                        next_state = WAIT_TILL_EMPTY;
                    else if (pkt_valid && data_in == 2'b10 && !fifo_empty_2)
                        next_state = WAIT_TILL_EMPTY;
                    else
                        next_state = DECODE_ADDRESS;
                end

                LOAD_FIRST_DATA:
                begin
                    next_state = LOAD_DATA;
                end

                LOAD_DATA:
                begin
                    if (fifo_full)
                        next_state = FIFO_FULL_STATE;
                    else if (!pkt_valid)
                        next_state = LOAD_PARITY;
                    else
                        next_state = LOAD_DATA;
                end

                FIFO_FULL_STATE:
                begin
                    if (!fifo_full)
                        next_state = LOAD_AFTER_FULL;
                    else
                        next_state = FIFO_FULL_STATE;
                end

                LOAD_AFTER_FULL:
                begin
                    if (parity_done)
                        next_state = DECODE_ADDRESS;
                    else if (low_pkt_valid)
                        next_state = LOAD_PARITY;
                    else
                        next_state = LOAD_DATA;
                end

                LOAD_PARITY:
                begin
                    next_state = CHECK_PARITY_ERROR;
                end

                CHECK_PARITY_ERROR:
                begin
                    if (fifo_full)
                        next_state = FIFO_FULL_STATE;
                    else
                        next_state = DECODE_ADDRESS;
                end

                WAIT_TILL_EMPTY:
                begin
                    if (addr == 2'b00 && fifo_empty_0)
                        next_state = LOAD_FIRST_DATA;
                    else if (addr == 2'b01 && fifo_empty_1)
                        next_state = LOAD_FIRST_DATA;
                    else if (addr == 2'b10 && fifo_empty_2)
                        next_state = LOAD_FIRST_DATA;
                    else
                        next_state = WAIT_TILL_EMPTY;
                end

                default:
                    next_state = DECODE_ADDRESS;
            endcase
        end
    end

    always @(*)
    begin
        detect_add    = 0;
        ld_state      = 0;
        laf_state     = 0;
        full_state    = 0;
        write_enb_reg = 0;
        rst_int_reg   = 0;
        lfd_state     = 0;
        busy          = 0;

        case (state)
            DECODE_ADDRESS:
            begin
                detect_add = 1;
            end

            LOAD_FIRST_DATA:
            begin
                busy      = 1;
                lfd_state = 1;
            end

            LOAD_DATA:
            begin
                ld_state      = 1;
                write_enb_reg = 1;
            end

            FIFO_FULL_STATE:
            begin
                full_state = 1;
                busy       = 1;
            end

            LOAD_AFTER_FULL:
            begin
                laf_state     = 1;
                write_enb_reg = 1;
                busy          = 1;
            end

            LOAD_PARITY:
            begin
                busy          = 1;
                write_enb_reg = 1;
            end

            CHECK_PARITY_ERROR:
            begin
                busy        = 1;
                rst_int_reg = 1;
            end

            WAIT_TILL_EMPTY:
            begin
                busy = 1;
            end

            default:
            begin
            end
        endcase
    end

endmodule
