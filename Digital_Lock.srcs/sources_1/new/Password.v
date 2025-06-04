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
    localparam      CLK_DIV = 4'd10;        // 分频系数 控制数码管刷新频率
    reg [3:0]       clk_cnt = 4'b0;         // 分频计数器，用于降低刷新频率
    reg             drive_clock;            // 用于驱动数码管的时钟

    wire            entershape;                  // 消抖信号 // 接受下级模块输出的信号一般用wire
    reg             entershape_up_buf;          // 按键输入缓冲

    wire [9:0]      keyshape;
    reg [9:0]       keyshape_up_buf;        // 按键输入缓冲
    reg [9:0]       keyshape_down_buf;      // 按键输入缓冲

    reg [3:0]       stored_pwd [3:0];       // 储存密码 默认1234
    reg [3:0]       input_buf [3:0];      // 输入密码
    reg [2:0]       index;                  // 当前位数0-3
    reg [3:0]       digit_now;              // 当前位数的二进制存储

    reg [0:0]       locked;                 // 系统锁定标志
    // reg [2:0] fail_count;           // 失败次数计数
    // reg [31:0] lock_timer;          // 锁定计时器30min计数
    // reg start_5s;                   // 5s定时器启动标志

    always @(posedge clk or negedge rst) begin // 分频计数器 5MHz
        if (!rst) begin
            clk_cnt <= 4'b0;
            drive_clock <= 1'b1;
        end
        else if (clk_cnt == CLK_DIV - 1'd1) begin
            clk_cnt <= 4'b0;
            drive_clock <= ~drive_clock;    // 翻转时钟信号
        end 
        else begin
            clk_cnt <= clk_cnt + 1'b1;      // 计数器递增
            drive_clock <= drive_clock;     // 保持时钟信号不变
        end
    end

    //例化模块
    DeShake shake1(
        .drive_clock    (drive_clock),
        .rst            (rst),
        .key            (enter),

        .shape          (entershape)
    );

    KeyInput key_num_input(
        .clk            (clk),
        .rst            (rst),
        .key_in         (key_in),           // 密码输入0-9

        .shape          (keyshape)          // 消抖信号
    );

    initial begin                           // 默认密码1234
        stored_pwd[3] = 4'd1;
        stored_pwd[2] = 4'd2;
        stored_pwd[1] = 4'd3;
        stored_pwd[0] = 4'd4;

        locked = 0;                         // 锁定
    end

    always @(posedge drive_clock or negedge rst) begin                      // 按键上升沿激活
        if (!rst) begin
            keyshape_up_buf <= 10'b0; // 复位时清空按键缓冲
            digit_now <= 4'd15; // 复位时清空当前位数
        end 
        else begin
            digit_now <= digit_now;                 // 保持当前位数
            keyshape_up_buf <= keyshape; // 更新按键缓冲
            case (keyshape & ~keyshape_up_buf)        // 检测哪个按键是上升沿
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
                10'b0000000000: digit_now <= digit_now;    // 保持
                default: digit_now <= 4'd15;        // 无效输入，显示-
            endcase
        end
    end

    always @(posedge drive_clock or posedge rst) begin                      // 按键下降沿激活
        if (!rst) begin
            index <= 0;             // 输入位数0
            input_buf[0] <= 4'd15;  // 输入清空
            input_buf[1] <= 4'd15;
            input_buf[2] <= 4'd15;
            input_buf[3] <= 4'd15;

            locked <= 0;                // 系统锁定
            // fail_count <= 0;        // 失败次数0

            // start_5s <= 1;          // 5s定时器启动
            // lock_timer <= 0;        // 30min锁定倒计时0
            // input_done <= 0;        // 输入未完成
        end
        else begin
            // if (change_pwd) begin     // 密码更改模式
            //     input_done <= 1;       // 输入完成标志置位
            // end else begin             // 密码输入模式
            //     input_done <= 0;       // 输入未完成标志清零
            // end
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
            keyshape_down_buf <= keyshape; // 更新按键缓冲
            entershape_up_buf <= entershape;   // 更新按键缓冲
            if ((~keyshape & keyshape_down_buf) && keyshape == 0'b0000000000) begin // 检测哪个按键是下降沿 && 防爆
                case (index)
                    3: begin
                        input_buf[0] <= digit_now; // 输入当前位数
                        index <= 0;         // 输入位数清零
                    end
                    2: begin 
                        input_buf[1] <= digit_now;
                        index <= index + 1; // 输入位数+1
                    end
                    1: begin 
                        input_buf[2] <= digit_now;
                        index <= index + 1; // 输入位数+1
                    end
                    0: begin 
                        input_buf[3] <= digit_now;
                        index <= index + 1; // 输入位数+1
                    end
                    default: ; // 不处理其他情况
                endcase
            end
            else if (entershape && ~entershape_up_buf) begin // 检测回车键按下
                if (~locked) begin
                    if (stored_pwd[0] == input_buf[0] && 
                        stored_pwd[1] == input_buf[1] && 
                        stored_pwd[2] == input_buf[2] && 
                        stored_pwd[3] == input_buf[3]) begin
                        locked <= 1;        // 密码正确，解锁
                        input_buf[0] <= 4'd6; // 显示6
                        input_buf[1] <= 4'd6;
                        input_buf[2] <= 4'd6;
                        input_buf[3] <= 4'd6;
                    end
                    else begin
                        locked <= 1;        // 密码错误，保持锁定
                        input_buf[0] <= 4'd12; // 显示H
                        input_buf[1] <= 4'd12;
                        input_buf[2] <= 4'd12;
                        input_buf[3] <= 4'd12;
                        // fail_count <= fail_count + 1; // 错误次数+1
                        // if (fail_count >= 4) begin
                        //     locked <= 1;    // 锁定30分钟
                        // end
                    end
                end
            end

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
                // start_5s <= 0;          // 停止5s定时器
        end
        // lock_system <= locked;
    end

    always @(posedge drive_clock or posedge rst) begin                        // 输出当前值
        if (!rst) begin
            digit0 <= 4'd15; // 清空输出
            digit1 <= 4'd15;
            digit2 <= 4'd15;
            digit3 <= 4'd15;
        end 
        else begin
            digit0 <= input_buf[0]; // 输出当前输入
            digit1 <= input_buf[1];
            digit2 <= input_buf[2];
            digit3 <= input_buf[3];
        end
    end

ila_0 your_instance_name (
	.clk(clk), // input wire clk


	.probe0(drive_clock), // input wire [0:0]  probe0  
	.probe1(entershape), // input wire [0:0]  probe1 
	.probe2(digit_now), // input wire [3:0]  probe2 
	.probe3(digit0), // input wire [3:0]  probe3 
	.probe4(digit1), // input wire [3:0]  probe4 
	.probe5(digit2) // input wire [3:0]  probe5
);

endmodule
