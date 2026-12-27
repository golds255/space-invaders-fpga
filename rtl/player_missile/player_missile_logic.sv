module player_missile_logic
  import game_pkg::*;
#(
    parameter int SPEED_Y   = 8,
    parameter int Y_MIN     = 24
) (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic missile_resetN,
    input logic game_active,
    input logic key_fire,
    input logic hit_missile,
    input logic signed [10:0] p_topLeftX,
    input logic signed [10:0] p_topLeftY,
    output logic active,
    output logic signed [10:0] topLeftX,
    output logic signed [10:0] topLeftY
);

  typedef enum logic {
    ST_IDLE,
    ST_ACTIVE
  } missile_sm_t;

  logic signed [10:0] spawn_x, spawn_y;
  assign spawn_x = p_topLeftX + ((PLAYER_W - PLAYER_MISSILE_W) / 2) - 1;
  assign spawn_y = p_topLeftY - PLAYER_MISSILE_H;

  missile_sm_t curr_state;
  logic key_fire_d, fire_pulse, reached_top;
  logic signed [10:0] x_pos, y_pos;

  always_ff @(posedge clk or negedge resetN) begin : missile_sm
    if (!resetN) begin
      x_pos <= 11'd0;
      y_pos <= 11'd0;
      key_fire_d <= 1'b0;
      curr_state <= ST_IDLE;
    end else if (!missile_resetN) begin
      key_fire_d <= 1'b0;
      curr_state <= ST_IDLE;
    end else if (game_active) begin
      key_fire_d <= key_fire;  // Fire detection (delayed)

      case (curr_state)
        ST_IDLE: begin
          if (fire_pulse) begin
            x_pos <= spawn_x;
            y_pos <= spawn_y;
            curr_state <= ST_ACTIVE;
          end
        end

        ST_ACTIVE: begin
          if (hit_missile) curr_state <= ST_IDLE;
          else if (startOfFrame) begin
            if (reached_top) curr_state <= ST_IDLE;
            else y_pos <= y_pos - SPEED_Y[10:0];
          end
        end

        default: curr_state <= ST_IDLE;
      endcase
    end
  end

  always_comb begin : missile_comb
    fire_pulse  = key_fire && !key_fire_d;
    reached_top = (y_pos <= (Y_MIN + SPEED_Y));
    active      = (curr_state == ST_ACTIVE);
    topLeftX    = x_pos;
    topLeftY    = y_pos;
  end

endmodule
