`timescale 1ns / 1ps

module vote_counters (
    input  wire       clk,
    input  wire       counter_rst,
    input  wire       count_en,
    input  wire [3:0] vote_pulse,
    input  wire [2:0] tally_sel,
    output reg  [7:0] selected_binary
);

    reg [7:0] count_a;
    reg [7:0] count_b;
    reg [7:0] count_c;
    reg [7:0] count_nota;
    reg [7:0] count_total;

    always @(posedge clk) begin
        if (counter_rst == 1'b1) begin
            count_a     <= 8'd0;
            count_b     <= 8'd0;
            count_c     <= 8'd0;
            count_nota  <= 8'd0;
            count_total <= 8'd0;
        end
        else if (count_en == 1'b1 && count_total < 8'd255) begin
            if (vote_pulse[0] == 1'b1) count_a    <= count_a + 8'd1;
            if (vote_pulse[1] == 1'b1) count_b    <= count_b + 8'd1;
            if (vote_pulse[2] == 1'b1) count_c    <= count_c + 8'd1;
            if (vote_pulse[3] == 1'b1) count_nota <= count_nota + 8'd1;

            count_total <= count_total + 8'd1;
        end
    end

    always @(*) begin
        case (tally_sel)
            3'd0:    selected_binary = count_a;
            3'd1:    selected_binary = count_b;
            3'd2:    selected_binary = count_c;
            3'd3:    selected_binary = count_nota;
            3'd4:    selected_binary = count_total;
            default: selected_binary = 8'd0;
        endcase
    end

endmodule
