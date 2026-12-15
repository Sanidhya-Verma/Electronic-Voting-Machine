`timescale 1ns / 1ps

module tb_evm_top;

    reg        clk;
    reg  [3:0] btn_in;
    reg        mode_sw;
    reg        end_poll_sw;

    wire [3:0] state_leds;
    wire       pin_error;
    wire       vote_cast_led;

    evm_top #(
        .DEBOUNCE_LIMIT (4),
        .LED_HOLD_TICKS (8)
    ) uut (
        .clk           (clk),
        .btn_in        (btn_in),
        .mode_sw       (mode_sw),
        .end_poll_sw   (end_poll_sw),
        .state_leds    (state_leds),
        .pin_error     (pin_error),
        .vote_cast_led (vote_cast_led)
    );

    wire [6:0] sim_voter_id      = uut.voter_id;
    wire [7:0] sim_safe_tally    = uut.safe_tally;
    wire [2:0] sim_tally_sel     = uut.tally_sel;
    wire       sim_display_blank = uut.display_blank;
    wire [7:0] sim_count_a       = uut.u_counters.count_a;
    wire [7:0] sim_count_b       = uut.u_counters.count_b;
    wire [7:0] sim_count_total   = uut.u_counters.count_total;

    initial clk = 1'b0;
    always #4 clk = ~clk;

    task press_btn;
        input [3:0] button_mask;
        begin
            btn_in = button_mask;
            #250;
            btn_in = 4'b0000;
            #250;
        end
    endtask

    task enter_officer_pin;
        begin
            press_btn(4'b0100);
            press_btn(4'b0001);
            press_btn(4'b1000);
            press_btn(4'b0010);
        end
    endtask

    initial begin
        btn_in      = 4'b0000;
        mode_sw     = 1'b0;
        end_poll_sw = 1'b0;

        force uut.rst = 1'b1;
        #100;
        force uut.rst = 1'b0;
        #100;

        press_btn(4'b0001);
        #400;

        enter_officer_pin();
        #100;

        mode_sw = 1'b1;
        press_btn(4'b0010);
        press_btn(4'b0010);
        press_btn(4'b0001);
        press_btn(4'b0001);
        press_btn(4'b1000);
        mode_sw = 1'b0;
        #50;
        press_btn(4'b0001);
        #400;

        mode_sw = 1'b1;
        press_btn(4'b1000);
        mode_sw = 1'b0;
        #50;
        press_btn(4'b0001);

        mode_sw = 1'b1;
        press_btn(4'b0001);
        press_btn(4'b1000);
        mode_sw = 1'b0;
        #50;
        press_btn(4'b0010);
        #400;

        press_btn(4'b0011);
        #100;

        enter_officer_pin();
        #100;

        mode_sw     = 1'b1;
        end_poll_sw = 1'b1;
        enter_officer_pin();
        #100;

        press_btn(4'b0001);
        #100;

        press_btn(4'b0010);
        #100;

        press_btn(4'b1000);
        #100;

        press_btn(4'b1000);
        #100;

        $finish;
    end

endmodule
