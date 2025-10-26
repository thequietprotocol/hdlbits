module top_module (
    input clk,
    input areset,
    input x,
    output z
); 
    parameter s0=2'd0, s1=2'd1, s2=2'd2;
    reg [1:0] state, next_state;
    
    always @(*) begin
        case(state)
            s0: next_state = x? s1: s0;
            s1: next_state = x? s2: s1;
            s2: next_state = x? s2: s1;
        endcase
    end
    
    always @(posedge clk, posedge areset) begin
        if(areset) state <= s0;
        else state <= next_state;
    end
    
    assign z = (state==s1);

endmodule

