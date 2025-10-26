module top_module (
    input clk,
    input areset,
    input x,
    output z
); 
    parameter s0 = 1'b0, s1 = 1'b1;
    reg state, next_state;
    
    assign next_state = (state==s1)? s1: (x? s1: s0);
    
    always @(posedge clk, posedge areset) begin
        if(areset) state <= s0;
        else state <= next_state;
    end
    
    assign z = (state==s0 && x) || (state==s1 && !x);

endmodule

