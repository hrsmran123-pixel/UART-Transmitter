
`timescale 1ns/1ps

module tb_uart_loopback;

    // Clock and baud configuration
    parameter CLKS_PER_BIT = 16;

    reg clk;
    reg rst;
    reg start;
    reg [7:0] data_in;
    reg baud_tick;

    // TX outputs
    wire tx;
    wire busy;

    // RX outputs
    wire [7:0] data_out;
    wire valid;
    wire framing_error;

    // Common serial connection
    wire uart_line;

    integer baud_count;
    integer timeout;

    // Connect TX output directly to RX input
    assign uart_line = tx;

    // Instantiate UART transmitter
    uart_tx u_tx (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(data_in),
        .baud_tick(baud_tick),
        .tx(tx),
        .busy(busy)
    );

    // Instantiate UART receiver
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) u_rx (
        .clk(clk),
        .rst(rst),
        .rx(uart_line),
        .data_out(data_out),
        .valid(valid),
        .framing_error(framing_error)
    );

    // Generate clock (10 ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Generate baud tick
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            baud_count <= 0;
            baud_tick <= 0;
        end
        else begin
            if (baud_count == CLKS_PER_BIT-1) begin
                baud_count <= 0;
                baud_tick <= 1;
            end
            else begin
                baud_count <= baud_count + 1;
                baud_tick <= 0;
            end
        end
    end

    // Main test procedure
    initial begin

        // Initialize signals
        rst = 1;
        start = 0;
        data_in = 8'h41;

        // Reset
        repeat (5) @(negedge clk);
        rst = 0;

        // Align transmission with baud tick
        @(posedge baud_tick);
        @(negedge clk);

        $display("--------------------------------");
        $display("UART LOOPBACK TEST STARTED");
        $display("Transmitted data = 0x%h", data_in);
        $display("--------------------------------");

        // Start transmission
        start = 1;
        @(negedge clk);
        start = 0;

        // Wait for receiver valid
        timeout = 0;

        while ((valid !== 1'b1) && (timeout < 2000)) begin
            @(negedge clk);
            timeout = timeout + 1;
        end

        // Compare transmitted and received data
        if (valid === 1'b1) begin

            if (data_out === 8'h41 && framing_error === 1'b0) begin
                $display("PASS: Data received correctly!");
                $display("Received data = 0x%h", data_out);
                $display("ASCII character = %c", data_out);
            end
            else begin
                $display("FAIL: Data mismatch or framing error!");
                $display("Expected = 0x41");
                $display("Received = 0x%h", data_out);
            end

        end
        else begin
            $display("FAIL: Receiver timeout!");
            $display("Check TX and RX timing.");
        end

        $display("--------------------------------");
        $finish;
    end

endmodule
