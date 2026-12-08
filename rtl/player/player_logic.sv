module player_logic #(
    parameter int OBJECT_WIDTH = 16,
    parameter int OBJECT_HEIGHT = 8,
    parameter int BORDER_MARGIN = 32,
    parameter int MOVE_SPEED = 3
) (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,  //short pulse every start of frame 30Hz 
    input logic key_left,
    input logic key_right,
    input logic collision,  // Collision of rockets with player
    output logic signed [10:0] topLeftX,  // output the top left corner 
    output logic signed [10:0] topLeftY  // can be negative , if the object is partliy outside 
);

  localparam int SCREEN_WIDTH  = 640;
  localparam int SCREEN_HEIGHT = 480;

  // Boundry limits
  localparam int X_MIN         = BORDER_MARGIN;                                // Left margin
  localparam int X_MAX         = SCREEN_WIDTH - BORDER_MARGIN - OBJECT_WIDTH;  // Right margin

  // Starting position
  localparam int INITIAL_X     = (SCREEN_WIDTH - OBJECT_WIDTH) / 2;
  localparam int FIXED_Y       = SCREEN_HEIGHT - 40 - OBJECT_HEIGHT;

  logic signed [10:0] x_pos;

  assign topLeftX = x_pos;
  assign topLeftY = FIXED_Y[10:0];

  always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
      x_pos <= INITIAL_X[10:0];
    end else if (startOfFrame) begin
      if (key_left && !key_right) begin
        if (x_pos > (X_MIN + MOVE_SPEED)) x_pos <= x_pos - MOVE_SPEED[10:0];
        else x_pos <= X_MIN[10:0];
      end else if (!key_left && key_right) begin
        if (x_pos < (X_MAX - MOVE_SPEED)) x_pos <= x_pos + MOVE_SPEED[10:0];
        else x_pos <= X_MAX[10:0];
      end
    end
  end

endmodule
