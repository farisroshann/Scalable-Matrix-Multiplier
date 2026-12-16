module control_unit #(
    parameter  FLUSH_CYCLE =  6;
)(
    input wire clk,
    input wire rst,
    input wire start,

    input wire [7:0] base_pointer_a,
    input wire [7:0] base_pointer_b,
    input wire [7:0] base_pointer_c,
    
    input wire drain_done,
    input wire feeder_done,
    output reg feeder_start,


    output reg done,
    output reg acc_clear,
    output reg c_wr_en,
    output reg pe_en
);

    localparam [2:0]  S_IDLE = 3'b000,
                      S_FEED_GO = 3'b001,
                      S_FEED_WAIT = 3'b010,
                      S_FLUSH = 3'b011,
                      S_WRITE_C = 3'b100,
                      S_DONE = 3'b101;


    reg [2:0] state;
    reg [3:0] flush_cnt;

    always @(posedge clk ) begin
        if(rst) begin
            state <= S_IDLE;
            flush_cnt <= 4'd0;
            feeder_start <= 1'b0;
            pe_en <= 1'b0;
            done <= 1'b0;
            c_wr_en <= 1'b0;
            acc_clear <= 1'b1;
        end   
        else begin
            feeder_start <= 1'b0;
            c_wr_en      <= 1'b0;
            done         <= 1'b0;
            case(state)
                S_IDLE: begin
                    pe_en <= 1'b0;
                    acc_clear <= 1'b1;
                    flush_cnt <= 1'b0;
                    if(start) begin
                        state = S_FEED_GO;
                        pe_en <= 1'b1;
                    end
                end

                S_FEED_GO: begin
                    done <= 1'b0;
                    pe_en <= 1'b1;
                    feeder_start <= 1'b1;
                    state <= S_FEED_WAIT;
                end

                S_FEED_WAIT begin:
                    if(feeder_done) begin
                        state <= S_FLUSH;
                    end
                end
                S_WRITE_C: begin
                    c_wr_en <= 1'b1;
                    if(drain_done) state <= S_DONE;
                end

                S_DONE: begin
                    done <= 1'b1;
                    state <= idle;
                end
            endcase
        end     
    end
endmodule