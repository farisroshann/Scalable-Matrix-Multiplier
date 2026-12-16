`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.12.2026 00:08:25
// Design Name: 
// Module Name: mem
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


module mem#(ADDRESS_WIDTH = 8,
            WORD_WIDTH = 64,  // DATA
            DEPTH = 256,
            INIT_FILE = "")(
                input logic w_enable,
                input logic clk,
                input logic [ADDRESS_WIDTH - 1: 0] w_address,
                input logic [WORD_WIDTH - 1 : 0] w_data,
                input logic [ADDRESS_WIDTH - 1: 0] r_address,
                output logic [WORD_WIDTH - 1 : 0] r_data
    );

    logic [WORD_WIDTH -1 : 0] memory [DEPTH - 1 : 0];

    initial begin
        if (INIT_FILE != "") begin
            $readmemh(INIT_FILE, memory);
        end
    end

    always @(posedge clk ) begin
        if(w_enable) begin
            memory[w_address] <= w_data;
        end

        r_data <= memory[r_address];     
    end

endmodule
