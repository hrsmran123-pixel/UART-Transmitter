
/*
Project: UART Baud Rate Generator Testbench
Purpose:
This testbench checks whether the baud generator
produces a tick after the expected number of
clock cycles.

It generates a clock, applies reset, and observes
the tick output.
*/

module tb;

    // Declare input signals as registers
    reg clk;
    reg rst;

    // Declare output signal as wire
    wire tick;

    // Create an instance of the baud generator
    // DIVISOR is set to 10 for easy simulation
    baud_generator #(
        .DIVISOR(10)
    ) uut (
        .clk(clk),
        .rst(rst),
        .tick(tick)
    );

    // Generate clock with a 20 ns time period
    // Clock changes every 10 ns
    always #10 clk = ~clk;

    initial begin

        // Initialize clock and activate reset
        clk = 0;
        rst = 1;

        // Keep reset active for 20 ns
        #20;
        rst = 0;  // Release reset

        // Allow simulation to run
        #500;

        // Stop simulation
        $finish;
    end

    // Generate waveform file for viewing signals
    initial begin
        $dumpfile("baud.vcd");
        $dumpvars(0, tb);
    end

endmodule
