`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/09/2026 04:36:03 PM
// Design Name: 
// Module Name: gaussian_filter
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


module gaussian_filter(
    input clk,
    input [7:0] p00,p01,p02,p10,p11,p12,p20,p21,p22,
    output reg [7:0] result
);
    // Kernel: [1 2 1 / 2 4 2 / 1 2 1] * 1/16
    wire [11:0] weighted;
    assign weighted = p00 + (p01<<1) + p02 +
                      (p10<<1) + (p11<<2) + (p12<<1) +
                      p20 + (p21<<1) + p22;
    always @(posedge clk)
        result <= weighted >> 4;  // divide by 16
endmodule
