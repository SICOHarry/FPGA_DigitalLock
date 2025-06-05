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
    input [1:0] flag,   //0  : LED off
                        //1  : LED on
                        //2  : LED blink(false)
                        //3  : LED Flow(true)

    output reg [7:0] led
    );

    parameter       BLINK_CNT = 21'd312_500 - 1;  // 一秒闪烁4次
    parameter       FLOW_CNT = 21'd1_000_000 - 1;   // 流动效果计数

    reg [20:0]      counter; // 21-bit counter for blink timing
    reg [2:0]       blink_count; // Counts from 0 to 6 (3 on/off cycles)
    reg [5:0]       flow_count; // Counts from 0 to 4 (3 cycles)

    reg [1:0]       my_flag; // Internal flag for flow effect

    always @(posedge drive_clock or negedge rst) begin
        if (!rst) begin
            led <= 8'b00000000; // Reset all LEDs to off
            counter <= 0;       // Reset counter
            blink_count <= 0;  // Reset blink count
            flow_count <= 0;   // Reset flow count
        end else begin
            my_flag <= flag;                // Capture the flow effect flag
            case (my_flag)
                2'b00: led <= 8'b00000000;  // LED off
                2'b01: led <= 8'b11111111;  // LED on
                2'b10: begin // LED blink
                    if (blink_count < 6) begin
                        if (counter < BLINK_CNT) begin
                            counter <= counter + 1;
                        end else begin
                            led <= ~led; // Toggle LED state every 2 million clock cycles
                            counter <= 0;
                            blink_count <= blink_count + 1;
                        end
                    end else begin
                        led <= 8'b00000000; // Turn off LEDs after 3 on/off cycles
                        counter <= 0;       // Reset counter
                        blink_count <= 0;   // Reset blink count
                        my_flag <= 2'b00;   // After 6 toggles, turn off the LED
                    end
                end 
                2'b11: begin // LED flow (not implemented, just an example)
                    if (flow_count == 0) begin
                        led <= 8'b00000001; // Start with the first LED on
                        flow_count <= flow_count + 1; // Increment flow count
                    end else if (flow_count < 24) begin
                        if (counter < FLOW_CNT) begin
                            counter <= counter + 1; // Increment counter for flow effect
                        end else begin
                            counter <= 0; // Reset counter after reaching the threshold
                            led <= {led[6:0], led[7]}; // Shift left for flow effect
                            flow_count <= flow_count + 1; // Increment flow count
                        end
                    end else begin
                        led <= 8'b00000000; // Turn off LEDs after completing the flow effect
                        counter <= 0;       // Reset counter
                        flow_count <= 0;    // Reset flow count
                        my_flag <= 2'b00; // After flow effect, turn off the LED
                    end
                end
                default: begin
                    led <= 8'b00000000; // Default case, turn off LEDs
                    counter <= 0;       // Reset counter
                    blink_count <= 0;  // Reset blink count
                    flow_count <= 0;   // Reset flow count
                    my_flag <= 2'b00;   // Reset internal flag
                end
            endcase
        end
    end



endmodule

