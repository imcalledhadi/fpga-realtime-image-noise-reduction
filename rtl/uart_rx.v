`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/09/2026 04:31:41 PM
// Design Name: 
// Module Name: uart_rx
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


module uart_rx #(parameter BAUD_DIV = 868)(
    input  clk, rst, rx,
    output reg [7:0] data,
    output reg valid
);
    localparam IDLE=0, START=1, DATA=2, STOP=3;
    reg [1:0] state;
    reg [9:0] baud_cnt;
    reg [2:0] bit_idx;
    reg [7:0] shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state<=IDLE; valid<=0; baud_cnt<=0; bit_idx<=0;
        end else begin
            valid <= 0;
            case(state)
                IDLE: if(!rx) begin state<=START; baud_cnt<=BAUD_DIV/2; end
                START: if(baud_cnt==0) begin
                    state<=DATA; baud_cnt<=BAUD_DIV; bit_idx<=0;
                end else baud_cnt<=baud_cnt-1;
                DATA: if(baud_cnt==0) begin
                    shift_reg<={rx, shift_reg[7:1]};
                    baud_cnt<=BAUD_DIV;
                    if(bit_idx==7) begin state<=STOP; end
                    else bit_idx<=bit_idx+1;
                end else baud_cnt<=baud_cnt-1;
                STOP: if(baud_cnt==0) begin
                    data<=shift_reg; valid<=1; state<=IDLE;
                end else baud_cnt<=baud_cnt-1;
            endcase
        end
    end
endmodule