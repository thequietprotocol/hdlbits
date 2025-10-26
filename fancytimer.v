module top_module(
  input clk,
  input reset, 
  input data,
  output counting,
  output done,
  input ack,
  output [3:0] count
);

reg [3:0] state, next_state;
parameter A=4'd0, B=4'd1, C=4'd2, D=4'd3, E=4'd4, F=4'd5, G=4'd6, H=4'd7, I=4'd8, J=4'd9;

always @(*) begin
  case(state)
    A: next_state = data? B: A;
    B: next_state = data? C: A;
    C: next_state = data? C: D;
    D: next_state = data? E: A;
    E: next_state = F;
    F: next_state = G;
    G: next_state = H;
    H: next_state = I;
    I: next_state = done_counting? J: I;
    J: next_state = ack? A: J;
  endcase
end

always @(posedge clk) begin
  if(reset) state <= A;
  else state <= next_state;
end

reg [3:0] delay;
reg [9:0] counter;
assign count = delay;
wire shift_ena = (state==E) || (state==F) || (state==G) || (state==H);
wire count_flag = (counter==10'd999);

always @(posedge clk) begin
    if(shift_ena) delay <= {delay[2:0], data};
  else if(counting && count_flag) delay <= delay - 4'd1;
end

always @(posedge clk) begin
  if(reset || !counting) counter <= 10'd0;
  else if(counter == 10'd999) counter <= 10'd0;
  else counter <= counter + 10'd1; 
end

assign counting = (state==I);
wire done_counting = counting && (delay == 4'd0) && count_flag;
assign done = (state==J);

endmodule