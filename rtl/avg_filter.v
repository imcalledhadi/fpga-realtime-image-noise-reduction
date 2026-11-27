`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/09/2026 04:34:24 PM
// Design Name: 
// Module Name: avg_filter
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
module avg_filter(
    input clk,
    input [7:0] p00,p01,p02,p10,p11,p12,p20,p21,p22,
    output reg [7:0] result
);
    wire [11:0] sum;
    assign sum = p00+p01+p02+p10+p11+p12+p20+p21+p22;
    always @(posedge clk)
        result <= sum[11:3] + (|sum[2:0] ? 1 : 0); // divide by 8 (shift) approx /9
endmodule