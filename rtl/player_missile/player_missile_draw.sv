module player_missile_draw #(
    parameter logic [7:0] MISSILE_COLOR = 8'hFE
) (
    input logic clk,
    input logic resetN,
    input logic [10:0] offsetX,
    input logic [10:0] offsetY,
    input logic in_bounds,
    input logic active,
    output logic drawingRequest,
    output logic [7:0] RGBout
);

  localparam logic [7:0] TRANSPARENT = 8'hFF;

  logic valid_d;

  always_ff @(posedge clk or negedge resetN) begin : missile_draw
    if (!resetN) begin
      valid_d <= 1'b0;
      RGBout <= TRANSPARENT;
    end else begin
      valid_d <= in_bounds && active;
      RGBout <= valid_d ? MISSILE_COLOR : TRANSPARENT;
    end
  end

  assign drawingRequest = (RGBout != TRANSPARENT);

endmodule
