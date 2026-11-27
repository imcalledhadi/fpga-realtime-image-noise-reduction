`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/09/2026 04:36:38 PM
// Design Name: 
// Module Name: vga_controller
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


module vga_controller(
    input  pixel_clk, rst,
    output reg h_sync, v_sync,
    output reg [9:0] h_pos, v_pos,
    output reg active
);
    // 640x480 @ 60Hz timing
    localparam H_ACTIVE=640, H_FP=16, H_SYNC=96, H_BP=48, H_TOTAL=800;
    localparam V_ACTIVE=480, V_FP=10, V_SYNC=2,  V_BP=33, V_TOTAL=525;

    always @(posedge pixel_clk or posedge rst) begin
        if(rst) begin h_pos<=0; v_pos<=0; end
        else begin
            if(h_pos == H_TOTAL-1) begin
                h_pos <= 0;
                if(v_pos == V_TOTAL-1) v_pos <= 0;
                else v_pos <= v_pos + 1;
            end else h_pos <= h_pos + 1;
        end
    end

    always @(*) begin
        h_sync = ~(h_pos >= H_ACTIVE+H_FP && h_pos < H_ACTIVE+H_FP+H_SYNC);
        v_sync = ~(v_pos >= V_ACTIVE+V_FP && v_pos < V_ACTIVE+V_FP+V_SYNC);
        active  = (h_pos < H_ACTIVE) && (v_pos < V_ACTIVE);
    end
endmodule
