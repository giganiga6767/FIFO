`timescale 1ns/1ps

module tb;
    parameter N = 4;
    parameter DATAWIDTH = 8;

    reg wclk, rclk;
    reg readen, writeen;
    reg resetr, resetw;
    reg [DATAWIDTH-1:0] w_data;

    wire [DATAWIDTH-1:0] rdata;
    wire empty, full;

    top #(
        .N(N),
        .DATAWIDTH(DATAWIDTH)
    ) dut (
        .wclk(wclk),
        .rclk(rclk),
        .readen(readen),
        .writeen(writeen),
        .resetr(resetr),
        .resetw(resetw),
        .w_data(w_data),
        .rdata(rdata),
        .empty(empty),
        .full(full)
    );

    // Asynchronous clocks: wclk = 100 MHz (10 ns), rclk = ~71.4 MHz (14 ns)
    initial begin
        wclk = 1'b0;
        forever #5 wclk = ~wclk;
    end

    initial begin
        rclk = 1'b0;
        forever #7 rclk = ~rclk;
    end

    // Print write-domain state on posedge wclk
    always @(posedge wclk) begin
        $display("[W %0t ns] rst_w=%b wen=%b dowrite=%b full=%b empty=%b waddr=%h w_data=%h rdata=%h gw=%b gr_s=%b",
                 $time, resetw, writeen, (writeen & ~full), full, empty,
                 dut.waddr, w_data, rdata, dut.gray_write, dut.gray_read_sync);
    end

    // Print read-domain state on posedge rclk
    always @(posedge rclk) begin
        $display("[R %0t ns] rst_r=%b ren=%b doread=%b empty=%b full=%b raddr=%h rdata=%h w_data=%h gr=%b gw_s=%b",
                 $time, resetr, readen, (readen & ~empty), empty, full,
                 dut.raddr, rdata, w_data, dut.gray_read, dut.gray_write_sync);
    end

    integer i;
    initial begin
        writeen = 1'b0;
        readen  = 1'b0;
        resetw  = 1'b1;
        resetr  = 1'b1;
        w_data  = {DATAWIDTH{1'b0}};

        $display("=== RESET ASSERTED ===");
        #25;
        resetw = 1'b0;
        resetr = 1'b0;
        $display("=== RESET DEASSERTED ===");
        #20;

        // 1. Write 10 words (depth is 8 for N=4)
        $display("=== PHASE 1: WRITE 10 WORDS ===");
        for (i = 0; i < 10; i = i + 1) begin
            @(negedge wclk);
            writeen = 1'b1;
            w_data  = 8'h10 + i[7:0];
        end
        @(negedge wclk);
        writeen = 1'b0;
        w_data  = 8'h00;

        // Wait for CDC pointer sync
        #80;

        // 2. Read 10 words
        $display("=== PHASE 2: READ 10 WORDS ===");
        for (i = 0; i < 10; i = i + 1) begin
            @(negedge rclk);
            readen = 1'b1;
        end
        @(negedge rclk);
        readen = 1'b0;

        #60;

        // 3. Concurrent write and read
        $display("=== PHASE 3: CONCURRENT R/W ===");
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge wclk);
            writeen = (i % 2 == 0) ? 1'b1 : 1'b0;
            w_data  = 8'hA0 + i[7:0];

            @(negedge rclk);
            readen  = (i % 3 != 0) ? 1'b1 : 1'b0;
        end

        @(negedge wclk);
        writeen = 1'b0;
        @(negedge rclk);
        readen = 1'b0;

        #100;
        $display("=== SIMULATION COMPLETE ===");
        $stop;
    end
endmodule