`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/02 15:07:15
// Design Name: 
// Module Name: DeShake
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


module DeShake(		
	input      clk,
	input      drive_clock,		  
	input      rst,    
	input      key,         //按键信号
	output reg shape        //消抖信号
);
	
//例化模块
//shake shake1(		
//	.clk   (clk  ),		  
//	.rst   (rst  ),    
//	.key   (key  ),      
//	.shape (shape)  
//);
 
	parameter delay = 1_000_000 - 1; //20ms计数，仿真建议50
	reg [19:0] t20ms;
	reg        key_reg;
	reg [ 1:0] cm   ;
 
	always@(posedge drive_clock or negedge rst) begin
		if(!rst)begin
			key_reg <= 0;
			shape <= 0;
			t20ms <= 0;
		end 
		else begin
			key_reg <= key; //按键信号延时一个时钟
			if (key != key_reg) begin
				t20ms <= 0;
			end else begin
				if (t20ms < delay) begin
					t20ms <= t20ms + 1;
				end else begin
					shape <= key; 		//消抖信号输出
					t20ms <= delay; 		//计数器清零
				end
			end
		end
	end

endmodule
