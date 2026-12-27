module aliens_missile_block #(
    parameter int NUM_MISSILES = 8,
    parameter logic [15:0] LFSR_SEED = 16'hACE1
) (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic game_active,
    input logic missile_resetN,
    input logic [7:0] fire_cooldown,
    input logic signed [10:0] pixelX,
    input logic signed [10:0] pixelY,
    input logic all_dead,
    input logic signed [10:0] a_topLeftX,
    input logic signed [10:0] a_topLeftY,
    input logic hit_missile,
    input logic shoot_alive,
    input logic [1:0] shoot_type,
    output logic [2:0] shoot_row,
    output logic [3:0] shoot_col,
    output logic drawingRequest,
    output logic [7:0] RGBout
);

  import game_pkg::*;

  localparam int SLOT_W = $clog2(NUM_MISSILES);

  logic [15:0] rand_val;
  missile_t [NUM_MISSILES-1:0] missiles;
  logic [SLOT_W-1:0] hit_slot;

  lfsr_16bit #(
      .SEED(LFSR_SEED)
  ) u_lfsr (
      .clk     (clk),
      .resetN  (resetN),
      .rand_out(rand_val)
  );

  aliens_missile_logic #(
      .NUM_MISSILES(NUM_MISSILES)
  ) u_logic (
      .clk          (clk),
      .resetN       (resetN),
      .startOfFrame (startOfFrame),
      .game_active  (game_active),
      .missile_resetN (missile_resetN),
      .all_dead     (all_dead),
      .fire_cooldown(fire_cooldown),
      .rand_in      (rand_val),
      .a_topLeftX   (a_topLeftX),
      .a_topLeftY   (a_topLeftY),
      .hit_missile  (hit_missile),
      .shoot_alive  (shoot_alive),
      .shoot_type   (shoot_type),
      .hit_slot     (hit_slot),
      .missiles     (missiles),
      .shoot_row    (shoot_row),
      .shoot_col    (shoot_col)
  );

  aliens_missile_draw #(
      .NUM_MISSILES(NUM_MISSILES)
  ) u_draw (
      .clk           (clk),
      .resetN        (resetN),
      .startOfFrame  (startOfFrame),
      .pixelX        (pixelX),
      .pixelY        (pixelY),
      .missiles      (missiles),
      .hit_slot      (hit_slot),
      .drawingRequest(drawingRequest),
      .RGBout        (RGBout)
  );

endmodule
