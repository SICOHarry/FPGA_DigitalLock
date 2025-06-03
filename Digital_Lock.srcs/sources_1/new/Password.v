`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/01 16:44:04
// Design Name: 
// Module Name: Password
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


module Password(
    input clk,
    input rst,
    input enter,                    // 一位密码输入确认
    // input change_pwd,               // 密码更改模式
    input [9:0] key_in,             // 密码输入0-9
    // input timeout,                  // 定时器超时信号5s

    // output reg correct,             // 密码正确标志
    output reg [3:0] digit0,        // 输出密码
    output reg [3:0] digit1,
    output reg [3:0] digit2,
    output reg [3:0] digit3
    // output reg input_done,          // 输入完成标志
    // output reg lock_system          // 系统锁定标志
);
    // reg [3:0] stored_pwd [3:0];     // 储存密码 默认1234
    reg [3:0] input_buf [3:0];      // 输入密码
    reg [2:0] index;                // 当前位数0-3
    reg [3:0] digit_now;            // 当前位数的二进制存储
    // reg [2:0] fail_count;           // 失败次数计数
    // reg [31:0] lock_timer;          // 锁定计时器30min计数
    // reg locked;                     // 系统锁定标志
    // reg start_5s;                   // 5s定时器启动标志

    // 实例化5s定时器模块
    // Timer timer_inst (
    //     .clk(clk),
    //     .rst(rst),

    //     .start(start_5s),
    //     .timeout(timeout)
    // );

    // //例化模块
    // shake shake1(		
    // 	.clk   (clk),		  
    // 	.rst   (rst),    
    // 	.key   (enter),      
    // 	.shape (shape)
    // );

    // initial begin                   // 默认密码1234
    //     stored_pwd[0] = 4'd1;
    //     stored_pwd[1] = 4'd2;
    //     stored_pwd[2] = 4'd3;
    //     stored_pwd[3] = 4'd4;
    //     locked = 0;                 // 未锁定
    // end

    always @(posedge clk or posedge rst) begin  // 时钟上升沿或复位上升沿激活
        if (rst) begin                          // 复位
            index <= 0;             // 输入位数0
            input_buf[0] <= 4'd15;  // 输入清空
            input_buf[1] <= 4'd15;
            input_buf[2] <= 4'd15;
            input_buf[3] <= 4'd15;
            digit0 <= 4'd15;        // 输出清空
            digit1 <= 4'd15;
            digit2 <= 4'd15;
            digit3 <= 4'd15;
            // fail_count <= 0;        // 失败次数0
            // locked <= 0;            // 未锁定
            // start_5s <= 1;          // 5s定时器启动
            // lock_timer <= 0;        // 30min锁定倒计时0
            // input_done <= 0;        // 输入未完成
        end
        // else if (locked) begin              // 错误次数过多被锁定30min
        //     if (lock_timer >= 900_000_000) begin // 30分钟到（50MHz）
        //         locked <= 0;
        //         fail_count <= 0;
        //         lock_timer <= 0;
        //     end else begin
        //         lock_timer <= lock_timer + 1;       // 30min计数
        //     end
        // end
        // else if (start_5s == 0) begin
        //     start_5s <= 1;          // 重置5s定时器
        // end
        // else if (timeout) begin             // 超时5秒后自动清除输入
        //     index <= 0;
        //     input_done <= 0;
        //     start_5s <= 0;          // 停止5s定时器
        // end
        else if (shape && index < 4) begin  // 输入确认
            case(key_in)
                10'b0000000001: digit_now <= 4'd0;  // 输入0
                10'b0000000010: digit_now <= 4'd1;  // 输入1
                10'b0000000100: digit_now <= 4'd2;  // 输入2
                10'b0000001000: digit_now <= 4'd3;  // 输入3
                10'b0000010000: digit_now <= 4'd4;  // 输入4
                10'b0000100000: digit_now <= 4'd5;  // 输入5
                10'b0001000000: digit_now <= 4'd6;  // 输入6
                10'b0010000000: digit_now <= 4'd7;  // 输入7
                10'b0100000000: digit_now <= 4'd8;  // 输入8
                10'b1000000000: digit_now <= 4'd9;  // 输入9
                default: digit_now <= 4'd15;        // 无效输入，显示空白
            endcase
            input_buf[index] <= digit_now;          // 存储输入
            digit3 <= input_buf[3];                 // 更新输出
            digit2 <= input_buf[2];
            digit1 <= input_buf[1];
            digit0 <= input_buf[0];
            index <= index + 1;             // 输入位数+1
            if (index == 4) begin
                index <= 0;                         // 循环
                // input_done <= 1;
                // if (change_pwd) begin
                //     stored_pwd[0] <= input_buf[0];
                //     stored_pwd[1] <= input_buf[1];
                //     stored_pwd[2] <= input_buf[2];
                //     stored_pwd[3] <= input_buf[3];
                //     correct <= 1;
                // end
                // else begin
                    // if ((stored_pwd[0] == input_buf[0]) &&
                    //     (stored_pwd[1] == input_buf[1]) &&
                    //     (stored_pwd[2] == input_buf[2]) &&
                    //     (stored_pwd[3] == input_buf[3])) begin
                    //     correct <= 1;                   // 密码正确
                    //     fail_count <= 0;
                    // end
                    // else begin
                        // correct <= 0;                   // 密码错误
                        // fail_count <= fail_count + 1;   // 错误次数+1
                        // if (fail_count >= 4)            // 错误次数超过4次
                            // locked <= 1;
                    // end
                // end
            end
            // start_5s <= 0;          // 停止5s定时器
        end
        // lock_system <= locked;
    end
endmodule
