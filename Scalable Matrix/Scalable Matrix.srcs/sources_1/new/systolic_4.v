`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.11.2026 18:58:12
// Design Name: 
// Module Name: systolic_4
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


module systolic_4(
    input clk, 
    input rst,
    input pe_en,
    input wire acc_clear,
    input wire flush_feed_done,
    input wire [7:0] base_pointer_c,
    output reg [7:0] address_c,
    input[63:0] a_in,
    input [63:0] b_in,
    output [127:0] row_out
    );

    wire [15:0] a_wire [0:3][0:4];
    wire [15:0] b_wire [0:4][0:3];


    wire [31:0] acc_w [0:3][0:3];


    genvar r , c;
    generate 
    for(r = 0; r < 4; r = r + 1) begin : a_split
        assign a_wire[r][0] = a_in[16*r +: 16];
    end

    for(c = 0; c < 4; c = c + 1) begin: b_split
        assign b_wire[0][c] = b_in[16*c +: 16];
    end

    for(r = 0; r < 4 ; r = r+ 1) begin: row_index
        for(c = 0; c < 4 ; c = c + 1) begin: coloumn_index
                pe_f16 u_pe (
                    .clk(clk),
                    .rst(rst),
                    .pe_en(pe_en),
                    .flush_feed_done(flush_feed_done),
                    .a_in(a_wire[r][c]),
                    .b_in(b_wire[r][c]),    
                    .c_in((r == 1'b0) ? 32'd0 :  acc_w[r-1][c]),
                    .a_out(a_wire[r][c+1]), 
                    .b_out(b_wire[r+1][c]), 
                    .accumulator(acc_w[r][c]),
                    .acc_clear(acc_clear)
                );
                
        end
    end

    reg [1:0] count;

    always @(posedge clk) begin
        if(rst) begin
            count <= 0;
            address_c <= 0;
        end
        else if(flush_feed_done) begin
            address_c <= base_pointer_c + {6'b0, count};
            count <= count + 2'd1;
        end else begin
            count <= 2'd0;
            address_c <= 8'd0;
        end
    end

    for(c = 0; c < 4; c = c + 1) begin
        assign row_out[32*c +: 32] = acc_w[3][c];
    end
    endgenerate

endmodule
