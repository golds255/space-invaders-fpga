module player_logic
  import game_pkg::*;
#(
    parameter int MOVE_SPEED = 3
) (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,  //short pulse every start of frame 30Hz 
    input logic game_active,
    input logic key_left,
    input logic key_right,
    input logic collision,  // Collision of rockets with player
    output logic signed [10:0] topLeftX,  // output the top left corner 
    output logic signed [10:0] topLeftY  // can be negative , if the object is partliy outside 
);

  // Boundry limits
  localparam int X_MIN     = BORDER_MARGIN;                        // Left margin
  localparam int X_MAX     = SCREEN_W - BORDER_MARGIN - PLAYER_W;  // Right margin

  // Starting position
  localparam int INITIAL_X = (SCREEN_W - PLAYER_W) / 2;
  localparam int FIXED_Y   = SCREEN_H - 40 - PLAYER_H;

  logic signed [10:0] x_pos;

  assign topLeftX = x_pos;
  assign topLeftY = FIXED_Y[10:0];

  always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
      x_pos <= INITIAL_X[10:0];
    end else if (game_active) begin
      if (startOfFrame) begin
        if (key_left && !key_right) begin
          if (x_pos > (X_MIN + MOVE_SPEED)) x_pos <= x_pos - MOVE_SPEED[10:0];
          else x_pos <= X_MIN[10:0];
        end else if (!key_left && key_right) begin
          if (x_pos < (X_MAX - MOVE_SPEED)) x_pos <= x_pos + MOVE_SPEED[10:0];
          else x_pos <= X_MAX[10:0];
        end
      end
    end
  end

endmodule
