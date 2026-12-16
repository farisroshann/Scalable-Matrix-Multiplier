`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.12.2026 16:19:42
// Design Name: 
// Module Name: feeder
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


module feeder(
        input clk,
        input start,
        input rst,
        
        input [63:0] read_data_a,
        input [63:0] read_data_b,

        input [7:0] base_pointer_a,
        input [7:0] base_pointer_b,
        output reg [7:0] address_a,
        output reg [7:0] address_b,
        output reg feeder_done,
        output reg drain_done,

        output reg [63:0] a_in, b_in
    );


 
  

    reg [4:0] cnt;
    reg busy;

    integer  i, k;

    reg [63:0] A_buf [0:3];
    reg [63:0] B_buf [0:3];

    // LOAD VALUES TO LOCAL CACHE
    always_comb begin : address_loader
        if (busy && cnt <= 5'd3) begin
            address_a = base_pointer_a + {3'd0, cnt};
            address_b = base_pointer_b + {3'd0, cnt};
        end else begin
            address_a = base_pointer_a;
            address_b = base_pointer_b;
        end     
    end

    always @(posedge clk ) begin
        if(rst) begin
            cnt <= 5'b0;
            feeder_done <= 1'b0;
            drain_done <= 1'b0;
            busy <= 1'b0;
            a_in <= 1'b0;
            b_in <= 1'b0;
        end
        else if(start && !busy) begin
            cnt <= 5'b0;
            busy <= 1'b1;
            feeder_done <= 1'b0;
            drain_done <= 1'b0;
        end
        else if(busy) begin
            if (cnt >= 5'd1 && cnt <= 5'd4) begin
                A_buf[cnt - 4'd1] <= read_data_a;
                B_buf[cnt - 4'd1] <= read_data_b;
            end

            a_in <= 64'b0;
            b_in <= 64'b0;
            
            if(cnt >= 5'd2 && cnt <= 5'd8) begin  // MAY CAUSE ISSUES
                for(i = 0; i < 4; i++) begin
                    k = $signed({1'b0, cnt}) - 2- i;
                    if(k >= 0 && k <= 3) begin 
                        a_in[16*i +: 16] <= A_buf[i][16*k +: 16];
                        b_in[16*i +: 16] <= B_buf[i][16*k +: 16];
                    end
                end

            end
            else begin
                a_in <= 64'd0;
                b_in <= 64'd0;
                feeder_done <= 1'b1;
            end  

            
            if(cnt == 4'd12) begin  
                drain_done <= 1'b1;
                busy <= 1'b0;
                cnt <= 5'b0;
            end 
            else cnt <= cnt + 1;
        end
    end 

endmodule
