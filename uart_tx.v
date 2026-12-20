
module uart_tx (
    input clk,
    input rst,
    input start,
    input [7:0] data_in,
    input baud_tick,

    output reg tx,
    output reg busy
);

    // FSM state declarations
    parameter IDLE  = 2'b00;
    parameter START = 2'b01;
    parameter DATA  = 2'b10;
    parameter STOP  = 2'b11;

    // Internal registers
    reg [1:0] current_state;
    reg [9:0] shift_reg;
    reg [2:0] bit_count;

    // Sequential FSM
    always @(posedge clk or posedge rst) begin

        if (rst) begin
            current_state <= IDLE;
            shift_reg <= 10'b1111111111;
            bit_count <= 0;
            tx <= 1'b1;
            busy <= 1'b0;
        end

        else begin

            case (current_state)

                // STATE 1: IDLE
                IDLE: begin
                    tx <= 1'b1;
                    busy <= 1'b0;
                    bit_count <= 0;

                    if (start) begin
                        // Load stop + data + start bits
                        shift_reg <= {1'b1, data_in, 1'b0};

                        busy <= 1'b1;
                        tx <= 1'b0;

                        current_state <= START;
                    end
                end

                // STATE 2: START
                START: begin
                    busy <= 1'b1;

                    if (baud_tick) begin
                        // Move to first data bit
                        tx <= shift_reg[1];

                        // Shift right to send LSB first
                        shift_reg <= {1'b1, shift_reg[9:1]};

                        bit_count <= 0;
                        current_state <= DATA;
                    end
                end

                // STATE 3: DATA
                DATA: begin
                    busy <= 1'b1;

                    if (baud_tick) begin

                        if (bit_count == 7) begin
                            // All 8 data bits transmitted
                            tx <= 1'b1;
                            current_state <= STOP;
                        end

                        else begin
                            // Send next data bit
                            shift_reg <= {1'b1, shift_reg[9:1]};
                            tx <= shift_reg[1];

                            bit_count <= bit_count + 1'b1;
                        end
                    end
                end

                // STATE 4: STOP
                STOP: begin
                    tx <= 1'b1;
                    busy <= 1'b1;

                    if (baud_tick) begin
                        // Transmission complete
                        current_state <= IDLE;
                        busy <= 1'b0;
                    end
                end

                default: begin
                    current_state <= IDLE;
                    tx <= 1'b1;
                    busy <= 1'b0;
                end

            endcase
        end
    end

endmodule
