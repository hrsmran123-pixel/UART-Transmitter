
/*
Project: UART Baud Rate Generator
Purpose:
This module generates a periodic tick signal
for UART communication.

The counter counts clock cycles up to DIVISOR-1.
When the count reaches the limit, it generates
a one-clock-cycle pulse called tick and resets
the counter to zero.
*/

module baud_generator #(
    parameter DIVISOR = 5208  // Clock cycles per UART bit
)(
    input clk,       // 50 MHz input clock
    input rst,       // Active-high reset
    output reg tick  // Output pulse for UART bit timing
);

    integer count;   // Stores the number of clock cycles

    // This block runs on every rising edge of the clock
    always @(posedge clk) begin

        // Reset counter and tick when reset is active
        if (rst) begin
            count <= 0;
            tick <= 0;
        end

        else begin

            // Check whether the required clock cycles are completed
            if (count == DIVISOR - 1) begin
                count <= 0;  // Restart counter
                tick <= 1;   // Generate one-cycle pulse
            end

            else begin
                count <= count + 1; // Increment counter
                tick <= 0;          // Keep tick LOW
            end

        end
    end

endmodule
