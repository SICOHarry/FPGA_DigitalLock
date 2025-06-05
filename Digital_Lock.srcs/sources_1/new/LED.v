`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/04 16:40:36
// Design Name: 
// Module Name: LED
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

module LED(
    input clk,
    input drive_clock,  // 5MHz clock
    input rst,
    input [1:0] flag,   // LED control flag

    output reg [7:0] led
    );

    parameter       BLINK_CNT = 21'd312_500 - 1;  // 一秒闪烁4次
    parameter       FLOW_CNT = 21'd1_000_000 - 1;   // 流动效果计数

    reg [20:0]      counter; // 21-bit counter for blink timing
    reg [0:0]       flow_count; // 1-bit counter for flow effect


    always @(posedge drive_clock or negedge rst) begin
        if (!rst) begin
            led <= 8'b00000000; // Reset all LEDs to off
            counter <= 0;       // Reset counter
            flow_count <= 0;   // Reset flow count
        end else begin
            case (flag)
                2'b00: begin
                    led <= 8'b00000000;  // LED off
                    counter <= 0;       // Reset counter
                    flow_count <= 0;   // Reset flow count
                end
                2'b01: begin
                    led <= 8'b11111111;  // LED on
                    counter <= 0;       // Reset counter
                    flow_count <= 0;   // Reset flow count
                end
                2'b10: begin // LED blink
                    if (counter < BLINK_CNT) begin
                        counter <= counter + 1;
                    end else begin
                        led <= ~led; // Toggle LED state every cycles
                        counter <= 0;
                    end
                end 
                2'b11: begin // LED flow (not implemented, just an example)
                    if (flow_count == 0) begin
                        led <= 8'b00000001; // Start with the first LED on
                        flow_count <= 1;
                    end else begin
                        if (counter < FLOW_CNT) begin
                            counter <= counter + 1; // Increment counter for flow effect
                        end else begin
                            counter <= 0; // Reset counter after reaching the threshold
                            led <= {led[6:0], led[7]}; // Shift left for flow effect
                        end
                    end
                end
                default: begin
                    led <= 8'b00000000; // Default case, turn off LEDs
                    counter <= 0;       // Reset counter
                    flow_count <= 0;   // Reset flow count
                end
            endcase
        end
    end



endmodule

