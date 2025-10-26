module top_module (
    input clk,
    input reset,   // Synchronous reset
    input s,
    input w,
    output z
);
    
    parameter A=2'd0,B=2'd1,C=2'd2,D=2'd3;
    reg [1:0] state, next_state;
    reg [1:0] count;
    reg flag;
    
    always @(*) begin
        case(state)
            A: next_state = s? B: A;
            B: next_state = C; 
            C: next_state = D; 
            D: next_state = B;  
            default: next_state = A;
        endcase
    end
    
    always @(posedge clk) begin
        if(reset) begin
            state <= A;
            count <= 2'd0;
            flag <= 1'b0;
        end
        else begin
            state <= next_state;
            if(state==A) begin
                flag <= 1'b0;
                count <= 2'd0;
            end
            else if(state == D) begin
                flag <= ((~w) && (count == 2'd2)) || ((w) && (count == 2'd1));
                count <= 2'd0;
            end
            else begin 
                flag <= 1'b0;
                count <= count + (w? 2'd1: 2'd0);
            end
        end
    end
    
    assign z = flag;

endmodule

