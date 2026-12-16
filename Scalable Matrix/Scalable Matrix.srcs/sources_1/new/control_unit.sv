module control_unit #(
    parameter  FLUSH_CYCLE =  6
)(
    input wire clk,
    input wire rst,
    input wire start,
    input wire clear,
    input wire accumalate,

    input wire [7:0] base_pointer_a,
    input wire [7:0] base_pointer_b,
    input wire [7:0] base_pointer_c,  // ?????
    
    input wire drain_done,
    input wire feed_flush_done,
    
    output reg feeder_start,


    output reg done,
    output reg acc_clear,
    output reg w_enable,
    output reg pe_en
);

    localparam [2:0]  S_IDLE = 3'b000,
                      S_FEED_GO = 3'b001,
                      S_FEED_WAIT = 3'b010,
                      S_WRITE_C = 3'b011,
                      S_DONE = 3'b100;


    reg [2:0] state;

    always @(posedge clk ) begin
        if(rst) begin
            state <= S_IDLE;
            feeder_start <= 1'b0;
            pe_en <= 1'b0;
            done <= 1'b0;
            w_enable <= 1'b0;
            acc_clear <= 1'b1;
        end   
        else begin
            feeder_start <= 1'b0;
            w_enable      <= 1'b0;
            done         <= 1'b0;

            case(state)
                S_IDLE: begin
                    pe_en <= 1'b0;
                    if (clear) acc_clear <= 1'b1;
                    if(start) begin
                        acc_clear <= 1'b0;
                        state <= S_FEED_GO;
                        pe_en <= 1'b1;
                    end
                end

                S_FEED_GO: begin
                    done <= 1'b0;
                    pe_en <= 1'b1;
                    feeder_start <= 1'b1;
                    state <= S_FEED_WAIT;
                end

                S_FEED_WAIT: begin
                    if (feed_flush_done) begin
                        pe_en <= 1'b0;
                        if (accumalate)
                            state <= S_DONE;
                        else
                            state <= S_WRITE_C;
                    end
                end

                S_WRITE_C: begin
                    if (drain_done) begin
                        w_enable <= 1'b0;
                        state    <= S_DONE;
                    end else begin
                        w_enable <= 1'b1;
                    end
                end

                S_DONE: begin
                    done <= 1'b1;
                    state <= S_IDLE;
                end
            endcase
        end     
    end
endmodule