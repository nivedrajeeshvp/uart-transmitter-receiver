
`timescale 1ns/1ps

module tb_uart_loopback;

    reg clk = 0;
    reg reset = 1;

    reg tx_start = 0;
    reg [7:0] tx_data = 0;

    wire tx_serial;
    wire tx_busy;

    wire [7:0] rx_data;
    wire rx_valid;
    wire rx_busy;
    wire rx_frame_error;

    integer errors = 0;
    integer i;

    reg [7:0] test_data [0:3];

    // UART TRANSMITTER
    uart_tx #(
        .CLKS_PER_BIT(4)
    ) transmitter (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx_serial),
        .tx_busy(tx_busy)
    );

    // UART RECEIVER
    uart_rx #(
        .CLKS_PER_BIT(4)
    ) receiver (
        .clk(clk),
        .reset(reset),
        .rx_serial(tx_serial),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_busy(rx_busy),
        .rx_frame_error(rx_frame_error)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        test_data[0] = 8'h41;
        test_data[1] = 8'h55;
        test_data[2] = 8'hAA;
        test_data[3] = 8'hFF;

        $dumpfile("uart_loopback.vcd");
        $dumpvars(0, tb_uart_loopback);

        // Reset
        repeat(3) @(negedge clk);
        reset = 0;

        // Test four data patterns
        for (i = 0; i < 4; i = i + 1) begin

            @(negedge clk);

            tx_data = test_data[i];
            tx_start = 1;

            @(negedge clk);
            tx_start = 0;

            // Wait for receiver to finish
            wait(rx_valid == 1);

            #1;

            $display("--------------------------------");
            $display("TEST CASE: %0d", i+1);
            $display("TRANSMITTED: %h", tx_data);
            $display("RECEIVED:    %h", rx_data);

            assert (rx_data === tx_data &&
                    rx_frame_error === 1'b0)
            begin

                   $display("ASSERTION PASS: Data received correctly");

            end

            else begin

                   $error("ASSERTION FAILED: Data mismatch or frame error");
                   errors = errors + 1;

            end

            wait(tx_busy == 0);
            repeat(2) @(negedge clk);

        end

        $display("--------------------------------");

        if (errors == 0)
            $display("UART LOOPBACK: ALL TESTS PASSED");
        else
            $display("UART LOOPBACK: TESTS FAILED");

        $display("TOTAL ERRORS: %0d", errors);

        $display("--------------------------------");

        #20;
        $finish;

    end

endmodule
