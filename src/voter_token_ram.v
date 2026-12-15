`timescale 1ns / 1ps

module voter_token_ram (
    input  wire       clk,
    input  wire       clear_all,
    input  wire [6:0] voter_id,
    input  wire       lock_token,
    output wire       token_valid
);

    reg [99:0] used_tokens;

    always @(posedge clk) begin
        if (clear_all == 1'b1) begin
            used_tokens <= 100'd0;
        end
        else if (lock_token == 1'b1 && voter_id < 7'd100) begin
            used_tokens[voter_id] <= 1'b1;
        end
    end

    assign token_valid = (voter_id < 7'd100 && used_tokens[voter_id] == 1'b0) ? 1'b1 : 1'b0;

endmodule
