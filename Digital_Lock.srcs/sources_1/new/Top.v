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
    // input change_pwd,           // 更改密码开关

    output wire [6:0] seg,           // 数码管显示
    output wire [3:0] an            // 数码管位选
    // output lock_system          // 系统锁定标志
);
    // 内部信号定义
    // wire timeout_5s;            // 每位的5s超时标志
    // wire locked_30min;          // 锁定30分钟标志
    // wire start;                 // 开始标志
    // wire input_done;            // 输入完成标志
    // wire correct;               // 密码正确标志
    // wire lock_system;           // 系统锁定标志
    // wire [6:0] seg;             // 数码管显示
    // wire [3:0] an;              // 数码管位选
    wire [3:0] input_buf [3:0]; // 当前输入
    wire [3:0] pwd_buf   [3:0]; // 当前密码
    wire [1:0] input_count;     // 当前输入位数
    reg [3:0] digit0;        // 输出密码
    reg [3:0] digit1;
    reg [3:0] digit2;
    reg [3:0] digit3;

    // // 实例化定时器模块
    // Timer timer_inst (
    //     .clk(clk),
    //     .rst(rst),

    //     .start(input_valid),
    //     .timeout(timeout_5s)
    // );

    // // 实例化密码输入模块
    // Password password_inst (
    //     .clk(clk),
    //     .rst(rst),
    //     .enter(enter),
    //     // .change_pwd(change_pwd),
    //     .key_in(key_in),
    //     // .timeout(timeout_5s),

    //     // .correct(correct),
    //     .digit0(digit0),
    //     .digit1(digit1),
    //     .digit2(digit2),
    //     .digit3(digit3)
    //     // .input_done(input_done),
    //     // .lock_system(lock_system)
    // );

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

    always @(posedge clk) begin
        digit0 <= 4'b0001;
        digit1 <= 4'b0010;
        digit2 <= 4'b0011;
        digit3 <= 4'b0100;
    end    
    

endmodule