`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/09/2026 04:35:07 PM
// Design Name: 
// Module Name: median_filter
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

module median_filter(
    input clk,
    input  [7:0] p00, p01, p02,
                 p10, p11, p12,
                 p20, p21, p22,
    output reg [7:0] result
);

    // Unpack all 9 pixels into individual registers
    reg [7:0] a0, a1, a2, a3, a4, a5, a6, a7, a8;
    reg [7:0] tmp;

    // Compare and swap macro (inline)
    task cas;
        inout [7:0] x;
        inout [7:0] y;
        reg   [7:0] t;
        begin
            if (x > y) begin
                t = x; x = y; y = t;
            end
        end
    endtask

    always @(posedge clk) begin

        // Step 1: load all 9 pixels
        a0 = p00; a1 = p01; a2 = p02;
        a3 = p10; a4 = p11; a5 = p12;
        a6 = p20; a7 = p21; a8 = p22;

        // Step 2: Bubble sort 9 elements (fully unrolled)
        // Pass 1
        cas(a0, a1); cas(a1, a2); cas(a2, a3);
        cas(a3, a4); cas(a4, a5); cas(a5, a6);
        cas(a6, a7); cas(a7, a8);

        // Pass 2
        cas(a0, a1); cas(a1, a2); cas(a2, a3);
        cas(a3, a4); cas(a4, a5); cas(a5, a6);
        cas(a6, a7);

        // Pass 3
        cas(a0, a1); cas(a1, a2); cas(a2, a3);
        cas(a3, a4); cas(a4, a5); cas(a5, a6);

        // Pass 4
        cas(a0, a1); cas(a1, a2); cas(a2, a3);
        cas(a3, a4); cas(a4, a5);

        // Pass 5
        cas(a0, a1); cas(a1, a2); cas(a2, a3);
        cas(a3, a4);

        // Pass 6
        cas(a0, a1); cas(a1, a2); cas(a2, a3);

        // Pass 7
        cas(a0, a1); cas(a1, a2);

        // Pass 8
        cas(a0, a1);

        // Step 3: median is the middle element
        result <= a4;
    end

endmodule