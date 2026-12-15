`timescale 1ns / 1ps

module clk_div_debounce #(
    parameter LIMIT = 124999
)(
    input  wire clk,
    input  wire rst,
    output reg  tick
);

    reg [19:0] count;

    always @(posedge clk) begin
        if (rst == 1'b1) begin
            count <= 20'd0;
            tick  <= 1'b0;
        end
        else begin
            if (count == LIMIT) begin
                count <= 20'd0;
                tick  <= 1'b1;
            end
            else begin
                count <= count + 20'd1;
                tick  <= 1'b0;
            end
        end
    end

endmodule
