`timescale 1ns / 1ps

module button_conditioner (
    input  wire       clk,
    input  wire       rst,
    input  wire       tick,
    input  wire [3:0] btn_in,
    output reg  [3:0] btn_clean,
    output wire [3:0] vote_pulse
);

    reg [3:0] shift_0;
    reg [3:0] shift_1;
    reg [3:0] shift_2;
    reg [3:0] shift_3;
    reg [3:0] prev_clean;

    always @(posedge clk) begin
        if (rst == 1'b1) begin
            shift_0   <= 4'b0000;
            shift_1   <= 4'b0000;
            shift_2   <= 4'b0000;
            shift_3   <= 4'b0000;
            btn_clean <= 4'b0000;
        end
        else if (tick == 1'b1) begin
            shift_0 <= {shift_0[2:0], btn_in[0]};
            shift_1 <= {shift_1[2:0], btn_in[1]};
            shift_2 <= {shift_2[2:0], btn_in[2]};
            shift_3 <= {shift_3[2:0], btn_in[3]};

            if (shift_0 == 4'b1111)      btn_clean[0] <= 1'b1;
            else if (shift_0 == 4'b0000) btn_clean[0] <= 1'b0;

            if (shift_1 == 4'b1111)      btn_clean[1] <= 1'b1;
            else if (shift_1 == 4'b0000) btn_clean[1] <= 1'b0;

            if (shift_2 == 4'b1111)      btn_clean[2] <= 1'b1;
            else if (shift_2 == 4'b0000) btn_clean[2] <= 1'b0;

            if (shift_3 == 4'b1111)      btn_clean[3] <= 1'b1;
            else if (shift_3 == 4'b0000) btn_clean[3] <= 1'b0;
        end
    end

    always @(posedge clk) begin
        if (rst == 1'b1) begin
            prev_clean <= 4'b0000;
        end
        else begin
            prev_clean <= btn_clean;
        end
    end

    assign vote_pulse = btn_clean & (~prev_clean);

endmodule
