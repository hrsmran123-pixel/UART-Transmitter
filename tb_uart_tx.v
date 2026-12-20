
`timescale 1ns/1ps

module tb_uart_tx;

    // Clock and baud configuration
    parameter CLK_PERIOD = 10;
    parameter BIT_CLKS = 16;  // Short interval for fast simulation

    localparam BIT_TIME = CLK_PERIOD * BIT_CLKS;

    // Testbench signals
    reg clk;
    reg rst;
    reg start;
    reg [7:0] data_in;
    reg baud_tick;

    wire tx;
    wire busy;

    // Received byte
    reg [7:0] received;

    integer baud_count;

    // Instantiate the transmitter
    uart_tx uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(data_in),
        .baud_tick(baud_tick),
        .tx(tx),
        .busy(busy)
    );

    // --------------------------------
    // 1. CLOCK GENERATION
    // --------------------------------

    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    // --------------------------------
    // 2. BAUD TICK GENERATION
    // --------------------------------

    always @(posedge clk or posedge rst) begin

        if (rst) begin
            baud_count <= 0;
            baud_tick <= 0;
        end

        else if (baud_count == BIT_CLKS-1) begin
            baud_count <= 0;
            baud_tick <= 1;
        end

        else begin
            baud_count <= baud_count + 1;
            baud_tick <= 0;
        end

    end

    // --------------------------------
    // 3. SEND ONE BYTE
    // --------------------------------

    task send_byte;
        input [7:0] value;

        begin

            // Wait until transmitter is free
            wait(busy == 0);

            @(negedge clk);

            data_in = value;
            start = 1;

            @(negedge clk);
            start = 0;

            // Wait for transmission to complete
            wait(busy == 1);
            wait(busy == 0);

        end
    endtask

    // --------------------------------
    // 4. SERIAL RECEIVER / MONITOR
    // --------------------------------

    task receive_byte;
        output reg [7:0] value;

        integer i;

        begin

            // Wait for falling edge (start bit)
            @(negedge tx);

            // Sample in the middle of start bit
            #(BIT_TIME/2);

            if (tx !== 1'b0)
                $display("ERROR: Invalid start bit");

            // Sample 8 data bits
            for (i = 0; i < 8; i = i + 1) begin

                #(BIT_TIME);

                value[i] = tx;

            end

            // Check stop bit
            #(BIT_TIME);

            if (tx !== 1'b1)
                $display("ERROR: Invalid stop bit");

            $display(
                "Received character: %c | ASCII: %h",
                value, value
            );

        end
    endtask

    // --------------------------------
    // 5. MAIN TEST
    // --------------------------------

    initial begin

        // Initialize
        rst = 1;
        start = 0;
        data_in = 0;
        baud_tick = 0;

        // Apply reset
        #30;
        rst = 0;

        // Align first transmission to baud timing
        @(negedge baud_tick);

        // Send and receive HELLO
        fork

            begin
                send_byte(8'h48); // H
                send_byte(8'h45); // E
                send_byte(8'h4C); // L
                send_byte(8'h4C); // L
                send_byte(8'h4F); // O
            end

            begin
                receive_byte(received);
                receive_byte(received);
                receive_byte(received);
                receive_byte(received);
                receive_byte(received);
            end

        join

        $display("--------------------------------");
        $display("HELLO transmission completed!");
        $display("--------------------------------");

        #100;
        $finish;

    end

endmodule
