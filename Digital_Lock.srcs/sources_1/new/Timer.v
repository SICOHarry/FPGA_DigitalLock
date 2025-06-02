`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/01 16:23:47
// Design Name: 
// Module Name: Timer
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


module Timer(
    input clk,
    input rst,
    input start,
    output reg timeout,
    output reg [2:0] time_left  // 倒计时数字 (5秒 -> 0秒)
);
    reg [25:0] count;   // 50 MHz 1s=50,000,000 所以用一个26位的寄存器

    always @(posedge clk or posedge rst) begin  // 时钟上升沿或复位上升沿激活
        if (rst) begin                          // 复位信号
            count <= 0; // 计数器清零
            time_left <= 5; // 设为5s
            timeout <= 0;   // 超时标志清零
        end else if (start) begin               // 开始计时
            if (count >= 50_000_000) begin // 1秒（50MHz时钟）
                count <= 0;
                if (time_left > 0)
                    time_left <= time_left - 1;
                else
                    timeout <= 1;   // 五次结束，置位超时标志
            end else begin
                count <= count + 1; // 正常计数
            end
        end else begin                          // 没到5s start拉低 强制复位
            count <= 0;
            time_left <= 5;
            timeout <= 0;
        end
    end
endmodule

