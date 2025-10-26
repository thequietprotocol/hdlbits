module top_module(
    input clk,
    input in,
    input reset,    // Synchronous reset
    output [7:0] out_byte,
    output done
); //

    // Modify FSM and datapath from Fsm_serialdata
    parameter idle=4'd0, start=4'd1, b0=4'd2, b1=4'd3, b2=4'd4, b3=4'd5, b4=4'd6, b5=4'd7, b6=4'd8, b7=4'd9, p=4'd10,stop=4'd11, error=4'd12;
    reg [3:0] state, next_state; 
    reg [8:0] data; // with parity
    
    wire data_state = (state==b0|state==b1|state==b2|state==b3|state==b4|state==b5|state==b6|state==b7|state==start);
    
    always @(*) begin
        case(state)
            idle: next_state = in? idle : start;
            start: next_state = b0;
            b0: next_state = b1;
            b1: next_state = b2;
            b2: next_state = b3;
            b3: next_state = b4;
            b4: next_state = b5;
            b5: next_state = b6;
            b6: next_state = b7;
            b7: next_state = (in ^ odd)? p: error;  //current 'in' bit is parity bit, preceding bits odd means even parity -> error
            p: next_state = in? stop: error;
            stop: next_state = in? idle: start;
            error: next_state = in? idle: error;
        endcase
    end
    
    always @(posedge clk) begin
        if(reset) state <= idle;
        else begin 
            state <= next_state;
            if(data_state) data <= {in, data[8:1]};
        end
    end
    
    assign done = (state == stop);
    
    // New: Datapath to latch input bits.
    assign out_byte = done? data[7:0]: 'x;

    // New: Add parity checking.
    wire odd; // = (^data) - to check without the parity module
    wire rst = !data_state;
    parity p1(.clk(clk), .reset(rst), .in(in), .odd(odd));

endmodule

