`timescale 1ns / 1ps

module master_election_fsm (
    input  wire       clk,
    input  wire       rst,
    input  wire       po_auth_ok,
    input  wire       mode_sw,
    input  wire       end_poll_sw,
    input  wire       token_valid,
    input  wire [3:0] vote_pulse,
    input  wire       multi_press_fault,
    output wire       pin_enable,
    output reg  [6:0] voter_id,
    output reg  [2:0] tally_sel,
    output wire       count_en,
    output wire       lock_token,
    output wire       counter_rst,
    output wire       display_blank,
    output reg  [3:0] state_leds
);

    localparam STATE_IDLE    = 2'b00;
    localparam STATE_ACTIVE  = 2'b01;
    localparam STATE_FAULT   = 2'b10;
    localparam STATE_RESULTS = 2'b11;

    reg [1:0] state;
    reg       ballot_armed;

    assign pin_enable = (state == STATE_IDLE) ||
                        (state == STATE_FAULT) ||
                        ((state == STATE_ACTIVE) && (mode_sw == 1'b1) && (end_poll_sw == 1'b1));

    assign counter_rst = (state == STATE_IDLE);
    assign display_blank = (state != STATE_RESULTS);

    wire valid_vote;
    assign valid_vote = (state == STATE_ACTIVE) &&
                        (mode_sw == 1'b0) &&
                        (multi_press_fault == 1'b0) &&
                        (ballot_armed == 1'b1) &&
                        (token_valid == 1'b1) &&
                        (vote_pulse != 4'b0000);

    assign count_en   = valid_vote;
    assign lock_token = valid_vote;

    always @(posedge clk) begin
        if (rst == 1'b1) begin
            state        <= STATE_IDLE;
            voter_id     <= 7'd0;
            ballot_armed <= 1'b0;
            tally_sel    <= 3'd0;
        end
        else begin
            case (state)
                STATE_IDLE: begin
                    voter_id     <= 7'd0;
                    ballot_armed <= 1'b0;
                    tally_sel    <= 3'd0;
                    if (po_auth_ok == 1'b1) begin
                        state <= STATE_ACTIVE;
                    end
                end

                STATE_ACTIVE: begin
                    if (multi_press_fault == 1'b1) begin
                        state        <= STATE_FAULT;
                        ballot_armed <= 1'b0;
                    end
                    else if (mode_sw == 1'b1 && end_poll_sw == 1'b1 && po_auth_ok == 1'b1) begin
                        state        <= STATE_RESULTS;
                        ballot_armed <= 1'b0;
                    end
                    else if (mode_sw == 1'b1 && end_poll_sw == 1'b0) begin
                        if (vote_pulse[0] == 1'b1) begin
                            if (voter_id == 7'd99)
                                voter_id <= 7'd0;
                            else
                                voter_id <= voter_id + 7'd1;
                        end
                        else if (vote_pulse[1] == 1'b1) begin
                            if (voter_id >= 7'd90)
                                voter_id <= voter_id - 7'd90;
                            else
                                voter_id <= voter_id + 7'd10;
                        end
                        else if (vote_pulse[2] == 1'b1) begin
                            voter_id     <= 7'd0;
                            ballot_armed <= 1'b0;
                        end
                        else if (vote_pulse[3] == 1'b1) begin
                            if (token_valid == 1'b1)
                                ballot_armed <= 1'b1;
                            else
                                ballot_armed <= 1'b0;
                        end
                    end
                    else if (mode_sw == 1'b0) begin
                        if (valid_vote == 1'b1) begin
                            ballot_armed <= 1'b0;
                        end
                    end
                end

                STATE_FAULT: begin
                    ballot_armed <= 1'b0;
                    if (po_auth_ok == 1'b1) begin
                        state <= STATE_ACTIVE;
                    end
                end

                STATE_RESULTS: begin
                    if (vote_pulse[0] == 1'b1)      tally_sel <= 3'd0;
                    else if (vote_pulse[1] == 1'b1) tally_sel <= 3'd1;
                    else if (vote_pulse[2] == 1'b1) tally_sel <= 3'd2;
                    else if (vote_pulse[3] == 1'b1) begin
                        if (tally_sel == 3'd3)
                            tally_sel <= 3'd4;
                        else
                            tally_sel <= 3'd3;
                    end
                end

                default: state <= STATE_IDLE;
            endcase
        end
    end

    always @(*) begin
        case (state)
            STATE_IDLE:    state_leds = 4'b0001;
            STATE_ACTIVE:  state_leds = 4'b0010;
            STATE_FAULT:   state_leds = 4'b0100;
            STATE_RESULTS: state_leds = 4'b1000;
            default:       state_leds = 4'b0001;
        endcase
    end

endmodule
