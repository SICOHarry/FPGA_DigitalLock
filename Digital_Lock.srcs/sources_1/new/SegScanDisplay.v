`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/01 17:06:30
// Design Name: 
// Module Name: SegScanDisplay
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module SegScanDisplay(
    input clk,
    input enable,
    input wire [3:0] digit0, digit1, digit2, digit3,

    output reg [6:0] seg,             // 段选a~g
    output reg [3:0] an               // 位选an0~an3
);

    reg [1:0] scan_cnt = 0;           // 用于扫描四位数码管
    reg [16:0] clkdiv = 0;            // 分频计数器，用于降低刷新频率
    reg [3:0] current_digit;

    always @(posedge clk) begin
        clkdiv <= clkdiv + 1;
        if (clkdiv == 0) begin // 大约每 1ms 刷新一位（假设 100MHz 时钟）
            scan_cnt <= scan_cnt + 1;
        end
    end

    always @(*) begin
        if (!enable) begin
            seg = 7'b0111111;
            an = 4'b1111;
        end else begin
            case(scan_cnt)
                2'd0: begin an = 4'b1110; current_digit = digit0; end
                2'd1: begin an = 4'b1101; current_digit = digit1; end
                2'd2: begin an = 4'b1011; current_digit = digit2; end
                2'd3: begin an = 4'b0111; current_digit = digit3; end
            endcase

            case(current_digit)
                4'd0: seg = 7'b1000000;
                4'd1: seg = 7'b1111001;
                4'd2: seg = 7'b0100100;
                4'd3: seg = 7'b0110000;
                4'd4: seg = 7'b0011001;
                4'd5: seg = 7'b0010010;
                4'd6: seg = 7'b0000010;
                4'd7: seg = 7'b1111000;
                4'd8: seg = 7'b0000000;
                4'd9: seg = 7'b0010000;
                default: seg = 7'b1111111; // 显示空白
            endcase
        end
    end

endmodule

