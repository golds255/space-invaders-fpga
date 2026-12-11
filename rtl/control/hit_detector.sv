module hit_detector (
    input  logic clk,
    input  logic resetN,
    input  logic startOfFrame,
    input  logic playerDR,
    input  logic p_missileDR,
    input  logic aliensDR,
    input  logic a_missileDR,
    output logic hit_player,
    output logic hit_p_missile,
    output logic hit_alien,
    output logic hit_a_missile
);

  localparam int NUM_COLLISIONS = 3;

  logic [NUM_COLLISIONS-1:0] raw_hits;
  logic [NUM_COLLISIONS-1:0] hit_flags;
  logic [NUM_COLLISIONS-1:0] hit_pulses;

  always_comb begin : collision_detect
    raw_hits[0] = aliensDR && p_missileDR;
    raw_hits[1] = playerDR && a_missileDR;
    raw_hits[2] = p_missileDR && a_missileDR;
  end

  always_ff @(posedge clk or negedge resetN) begin : hit_latch
    if (!resetN) begin
      hit_flags  <= '0;
      hit_pulses <= '0;
    end else if (startOfFrame) begin
      hit_flags  <= '0;
      hit_pulses <= '0;
    end else begin
      hit_pulses <= raw_hits & ~hit_flags;  // 1-cycle pulse only on first hit per pair
      hit_flags  <= hit_flags | raw_hits;  // latch each pair's bit independently
    end
  end

  assign hit_alien     = hit_pulses[0];
  assign hit_player    = hit_pulses[1];
  assign hit_p_missile = hit_pulses[0] | hit_pulses[2];
  assign hit_a_missile = hit_pulses[1] | hit_pulses[2];

endmodule
