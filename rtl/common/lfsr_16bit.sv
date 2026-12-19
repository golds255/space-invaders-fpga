module lfsr_16bit #(
    parameter logic [15:0] SEED = 16'hACE1
) (
    input logic clk,
    input logic resetN,
    output logic [15:0] rand_out
);

  logic feedback;

  assign feedback = rand_out[15] ^ rand_out[13] ^ rand_out[12] ^ rand_out[10];

  always_ff @(posedge clk or negedge resetN) begin : rand_num_gen
    if (!resetN) rand_out <= SEED;
    else rand_out <= {rand_out[14:0], feedback};
  end

endmodule
