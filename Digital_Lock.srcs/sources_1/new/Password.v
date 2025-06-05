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
    input enter,                    // 密码输入确认
    input [9:0] key_in,             // 密码输入0-9
    input key_up,               // 上按钮
    input key_down,             // 下按钮
    // input timeout,                  // 定时器超时信号5s

    // output reg correct,             // 密码正确标志
    output reg [3:0] digit0,        // 输出密码
    output reg [3:0] digit1,
    output reg [3:0] digit2,
    output reg [3:0] digit3,
    // output reg input_done,          // 输入完成标志
    // output reg lock_system          // 系统锁定标志

    output wire [7:0] led           // LED状态指示
);
    // drive_clock 工作时钟
    localparam      CLK_DIV = 4'd10;        // 分频系数 控制数码管刷新频率
    reg [3:0]       clk_cnt = 4'b0;         // 分频计数器，用于降低刷新频率
    reg             drive_clock;            // 用于驱动数码管的时钟

    // drive_clock_10k 由于5M*60*30 = 9_000_000_000 超过最大限制410_065_408，所以改用10k作为工作时钟
    localparam      CLK_DIV_10K = 8'd250; // 分频系数 控制30min锁定计时器
    reg [7:0]       clk_cnt_10k = 8'b0;   // 分频计数器，用于降低刷新频率
    reg             drive_clock_10k;      // 用于驱动30min锁定计时器的时钟

    wire            entershape;                  // 消抖信号 // 接受下级模块输出的信号一般用wire
    reg             entershape_buf;          // 按键输入缓冲

    wire [9:0]      keyshape;
    reg [9:0]       keyshape_up_buf;        // 按键输入缓冲
    reg [9:0]       keyshape_down_buf;      // 按键输入缓冲
    wire            key_up_shape;           // 上按钮消抖信号
    reg             key_up_shape_buf;       // 上按钮输入缓冲
    wire            key_down_shape;         // 下按钮消抖信号
    reg             key_down_shape_buf;     // 下按钮输入缓冲

    reg [1:0]       led_flag;               // LED状态标志
    reg [15:0]      led_blink_cnt;          // LED闪烁计数器

    reg [3:0]       stored_pwd [3:0];       // 储存密码 默认1234
    reg [3:0]       input_buf [3:0];        // 输入密码
    reg [2:0]       index;                  // 当前位数0-3
    reg [3:0]       digit_now;              // 当前位数的二进制存储

    reg [0:0]       opened;                 // 开启标志
    reg [0:0]       locked_30min;           // 系统锁定30min标志
    reg [0:0]       change_pwd;             // 密码更改模式标志
    reg [2:0]       fail_count;             // 失败次数计数
    reg [27:0]      locked_30min_cnt;       // 锁定计时器30min计数

    reg [0:0]       start_5s_flag;                  // 5s定时器启动标志
    parameter       DELAY_CYCLES = 32'd500_000_000; // 延时周期数（可配置） 5s
    wire            delay_finish_flag; // 延时结束标志
    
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

    always @(posedge drive_clock or negedge rst) begin // 分频计数器 10kHz
        if (!rst) begin
            clk_cnt_10k <= 4'b0;
            drive_clock_10k <= 1'b1;
        end
        else if (clk_cnt_10k == CLK_DIV_10K - 1'd1) begin
            clk_cnt_10k <= 4'b0;
            drive_clock_10k <= ~drive_clock_10k;    // 翻转时钟信号
        end 
        else begin
            clk_cnt_10k <= clk_cnt_10k + 1'b1;      // 计数器递增
            drive_clock_10k <= drive_clock_10k;     // 保持时钟信号不变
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
        .key_up         (key_up),           // 上按钮
        .key_down       (key_down),         // 下按钮

        .shape          (keyshape),          // 消抖信号
        .key_up_shape   (key_up_shape),      // 上按钮消抖信号
        .key_down_shape (key_down_shape)     // 下按钮消抖信号
    );

    LED led1(
        .clk            (clk),              // 100MHz clock
        .drive_clock    (drive_clock),      // 5MHz clock
        .rst            (rst),
        .flag           (led_flag),         //0  : LED off
                                            //1  : LED on
                                            //2  : LED blink(false)
                                            //3  : LED Flow(true)
        .led            (led)
    );

    delay delay1(
        .clk            (clk),              // 100MHz clock
        .reset          (rst),              // 异步复位
        .start          (start_5s_flag),    // 启动延时
        .delay_cycles   (DELAY_CYCLES),     // 延时周期数（可配置） 5s
        .flag           (delay_finish_flag) // 输出的 flag 信号
    );


    initial begin                           // 默认密码1234
        stored_pwd[3] = 4'd0;
        stored_pwd[2] = 4'd5;
        stored_pwd[1] = 4'd1;
        stored_pwd[0] = 4'd4;

        locked_30min = 0;                         // 30min未锁定
        opened = 0;                                 // 锁定
    end

    always @(posedge drive_clock_10k or negedge rst) begin                      // 按键上升沿激活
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

    always @(posedge drive_clock_10k or posedge rst) begin                      // 工作时钟上升激活
        if (!rst) begin
            index <= 0;             // 输入位数0
            input_buf[0] <= 4'd15;  // 输入清空
            input_buf[1] <= 4'd15;
            input_buf[2] <= 4'd15;
            input_buf[3] <= 4'd15;

            locked_30min <= 0;          // 30min锁定标志清零
            opened <= 0;                  // 锁定

            led_flag <= 2'b01;      // LED状态常亮 代表锁定
            led_blink_cnt <= 0;    // LED闪烁计数器清零

            start_5s_flag <= 0;         // 5s定时器启动标志清零
            fail_count <= 0;        // 失败次数0

            locked_30min_cnt <= 0;        // 30min锁定倒计时0

            change_pwd <= 0;              // 密码更改模式标志清零
        end
        else begin
            keyshape_down_buf <= keyshape; // 更新按键缓冲
            entershape_buf <= entershape;   // 更新按键缓冲
            key_up_shape_buf <= key_up_shape; // 更新上按钮缓冲
            key_down_shape_buf <= key_down_shape; // 更新下按钮缓冲

            if (led_flag == 2'b10) begin                                                    // LED闪烁1s
                led_blink_cnt <= led_blink_cnt + 1; // LED闪烁计数器加1
                if (led_blink_cnt == (16'd10_000 - 1)) begin
                    led_flag <= 2'b01; // LED闪烁结束，常亮
                    led_blink_cnt <= 0; // 重置计数器
                end
            end
            else if (locked_30min) begin                                                    // 锁定30min
                if (locked_30min_cnt >= 28'd18_000_000 - 1) begin                           // 锁定30min结束 10kk*60*30
                    locked_30min <= 0;          // 锁定标志清零
                    opened <= 0;                // 锁定
                    led_flag <= 2'b01;          // LED状态常亮 代表锁定
                    start_5s_flag <= 0;         // 5s定时器启动标志清零
                    fail_count <= 0;            // 失败次数清零
                    locked_30min_cnt <= 0;      // 锁定计时器清零
                    index <= 0;                 // 输入位数清零
                    input_buf[0] <= 4'd15;      // 输入清空
                    input_buf[1] <= 4'd15;
                    input_buf[2] <= 4'd15;
                    input_buf[3] <= 4'd15;
                end else begin                                                              // 锁定30min中
                    led_flag <= 2'b00;          // LED闪烁常闭
                    locked_30min_cnt <= locked_30min_cnt + 1;       // 锁定计时器加1
                end
            end
            else if (opened & (~change_pwd)) begin                                          // 非30min 已经解锁 未更改密码
                input_buf[0] <= 4'd11; // 显示外圈 代表解锁
                input_buf[1] <= 4'd14;
                input_buf[2] <= 4'd14;
                input_buf[3] <= 4'd13;
                led_flag <= 2'b11;  // LED流动效果
                if (key_up_shape && ~key_up_shape_buf) begin                                // 检测上按钮上升沿 开始更改密码
                    change_pwd <= 1; // 启动更改密码模式
                    input_buf[0] <= 4'd15; // 显示- 代表更改密码
                    input_buf[1] <= 4'd15;
                    input_buf[2] <= 4'd15;
                    input_buf[3] <= 4'd15;
                end
                else if (key_down_shape && ~key_down_shape_buf) begin                       // 检测下按钮上升沿 锁定
                    opened <= 0; // 锁定
                    start_5s_flag <= 0; // 停止5s定时器
                    led_flag <= 2'b01;      // LED状态常亮 代表锁定
                    index <= 0;         // 输入位数清零
                    input_buf[0] <= 4'd15; // 输入清空
                    input_buf[1] <= 4'd15;
                    input_buf[2] <= 4'd15;
                    input_buf[3] <= 4'd15;
                end
            end
            else if (opened & change_pwd) begin                                             // 非30min 已经解锁 更改密码
                // led_flag <= 2'b11;  // LED流动效果
                if ((~keyshape & keyshape_down_buf) && keyshape == 0'b0000000000) begin     // 检测哪个按键是下降沿 && 防爆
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
                else if (entershape && ~entershape_buf) begin                               // 检测回车键上升沿
                    stored_pwd[0] <= input_buf[0];  // 保存新密码
                    stored_pwd[1] <= input_buf[1];
                    stored_pwd[2] <= input_buf[2];
                    stored_pwd[3] <= input_buf[3];
                    change_pwd <= 0;                // 退出更改密码模式
                    opened <= 0;                    // 密码更改后自动锁定
                    start_5s_flag <= 0;             // 停止5s定时器
                    index <= 0;                     // 输入位数清零
                    input_buf[0] <= 4'd15;          // 输入清空
                    input_buf[1] <= 4'd15;
                    input_buf[2] <= 4'd15;
                    input_buf[3] <= 4'd15;
                    led_flag <= 2'b01;              // LED状态常亮 代表锁定
                    led_blink_cnt <= 0;    // LED闪烁计数器清零
                    fail_count <= 0;        // 失败次数0
                    locked_30min_cnt <= 0;        // 30min锁定倒计时0
                end
            end 
            else if ((~start_5s_flag) & (index == 1)) begin                                  // 非30min 锁定 第一次输入&延时5s没开始 开始延时
                start_5s_flag <= 1; // 启动5s定时器
                // LED 五秒倒计时启动
            end 
            else begin                                                                      // 非第一次输入 延时5s中 
                if ((~keyshape & keyshape_down_buf) && keyshape == 0'b0000000000) begin     // 检测哪个按键是下降沿 && 防爆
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
                else if (entershape && ~entershape_buf) begin                               // 检测回车键上升沿
                    if (stored_pwd[0] == input_buf[0] && 
                        stored_pwd[1] == input_buf[1] && 
                        stored_pwd[2] == input_buf[2] && 
                        stored_pwd[3] == input_buf[3]) begin                                // 密码正确

                        opened <= 1;         // 密码正确，解锁
                        index <= 0;         // 输入位数清零

                        start_5s_flag <= 0; // 停止5s定时器
                        fail_count <= 0;    // 错误次数清零
                        locked_30min <= 0; // 锁定30min标志清零
                        locked_30min_cnt <= 0; // 锁定计时器清零
                        change_pwd <= 0;  // 密码更改模式标志清零

                    end
                    else begin                                                              // 密码错误
                        opened <= 0;         // 密码错误，锁定
                        start_5s_flag <= 0; // 停止5s定时器

                        index <= 0;         // 输入位数清零
                        input_buf[0] <= 4'd15; // 显示- 清空
                        input_buf[1] <= 4'd15;
                        input_buf[2] <= 4'd15;
                        input_buf[3] <= 4'd15;

                        led_flag <= 2'b10;  // LED闪烁效果
                        
                        fail_count <= fail_count + 1; // 错误次数+1
                        if (fail_count == 3'd5) begin                                       // 错误次数达到5次
                            locked_30min <= 1; // 锁定30min
                            fail_count <= 0;    // 错误次数清零
                            locked_30min_cnt <= 0; // 锁定计时器清零
                            input_buf[0] <= 4'd14;      // 输入显示上下杠 代表锁定30min
                            input_buf[1] <= 4'd14;
                            input_buf[2] <= 4'd14;
                            input_buf[3] <= 4'd14;
                        end
                    end
                end
                else if (~delay_finish_flag) begin                                          // 非30min 锁定 非第一次输入 延时5s结束 未确认密码
                    opened <= 0; // 未及时输入密码 锁定
                    index <= 0; // 输入位数清零
                    input_buf[0] <= 4'd15; // 输入清空
                    input_buf[1] <= 4'd15;
                    input_buf[2] <= 4'd15;
                    input_buf[3] <= 4'd15;
                    start_5s_flag <= 0;  // 停止5s定时器
                    led_flag <= 2'b01;      // LED状态常亮 代表锁定
                end 
            end
        end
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
	.probe1(start_5s_flag), // input wire [0:0]  probe1 
	.probe2(delay_finish_flag), // input wire [3:0]  probe2 
	.probe3(keyshape), // input wire [3:0]  probe3 
	.probe4(entershape), // input wire [5:0]  probe4 
	.probe5(led) // input wire [6:0]  probe5
);

endmodule
