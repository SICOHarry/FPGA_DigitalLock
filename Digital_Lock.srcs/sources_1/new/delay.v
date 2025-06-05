`timescale 1ns / 1ps

module delay (
    input clk,          // 时钟
    input reset,        // 异步复位
    input start,       // 启动延时
    input [31:0] delay_cycles, // 延时周期数（可配置）
    output reg flag         // 输出的 flag 信号
);

reg [31:0] counter;

always @(posedge clk or negedge reset) begin
    if (!reset) begin
        counter <= 0;
        flag <= 0;
    end else if (start) begin                               // 启动延时
        if (counter < delay_cycles) begin                   // 延时未完成
            counter <= counter + 1;     // 计数器递增
            flag <= 1;                  // flag 置 1
        end else begin
            counter <= counter;         // 计数器保持
            flag <= 0;                  // flag 置 0
        end
    end else begin
        counter <= 0;                   // 停止时清零计数器
        flag <= 0;                      // 停止时清零 flag
    end
end

endmodule