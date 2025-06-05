`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/01 16:00:32
// Design Name: 
// Module Name: Top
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


module Top(
    input clk,
    input rst,
    input [9:0] key_in,         // 密码输入0-9
    input enter,                // 单位密码确认按钮
    input key_up,               // 上按钮
    input key_down,             // 下按钮

    output wire [6:0] seg,           // 数码管显示
    output wire [3:0] an,            // 数码管位选

    output wire [7:0] led,          // LED指示灯
    output wire [4:0] led_5s      // LED倒计时5s
);
    wire [3:0] input_buf [3:0]; // 当前输入
    wire [3:0] pwd_buf   [3:0]; // 当前密码
    wire [1:0] input_count;     // 当前输入位数
    wire [3:0] digit0;        // 输出密码
    wire [3:0] digit1;
    wire [3:0] digit2;
    wire [3:0] digit3;

    // 实例化密码模块
    Password password_inst (
        .clk(clk),
        .rst(rst),
        .enter(enter),
        .key_in(key_in),
        .key_up(key_up),
        .key_down(key_down),

        .digit0(digit0),
        .digit1(digit1),
        .digit2(digit2),
        .digit3(digit3),

        .led(led),
        .led_5s(led_5s)
    );
    
    // 实例化数码管显示模块
    SegScanDisplay display_inst (
        .clk(clk),
        .rst(rst),
        .enable(1'b1),
        .digit0(digit0),
        .digit1(digit1),
        .digit2(digit2),
        .digit3(digit3),
        .seg(seg),
        .an(an)
    );
    

endmodule