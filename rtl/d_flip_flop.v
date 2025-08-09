module d_flip_flop (
    input clock,
    input reset,
    input d,
    output reg q
);

// Synchronous process for D flip-flop
always @(posedge clock or posedge reset) begin
    if (reset)
        q <= 1'b0; // Reset output to 0
    else
        q <= d; // Update output with input D
end

endmodule

