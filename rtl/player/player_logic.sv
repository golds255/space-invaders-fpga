module player_logic
  import game_pkg::*;
#(
    parameter int MOVE_SPEED = 3
) (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic game_active,
    input logic pos_resetN,  // wire missile_resetN
    input logic key_left,
    input logic key_right,
    input logic collision,  // Collision of rockets with player
    output logic signed [10:0] topLeftX,
    output logic signed [10:0] topLeftY
);

  logic signed [10:0] x_pos;
  logic respawn_pulse, pos_resetN_d;

  assign topLeftX = x_pos;
  assign topLeftY = FIXED_Y[10:0];
  assign respawn_pulse = pos_resetN && !pos_resetN_d;  // Rising edge of missile_resetN

  always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
      pos_resetN_d <= 1'b1;
      x_pos        <= INITIAL_X[10:0];
    end else begin
      pos_resetN_d <= pos_resetN;

      if (respawn_pulse) begin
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
  end

endmodule
