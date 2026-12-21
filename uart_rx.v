
`timescale 1ns/1ps

module uart_rx #(
    parameter CLKS_PER_BIT = 16
)(
    input clk,
    input rst,
    input rx,

    output reg [7:0] data_out,
    output reg valid,
    output reg framing_error
);

    // 1. Define receiver states
    localparam IDLE  = 2'b00,
               START = 2'b01,
               DATA  = 2'b10,
               STOP  = 2'b11;

    reg [1:0] state;

    // 2. Synchronize incoming RX signal
    reg rx_sync1;
    reg rx_sync2;
    reg rx_previous;

    // 3. Internal counters and data register
    reg [15:0] clk_count;
    reg [2:0] bit_count;
    reg [7:0] rx_shift_reg;

    // 4. Synchronizer logic
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
            rx_previous <= 1'b1;
        end
        else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
            rx_previous <= rx_sync2;
        end
    end

    // 5. Main receiver state machine
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            data_out <= 8'b0;
            rx_shift_reg <= 8'b0;
            valid <= 1'b0;
            framing_error <= 1'b0;
            clk_count <= 0;
            bit_count <= 0;
        end
        else begin

            // Default output values
            valid <= 1'b0;
            framing_error <= 1'b0;

            case (state)

                // Wait for start bit
                IDLE: begin
                    clk_count <= 0;
                    bit_count <= 0;

                    if (rx_previous && !rx_sync2)
                        state <= START;
                end

                // Sample middle of start bit
                START: begin
                    if (clk_count == (CLKS_PER_BIT/2)-1) begin
                        clk_count <= 0;

                        if (!rx_sync2)
                            state <= DATA;
                        else
                            state <= IDLE;
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                // Receive 8 bits, LSB first
                DATA: begin
                    if (clk_count == CLKS_PER_BIT-1) begin
                        clk_count <= 0;

                        rx_shift_reg[bit_count] <= rx_sync2;

                        if (bit_count == 7) begin
                            bit_count <= 0;
                            state <= STOP;
                        end
                        else begin
                            bit_count <= bit_count + 1'b1;
                        end
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                // Check stop bit
                STOP: begin
                    if (clk_count == CLKS_PER_BIT-1) begin
                        clk_count <= 0;
                        state <= IDLE;

                        if (rx_sync2 == 1'b1) begin
                            data_out <= rx_shift_reg;
                            valid <= 1'b1;
                        end
                        else begin
                            framing_error <= 1'b1;
                        end
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                    clk_count <= 0;
                    bit_count <= 0;
                end

            endcase
        end
    end

endmodule
