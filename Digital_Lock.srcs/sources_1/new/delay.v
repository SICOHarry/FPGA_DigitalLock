`timescale 1ns / 1ps

module delay (
    input                   clk,            // 时钟
    input                   reset,          // 异步复位
    input                   start,          // 启动延时
    input [31:0]            delay_cycles,   // 延时周期数（可配置）
    output reg              flag,           // 输出的 flag 信号
    output reg [4:0]        led_5s          // 5秒倒计时LED指示灯
);

reg [31:0]                  counter1;
reg [31:0]                  counter2;
parameter delay_cnt = 100_000_000; // 1秒延时计数器（假设时钟频率为100MHz）


always @(posedge clk or negedge reset) begin
    if (!reset) begin
        counter1 <= 0;
        counter2 <= 0;
        flag <= 0;
        led_5s <= 5'b11111; // 复位时清零LED指示灯
    end else if (start) begin                               // 启动延时
        counter2 <= 0;
        if (counter1 < (delay_cycles)/5) begin                   // 延时未完成
            counter1 <= counter1 + 1;     // 计数器递增
            led_5s <= 5'b11111;
            flag <= 1;                  // flag 置 1
        end else if (counter1 < (delay_cycles)/5*2) begin                   // 延时未完成
            counter1 <= counter1 + 1;     // 计数器递增
            led_5s <= 5'b01111;
            flag <= 1;                  // flag 置 1
        end else if (counter1 < (delay_cycles)/5*3) begin                   // 延时未完成
            counter1 <= counter1 + 1;     // 计数器递增
            led_5s <= 5'b00111;
            flag <= 1;                  // flag 置 1
        end else if (counter1 < (delay_cycles)/5*4) begin                   // 延时未完成
            counter1 <= counter1 + 1;     // 计数器递增
            led_5s <= 5'b00011;
            flag <= 1;                  // flag 置 1
        end else if (counter1 < (delay_cycles)) begin                   // 延时未完成
            counter1 <= counter1 + 1;     // 计数器递增
            led_5s <= 5'b00001;
            flag <= 1;                  // flag 置 1
        end else begin
            counter1 <= counter1;         // 计数器保持
            led_5s <= 5'b00000;
            flag <= 0;                  // flag 置 0
        end
    end else begin
        counter1 <= 0;                   // 停止时清零计数器
        flag <= 0;                      // 停止时清零 flag
        if (counter2 < (delay_cnt)/5) begin                   // 延时未完成
            counter2 <= counter2 + 1;     // 计数器递增
            led_5s <= 5'b00000;
        end else if (counter2 < (delay_cnt)/5*2) begin                   // 延时未完成
            counter2 <= counter2 + 1;     // 计数器递增
            led_5s <= 5'b00001;
        end else if (counter2 < (delay_cnt)/5*3) begin                   // 延时未完成
            counter2 <= counter2 + 1;     // 计数器递增
            led_5s <= 5'b00011;
        end else if (counter2 < (delay_cnt)/5*4) begin                   // 延时未完成
            counter2 <= counter2 + 1;     // 计数器递增
            led_5s <= 5'b00111;
        end else if (counter2 < (delay_cnt)) begin                   // 延时未完成
            counter2 <= counter2 + 1;     // 计数器递增
            led_5s <= 5'b01111;
        end else begin
            counter2 <= counter2;         // 计数器保持
            led_5s <= 5'b11111;
        end
    end
end

endmodule