`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/04 11:15:52
// Design Name: 
// Module Name: KeyInput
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


module KeyInput(
    input clk,
    input rst,
    input [9:0] key_in,                 // 密码输入0-9
    input key_up,               // 上按钮
    input key_down,             // 下按钮

    output [9:0] shape,         // 消抖信号
    output key_up_shape,        // 上按钮消抖信号
    output key_down_shape       // 下按钮消抖信号
);
    localparam      CLK_DIV = 4'd10;        // 分频系数 控制数码管刷新频率
    reg [3:0]       clk_cnt = 4'b0;         // 分频计数器，用于降低刷新频率
    reg             drive_clock;            // 用于驱动数码管的时钟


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

    DeShake key_up_in(                     // key_up
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_up),          //按键信号

        .shape          (key_up_shape)     //消抖信号
    );

    DeShake key_down_in(                   // key_down
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_down),        //按键信号

        .shape          (key_down_shape)   //消抖信号
    );

    DeShake key_in0(                        // key0
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_in[0]),        //按键信号

        .shape          (shape[0])          //消抖信号
    );

    DeShake key_in1(                        // key1
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_in[1]),        //按键信号

        .shape          (shape[1])          //消抖信号
    );

    DeShake key_in2(                        // key2
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_in[2]),        //按键信号

        .shape          (shape[2])          //消抖信号
    );

    DeShake key_in3(                        // key3
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_in[3]),        //按键信号

        .shape          (shape[3])          //消抖信号
    );

    DeShake key_in4(                        // key4
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_in[4]),        //按键信号

        .shape          (shape[4])          //消抖信号
    );

    DeShake key_in5(                        // key5
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_in[5]),        //按键信号

        .shape          (shape[5])          //消抖信号
    );

    DeShake key_in6(                        // key6
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_in[6]),        //按键信号

        .shape          (shape[6])          //消抖信号
    );

    DeShake key_in7(                        // key7
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_in[7]),        //按键信号

        .shape          (shape[7])          //消抖信号
    );

    DeShake key_in8(                        // key8
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_in[8]),        //按键信号

        .shape          (shape[8])          //消抖信号
    );

    DeShake key_in9(                        // key9
        .drive_clock    (drive_clock),
        .rst            (rst),    
        .key            (key_in[9]),        //按键信号

        .shape          (shape[9])          //消抖信号
    );

endmodule
