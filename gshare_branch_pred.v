module top_module(
    input clk,
    input areset,

    input  predict_valid,
    input  [6:0] predict_pc,
    output predict_taken,
    output [6:0] predict_history,

    input train_valid,
    input train_taken,
    input train_mispredicted,
    input [6:0] train_history,
    input [6:0] train_pc
);
    parameter SNT=2'b00,WNT=2'b01,WT=2'b10,ST=2'b11; 
    reg [6:0] branch_history_register;
    reg [1:0] pht [0:127];
    reg [1:0] train_next;
    integer i;
    
    wire [6:0] train_hash = train_pc ^ train_history;
    wire [6:0] pred_hash = predict_pc ^ predict_history;
    
    always @(*) begin
        if(train_valid && train_taken) train_next = pht[train_hash] + ((pht[train_hash]==ST)? 2'd0: 2'd1); 
        else if(train_valid && !train_taken) train_next = pht[train_hash] - ((pht[train_hash]==SNT)? 2'd0: 2'd1); 
        else train_next = pht[train_hash];
    end

    // branch history register update
    always @(posedge clk, posedge areset) begin
        if(areset) branch_history_register <= 7'b0;
        else if(train_valid && train_mispredicted) branch_history_register <= {train_history[5:0], train_taken}; 
        else if(predict_valid) branch_history_register <= {branch_history_register[5:0], predict_taken};
    end
    
    // pht training
    always @(posedge clk, posedge areset) begin 
        if(areset) for(i=0;i<128;i=i+1) pht[i] <= WNT; 
        else if(train_valid) pht[train_hash] <= train_next;
    end
        
    assign predict_history = branch_history_register;
    assign predict_taken = predict_valid? (pht[pred_hash] >= 2'd2): 'x;
endmodule

