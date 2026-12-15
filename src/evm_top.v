`timescale 1ns / 1ps

module evm_top #(
    parameter DEBOUNCE_LIMIT = 124999,
    parameter LED_HOLD_TICKS = 500
)(
    input  wire       clk,
    input  wire [3:0] btn_in,
    input  wire       mode_sw,
    input  wire       end_poll_sw,
    output wire [3:0] state_leds,
    output wire       pin_error,
    output wire       vote_cast_led
);

    wire       rst;
    wire       tick;
    wire [3:0] btn_clean;
    wire [3:0] vote_pulse;
    wire       multi_press_fault;
    wire       token_valid;
    wire       pin_enable;
    wire       po_auth_ok;
    wire       pin_error_pulse;
    wire [6:0] voter_id;
    wire [2:0] tally_sel;
    wire       count_en;
    wire       lock_token;
    wire       counter_rst;
    wire       display_blank;
    wire [7:0] selected_binary;
    wire [7:0] safe_tally;

    assign safe_tally = (display_blank == 1'b1) ? 8'd0 : selected_binary;

    reg [9:0] vote_led_timer;
    reg [9:0] pin_err_timer;

    always @(posedge clk) begin
        if (rst == 1'b1) begin
            vote_led_timer <= 10'd0;
            pin_err_timer  <= 10'd0;
        end
        else begin
            if (count_en == 1'b1)
                vote_led_timer <= LED_HOLD_TICKS;
            else if (tick == 1'b1 && vote_led_timer > 10'd0)
                vote_led_timer <= vote_led_timer - 10'd1;

            if (pin_error_pulse == 1'b1)
                pin_err_timer <= LED_HOLD_TICKS;
            else if (tick == 1'b1 && pin_err_timer > 10'd0)
                pin_err_timer <= pin_err_timer - 10'd1;
        end
    end

    assign vote_cast_led = (vote_led_timer > 10'd0);
    assign pin_error     = (pin_err_timer  > 10'd0);

    clk_div_debounce #(
        .LIMIT (DEBOUNCE_LIMIT)
    ) u_clk_div (
        .clk  (clk),
        .rst  (rst),
        .tick (tick)
    );

    button_conditioner u_btn_cond (
        .clk        (clk),
        .rst        (rst),
        .tick       (tick),
        .btn_in     (btn_in),
        .btn_clean  (btn_clean),
        .vote_pulse (vote_pulse)
    );

    fault_detector u_fault (
        .btn_clean         (btn_clean),
        .multi_press_fault (multi_press_fault)
    );

    voter_token_ram u_tokens (
        .clk         (clk),
        .clear_all   (counter_rst),
        .voter_id    (voter_id),
        .lock_token  (lock_token),
        .token_valid (token_valid)
    );

    pin_lock_fsm u_pin_lock (
        .clk        (clk),
        .rst        (rst),
        .pin_enable (pin_enable),
        .vote_pulse (vote_pulse),
        .po_auth_ok (po_auth_ok),
        .pin_error  (pin_error_pulse)
    );

    master_election_fsm u_master_fsm (
        .clk               (clk),
        .rst               (rst),
        .po_auth_ok        (po_auth_ok),
        .mode_sw           (mode_sw),
        .end_poll_sw       (end_poll_sw),
        .token_valid       (token_valid),
        .vote_pulse        (vote_pulse),
        .multi_press_fault (multi_press_fault),
        .pin_enable        (pin_enable),
        .voter_id          (voter_id),
        .tally_sel         (tally_sel),
        .count_en          (count_en),
        .lock_token        (lock_token),
        .counter_rst       (counter_rst),
        .display_blank     (display_blank),
        .state_leds        (state_leds)
    );

    vote_counters u_counters (
        .clk             (clk),
        .counter_rst     (counter_rst),
        .count_en        (count_en),
        .vote_pulse      (vote_pulse),
        .tally_sel       (tally_sel),
        .selected_binary (selected_binary)
    );

    vio_0 u_vio (
        .clk        (clk),
        .probe_in0  (safe_tally),
        .probe_in1  (tally_sel),
        .probe_in2  (voter_id),
        .probe_in3  (display_blank),
        .probe_out0 (rst)
    );

endmodule
