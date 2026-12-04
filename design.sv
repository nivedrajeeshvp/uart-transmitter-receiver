`timescale 1ns/1ps

module uart_tx #(
    parameter CLKS_PER_BIT = 4
)(
    input wire clk,
    input wire reset,
    input wire tx_start,
    input wire [7:0] tx_data,

    output reg tx,
    output reg tx_busy
);

    // FSM state definitions
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    // Internal registers
    reg [1:0] state;
    reg [15:0] clk_count;
    reg [2:0] bit_index;
    reg [7:0] data_reg;

    // UART transmitter FSM
    always @(posedge clk) begin

        if (reset) begin
            state     <= IDLE;
            tx        <= 1'b1;
            tx_busy   <= 1'b0;
            clk_count <= 0;
            bit_index <= 0;
            data_reg  <= 0;
        end

        else begin

            case (state)

                // IDLE STATE
                IDLE: begin
                    tx        <= 1'b1;
                    tx_busy   <= 1'b0;
                    clk_count <= 0;
                    bit_index <= 0;

                    if (tx_start) begin
                        data_reg  <= tx_data;
                        tx_busy   <= 1'b1;
                        tx        <= 1'b0;
                        state     <= START;
                    end
                end

                // START BIT
                START: begin

                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;
                        bit_index <= 0;
                        tx        <= data_reg[0];
                        state     <= DATA;
                    end

                    else begin
                        clk_count <= clk_count + 1;
                    end
                end

                // DATA BITS (LSB FIRST)
                DATA: begin

                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;

                        if (bit_index < 7) begin
                            bit_index <= bit_index + 1;
                            tx <= data_reg[bit_index + 1];
                        end

                        else begin
                            bit_index <= 0;
                            tx <= 1'b1;
                            state <= STOP;
                        end
                    end

                    else begin
                        clk_count <= clk_count + 1;
                    end
                end

                // STOP BIT
                STOP: begin
                    tx <= 1'b1;

                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 0;
                        tx_busy <= 1'b0;
                        state <= IDLE;
                    end

                    else begin
                        clk_count <= clk_count + 1;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx <= 1'b1;
                    tx_busy <= 1'b0;
                    clk_count <= 0;
                end

            endcase
        end
    end

endmodule

module uart_rx #(
    parameter CLKS_PER_BIT = 4
)(
    input wire clk,
    input wire reset,
    input wire rx_serial,

    output reg [7:0] rx_data,
    output reg rx_valid,
    output reg rx_busy,
    output reg rx_frame_error
);

    // FSM states
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    // Internal registers
    reg [1:0] state;
    reg [15:0] clk_count;
    reg [2:0] bit_index;

    reg [7:0] data_reg;

    always @(posedge clk) begin

        if (reset) begin

            state          <= IDLE;
            clk_count      <= 0;
            bit_index      <= 0;
            data_reg       <= 0;
            rx_data        <= 0;
            rx_valid       <= 0;
            rx_busy        <= 0;
            rx_frame_error <= 0;

        end

        else begin

            // Default pulse outputs
            rx_valid       <= 0;
            rx_frame_error <= 0;

            case (state)

                // IDLE
                IDLE: begin

                    rx_busy   <= 0;
                    clk_count <= 0;
                    bit_index <= 0;

                    if (rx_serial == 0) begin

                        state    <= START;
                        rx_busy  <= 1;

                    end
                end

                // START BIT VALIDATION
                START: begin

                    if (clk_count == (CLKS_PER_BIT/2)-1) begin

                        clk_count <= 0;

                        if (rx_serial == 0)
                            state <= DATA;
                        else
                            state <= IDLE;

                    end

                    else begin
                        clk_count <= clk_count + 1;
                    end
                end

                // RECEIVE DATA
                DATA: begin

                    if (clk_count == CLKS_PER_BIT-1) begin

                        clk_count <= 0;

                        data_reg[bit_index] <= rx_serial;

                        if (bit_index < 7)
                            bit_index <= bit_index + 1;

                        else begin
                            bit_index <= 0;
                            state <= STOP;
                        end

                    end

                    else begin
                        clk_count <= clk_count + 1;
                    end
                end

                // STOP BIT
                STOP: begin

                    if (clk_count == CLKS_PER_BIT-1) begin

                        clk_count <= 0;
                        state <= IDLE;
                        rx_busy <= 0;

                        if (rx_serial == 1) begin
                            rx_data  <= data_reg;
                            rx_valid <= 1;
                        end

                        else begin
                            rx_frame_error <= 1;
                        end

                    end

                    else begin
                        clk_count <= clk_count + 1;
                    end
                end

                default: begin
                    state <= IDLE;
                    clk_count <= 0;
                    rx_busy <= 0;
                end

            endcase
        end
    end

endmodule
