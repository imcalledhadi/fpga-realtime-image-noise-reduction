`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/09/2026 04:33:39 PM
// Design Name: 
// Module Name: line_buffer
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


module line_buffer #(parameter IMG_W = 64)(
    input clk, rst,
    input [7:0] pixel_in,
    input pixel_valid,
    output reg [7:0] p00,p01,p02,
                     p10,p11,p12,
                     p20,p21,p22,
    output reg window_valid
);
    reg [7:0] row0 [0:IMG_W-1];
    reg [7:0] row1 [0:IMG_W-1];
    reg [7:0] row2 [0:IMG_W-1];
    reg [7:0] col_cnt;
    reg [1:0] row_fill;

    integer i;
    initial for(i=0;i<IMG_W;i=i+1) begin
        row0[i]=0; row1[i]=0; row2[i]=0;
    end

    always @(posedge clk or posedge rst) begin
        if(rst) begin col_cnt<=0; row_fill<=0; window_valid<=0; end
        else if(pixel_valid) begin
            // Shift rows down, insert new pixel into row2
            row0[col_cnt] <= row1[col_cnt];
            row1[col_cnt] <= row2[col_cnt];
            row2[col_cnt] <= pixel_in;

            // Output 3x3 window centered at col_cnt
            if(col_cnt >= 1 && col_cnt < IMG_W-1 && row_fill >= 2) begin
                p00<=row0[col_cnt-1]; p01<=row0[col_cnt]; p02<=row0[col_cnt+1];
                p10<=row1[col_cnt-1]; p11<=row1[col_cnt]; p12<=row1[col_cnt+1];
                p20<=row2[col_cnt-1]; p21<=row2[col_cnt]; p22<=row2[col_cnt+1];
                window_valid <= 1;
            end else window_valid <= 0;

            if(col_cnt == IMG_W-1) begin
                col_cnt <= 0;
                if(row_fill < 2) row_fill <= row_fill + 1;
            end else col_cnt <= col_cnt + 1;
        end else window_valid <= 0;
    end
endmodule