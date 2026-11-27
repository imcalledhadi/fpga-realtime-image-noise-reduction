`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/09/2026 04:37:30 PM
// Design Name: 
// Module Name: top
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

module top(
    input  clk_100MHz, rst,
    input  uart_rx_pin,
    input  [1:0] sw,
    input  btn_start,
    output uart_tx_pin,
    output h_sync, v_sync,
    output [3:0] vga_r, vga_g, vga_b
);
    // Clock divider for 25MHz VGA clock (simple divide by 4)
    reg [1:0] clk_div; reg pixel_clk;
    always @(posedge clk_100MHz) begin
        clk_div <= clk_div + 1;
        if(clk_div == 1) pixel_clk <= ~pixel_clk;
    end

    // UART RX
    wire [7:0] rx_data; wire rx_valid;
    uart_rx rx_inst(.clk(clk_100MHz),.rst(rst),.rx(uart_rx_pin),
                    .data(rx_data),.valid(rx_valid));

    // Image BRAM (64x64 = 4096 bytes)
    reg [7:0] noisy_mem  [0:4095];
    reg [7:0] filtered_mem[0:4095];
    reg [7:0] clean_mem  [0:4095]; // preloaded with original image
    reg [11:0] wr_addr, rd_addr, out_addr;

    // Write received pixels to BRAM
    always @(posedge clk_100MHz)
        if(rx_valid && wr_addr < 4096) begin
            noisy_mem[wr_addr] <= rx_data;
            wr_addr <= wr_addr + 1;
        end

    // Line buffer
    wire [7:0] p00,p01,p02,p10,p11,p12,p20,p21,p22;
    wire win_valid;
    line_buffer lb(.clk(clk_100MHz),.rst(rst),
                   .pixel_in(noisy_mem[rd_addr]),
                   .pixel_valid(rx_valid),
                   .p00(p00),.p01(p01),.p02(p02),
                   .p10(p10),.p11(p11),.p12(p12),
                   .p20(p20),.p21(p21),.p22(p22),
                   .window_valid(win_valid));

    // Filter outputs
    wire [7:0] avg_out, med_out, gaus_out;
    avg_filter      af(.clk(clk_100MHz),.p00(p00),.p01(p01),.p02(p02),
                       .p10(p10),.p11(p11),.p12(p12),
                       .p20(p20),.p21(p21),.p22(p22),.result(avg_out));
    median_filter   mf(.clk(clk_100MHz),.p00(p00),.p01(p01),.p02(p02),
                       .p10(p10),.p11(p11),.p12(p12),
                       .p20(p20),.p21(p21),.p22(p22),.result(med_out));
    gaussian_filter gf(.clk(clk_100MHz),.p00(p00),.p01(p01),.p02(p02),
                       .p10(p10),.p11(p11),.p12(p12),
                       .p20(p20),.p21(p21),.p22(p22),.result(gaus_out));

    // Filter MUX based on switches
    reg [7:0] filter_out;
    always @(*) begin
        case(sw)
            2'b00: filter_out = avg_out;
            2'b01: filter_out = med_out;
            2'b10: filter_out = gaus_out;
            default: filter_out = avg_out;
        endcase
    end

    // Write filtered output
    always @(posedge clk_100MHz)
        if(win_valid) filtered_mem[out_addr] <= filter_out;

    // VGA controller
    wire [9:0] h_pos, v_pos; wire active;
    vga_controller vga(.pixel_clk(pixel_clk),.rst(rst),
                       .h_sync(h_sync),.v_sync(v_sync),
                       .h_pos(h_pos),.v_pos(v_pos),.active(active));

    // VGA pixel output - 3 images side by side
    reg [7:0] vga_pixel;
    wire [5:0] img_col = h_pos[8:3]; // scale to 64 cols
    wire [5:0] img_row = v_pos[8:3]; // scale to 64 rows
    wire [11:0] img_addr = img_row * 64 + img_col;

    always @(*) begin
        if(!active) vga_pixel = 0;
        else if(h_pos < 213)      vga_pixel = noisy_mem[img_addr];
        else if(h_pos < 427)      vga_pixel = filtered_mem[img_addr];
        else                      vga_pixel = clean_mem[img_addr];
    end

    // 8-bit gray to 4-bit VGA (top 4 bits)
    assign vga_r = active ? vga_pixel[7:4] : 4'b0;
    assign vga_g = active ? vga_pixel[7:4] : 4'b0;
    assign vga_b = active ? vga_pixel[7:4] : 4'b0;

    // UART TX (send filtered image back)
    wire tx_busy;
    uart_tx tx_inst(.clk(clk_100MHz),.rst(rst),
                    .data(filtered_mem[out_addr]),
                    .send(btn_start & ~tx_busy),
                    .tx(uart_tx_pin),.busy(tx_busy));
endmodule
