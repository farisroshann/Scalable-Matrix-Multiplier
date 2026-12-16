`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.12.2026 00:21:18
// Design Name: 
// Module Name: topmodule_v1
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


module topmodule_v1
    #(ADDRESS_WIDTH  = 8,
      DEPTH = 256,
      MATRIX_A = "",
      MATRIX_B = "")
    (
        input logic clk,
        input logic rst,
        input logic start,  // i mean overall start button for this hardware

        input logic [ADDRESS_WIDTH - 1 : 0] base_pointer_a,
        input logic [ADDRESS_WIDTH - 1 : 0] base_pointer_b,
        input logic [ADDRESS_WIDTH - 1 : 0] base_pointer_c,

        output logic done // GOTTA FIX THIS SIGNAL FOR whole array and single systolic

    );


    logic pe_en, flush_feed_done, drain_done, acc_clear, w_enable, feeder_start, clear, accumulate;

    logic [63:0] a_in, b_in, feeder_a_in, feeder_b_in;
    logic [127:0] row_out;



    logic [ADDRESS_WIDTH - 1 : 0]  w_address_c, r_address_a, r_address_b ;

    systolic_4 systolic_array(.clk(clk), .rst(rst), 
                                .pe_en(pe_en),
                                .acc_clear(acc_clear),
                                .flush_feed_done(flush_feed_done),
                                .base_pointer_c(base_pointer_c),
                                .address_c(w_address_c),
                                .a_in(a_in), 
                                .b_in(b_in),
                                .row_out(row_out));

    control_unit maincontrol_unit(.clk(clk),
                                    .start(start),
                                    .rst(rst),
                                    .base_pointer_a(base_pointer_a),
                                    .base_pointer_b(base_pointer_b),
                                    .base_pointer_c(base_pointer_c),
                                    .feed_flush_done(feed_flush_done),
                                    .drain_done(drain_done),
                                    .feeder_start(feeder_start),
                                    .done(done),
                                    .acc_clear(acc_clear),
                                    .w_enable(w_enable),
                                    .pe_en(pe_en),
                                    .clear(clear),
                                    .accumulate(accumulate));

    feeder feeder(.clk(clk),
                            .rst(rst),
                            .feeder_start(feeder_start),
                            .read_data_a(feeder_a_in),
                            .read_data_b(feeder_b_in),
                            .base_pointer_a(base_pointer_a),
                            .base_pointer_b(base_pointer_b),
                            .address_a(r_address_a),
                            .address_b(r_address_b),
                            .feed_flush_done(feed_flush_done),
                            .drain_done(drain_done),
                            .a_in(a_in),
                            .b_in(b_in));


    
    mem #(.ADDRESS_WIDTH(ADDRESS_WIDTH),
          .WORD_WIDTH(64),
          .DEPTH(DEPTH),
          .INIT_FILE(MATRIX_A)
    ) memory_a(
        .w_enable(),
        .clk(clk),
        .w_address(),
        .w_data(),
        .r_address(r_address_a),
        .r_data(feeder_a_in));


    mem #(.ADDRESS_WIDTH(ADDRESS_WIDTH),
          .WORD_WIDTH(64),
          .DEPTH(DEPTH),
          .INIT_FILE(MATRIX_B)
    ) memory_b(
        .w_enable(),
        .clk(clk),
        .w_address(),
        .w_data(),
        .r_address(r_address_b),
        .r_data(feeder_b_in));


    mem #(
        .ADDRESS_WIDTH (ADDRESS_WIDTH),
        .WORD_WIDTH    (128),
        .DEPTH         (DEPTH),
        .INIT_FILE     ("")
    ) memory_c (
        .clk       (clk),
        .w_enable  (w_enable & feed_flush_done),
        .w_address (w_address_c),
        .w_data    (row_out),
        .r_address (),
        .r_data    ()
    );

endmodule
