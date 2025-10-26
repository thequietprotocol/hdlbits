module top_module(
    input clk,
    input reset,    // Synchronous reset
    input in,
    output disc,
    output flag,
    output err);
    
    parameter idle=4'd9,b0=4'd0,b1=4'd1,b2=4'd2,b3=4'd3,b4=4'd4,b5=4'd5,discr=4'd6,flagged=4'd7,error=4'd8;
    reg [3:0] state, next_state;
    
    always @(*) begin
        case(state)
            idle: next_state = in? b0: idle;
            b0: next_state = in? b1: idle;
            b1: next_state = in? b2: idle;
            b2: next_state = in? b3: idle;
            b3: next_state = in? b4: idle;
            b4: next_state = in? b5: discr;
            b5: next_state = in? error: flagged;
            discr: next_state = in? b0: idle;
            flagged: next_state = in? b0: idle;
            error: next_state = in? error: idle;
        endcase
    end
    
    always @(posedge clk) begin
        if(reset) state <= idle;
        else state <= next_state;
    end
    
    assign disc = (state==discr);
    assign flag = (state==flagged);
    assign err = (state==error);

endmodule

