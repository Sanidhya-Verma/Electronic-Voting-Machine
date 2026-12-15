`timescale 1ns / 1ps

module fault_detector (
    input  wire [3:0] btn_clean,
    output reg        multi_press_fault
);

    always @(*) begin
        case (btn_clean)
            4'b0000: multi_press_fault = 1'b0;
            4'b0001: multi_press_fault = 1'b0;
            4'b0010: multi_press_fault = 1'b0;
            4'b0100: multi_press_fault = 1'b0;
            4'b1000: multi_press_fault = 1'b0;
            default: multi_press_fault = 1'b1;
        endcase
    end

endmodule
