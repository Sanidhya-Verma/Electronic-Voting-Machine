`timescale 1ns / 1ps

module pin_lock_fsm (
    input  wire       clk,
    input  wire       rst,
    input  wire       pin_enable,
    input  wire [3:0] vote_pulse,
    output reg        po_auth_ok,
    output reg        pin_error
);

    localparam STEP_1 = 2'd0;
    localparam STEP_2 = 2'd1;
    localparam STEP_3 = 2'd2;
    localparam STEP_4 = 2'd3;

    localparam [3:0] PIN_1 = 4'b0100;
    localparam [3:0] PIN_2 = 4'b0001;
    localparam [3:0] PIN_3 = 4'b1000;
    localparam [3:0] PIN_4 = 4'b0010;

    reg [1:0] step;

    always @(posedge clk) begin
        if (rst == 1'b1 || pin_enable == 1'b0) begin
            step       <= STEP_1;
            po_auth_ok <= 1'b0;
            pin_error  <= 1'b0;
        end
        else begin
            po_auth_ok <= 1'b0;
            pin_error  <= 1'b0;

            if (vote_pulse != 4'b0000) begin
                case (step)
                    STEP_1: begin
                        if (vote_pulse == PIN_1) begin
                            step <= STEP_2;
                        end
                        else begin
                            step      <= STEP_1;
                            pin_error <= 1'b1;
                        end
                    end

                    STEP_2: begin
                        if (vote_pulse == PIN_2) begin
                            step <= STEP_3;
                        end
                        else begin
                            step      <= STEP_1;
                            pin_error <= 1'b1;
                        end
                    end

                    STEP_3: begin
                        if (vote_pulse == PIN_3) begin
                            step <= STEP_4;
                        end
                        else begin
                            step      <= STEP_1;
                            pin_error <= 1'b1;
                        end
                    end

                    STEP_4: begin
                        if (vote_pulse == PIN_4) begin
                            step       <= STEP_1;
                            po_auth_ok <= 1'b1;
                        end
                        else begin
                            step      <= STEP_1;
                            pin_error <= 1'b1;
                        end
                    end

                    default: step <= STEP_1;
                endcase
            end
        end
    end

endmodule
