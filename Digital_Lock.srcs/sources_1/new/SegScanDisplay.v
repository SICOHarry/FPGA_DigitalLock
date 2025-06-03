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
    input rst,
    input enable,
    input wire [3:0] digit0, digit1, digit2, digit3,

    output reg [6:0] seg,             // 段选a~g
    output reg [3:0] an               // 位选an0~an3
);
    localparam      CLK_DIV = 4'd10;        // 分频系数 控制数码管刷新频率
    localparam      MAX_NUM = 17'd10000;    // 计数 用来数出1ms来实现数码管刷新

    reg [3:0]       clk_cnt = 4'b0;         // 分频计数器，用于降低刷新频率
    reg             drive_clock;            // 用于驱动数码管的时钟

    reg [16:0]      cnt_1ms = 17'b0;        // 用来计数1ms的计数器
    reg             flag_1ms;               // 1ms标志位，用于触发数码管刷新

    
    reg [3:0]       current_digit;          // 当前显示的数字
    reg [15:0]      num;                    // 四个数字的内部寄存器

    // assign          digit0 = 4'b0000;                // 四位数码管初始值为0
    // assign          digit1 = 4'b0000;
    // assign          digit2 = 4'b0000;
    // assign          digit3 = 4'b0000;
    // reg o_flag=1'b0; //熄灭标志

    always @(posedge clk or negedge rst) begin // 分频计数器 10MHz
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


    always @(posedge drive_clock or negedge rst) begin // 更新数码管显示的数字
        if (!rst) begin
            num <= 16'b0;                   // 复位时清零
        end
        else begin
            num <= {digit3, digit2, digit1, digit0}; // 更新数码管显示的数字
        end
    end

    always @(posedge drive_clock or negedge rst) begin // 1ms发出一次脉冲 用来刷新数码管
        if (!rst) begin
            cnt_1ms <= 17'b0;               // 复位时清零
            flag_1ms <= 1'b0;               // 复位时清零
        end
        else begin
            if (cnt_1ms < MAX_NUM - 1'b1) begin
                cnt_1ms <= cnt_1ms + 1'b1;      // 计数器递增
                flag_1ms <= flag_1ms;               // 标志位清零
            end
            else begin
                cnt_1ms <= 17'b0;               // 计数器清零
                flag_1ms <= ~flag_1ms;               // 标志位置位，表示已计数到1ms
            end
        end
    end
    
    // always @(posedge drive_clock or negedge rst) begin // 熄灭标志
    //     if (!rst) begin
    //         o_flag = 1'b0;
    //     end
    //     else begin
    //         if (cnt_1ms == MAX_NUM - 17'd2 && !flag_1ms) begin
    //                     o_flag = 1'b1;
    //         end
    //         else if (cnt_1ms == 1'b1 && flag_1ms ) begin
    //                     o_flag = 1'b0;
    //                 end
    //         else begin
    //             o_flag<=o_flag;
    //         end
    //     end
    // end




    always @(posedge flag_1ms or negedge rst) begin // 数码管选择
        if (!rst) begin
            an <= 4'b1111;                    // 复位时关闭所有数码管
         
        end
        else begin
            if (enable) begin
                case (an)
                    4'b1110: begin
                        current_digit <= num[7:4]; // 显示第1位数字
                        an <= 4'b1101;           // 选择下一个数码管
                    end
                    4'b1101: begin
                        current_digit <= num[11:8]; // 显示第2位数字
                        an <= 4'b1011;           // 选择下一个数码管
                    end
                    4'b1011: begin
                        current_digit <= num[15:12]; // 显示第3位数字
                        an <= 4'b0111;           // 选择下一个数码管
                    end
                    4'b0111: begin
                        current_digit <= num[3:0]; // 显示第0位数字
                        an <= 4'b1110;           // 回到第一个数码管
                    end
                    default: begin
                        an <= 4'b1110;           // 默认选择第一个数码管
                        current_digit <= num[3:0]; // 显示第0位数字
                    end
                endcase
            end
        end
    end

    always @(negedge drive_clock) begin // 数码管显示or negedge rst
        // if (!rst) begin
        //     seg <= 7'b1111111;               // 复位时关闭所有段选
        // end
        // else begin
    //    if(o_flag) begin
    //         seg <= 7'b1111111;    
    //    end
    //    else begin
            case (current_digit)             // 根据当前数字选择段选
                4'd0: seg <= 7'b1000000;      // 显示0
                4'd1: seg <= 7'b1111001;      // 显示1
                4'd2: seg <= 7'b0100100;      // 显示2
                4'd3: seg <= 7'b0110000;      // 显示3
                4'd4: seg <= 7'b0011001;      // 显示4
                4'd5: seg <= 7'b0010010;      // 显示5
                4'd6: seg <= 7'b0000010;      // 显示6
                4'd7: seg <= 7'b1111000;      // 显示7
                4'd8: seg <= 7'b0000000;      // 显示8
                4'd9: seg <= 7'b0010000;      // 显示9
                4'd10: seg <= 7'b1111111;     // 禁用时清除当前数字
                4'd11: seg <= 7'b0111111;     // 显示-
                default: seg <= 7'b0111111;   // 无效输入，显示空白
            endcase
        // end
    end

ila_0 your_instance_name (
	.clk(clk), // input wire clk


	.probe0(rst), // input wire [0:0]  probe0  
	.probe1(drive_clock), // input wire [0:0]  probe1 
	.probe2(flag_1ms), // input wire [0:0]  probe2 
	.probe3(an), // input wire [3:0]  probe3 
	.probe4(current_digit), // input wire [3:0]  probe4 
	.probe5(seg) // input wire [6:0]  probe5
);

endmodule

