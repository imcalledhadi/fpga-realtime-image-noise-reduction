`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/09/2026 04:32:59 PM
// Design Name: 
// Module Name: uart_tx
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


module uart_tx #(parameter BAUD_DIV = 868)(
    input  clk, rst,
    input  [7:0] data,
    input  send,
    output reg tx,
    output reg busy
);
    localparam IDLE=0, START=1, DATA=2, STOP=3;
    reg [1:0] state;
    reg [9:0] baud_cnt;
    reg [2:0] bit_idx;
    reg [7:0] shift_reg;

    always @(posedge clk or posedge rst) begin
        if(rst) begin state<=IDLE; tx<=1; busy<=0; end
        else begin
            case(state)
                IDLE: begin tx<=1; busy<=0;
                    if(send) begin shift_reg<=data; state<=START;
                        baud_cnt<=BAUD_DIV; busy<=1; end end
                START: begin tx<=0;
                    if(baud_cnt==0) begin state<=DATA; baud_cnt<=BAUD_DIV;
                        bit_idx<=0; end
                    else baud_cnt<=baud_cnt-1; end
                DATA: begin tx<=shift_reg[0];
                    if(baud_cnt==0) begin
                        shift_reg<=shift_reg>>1; baud_cnt<=BAUD_DIV;
                        if(bit_idx==7) state<=STOP;
                        else bit_idx<=bit_idx+1;
                    end else baud_cnt<=baud_cnt-1; end
                STOP: begin tx<=1;
                    if(baud_cnt==0) begin state<=IDLE; busy<=0; end
                    else baud_cnt<=baud_cnt-1; end
            endcase
        end
    end
endmodule