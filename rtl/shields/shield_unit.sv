module shield_unit
  import game_pkg::*;
#(
    parameter int TILE_SIZE_BITS = 4  // >= 3; 3 = 8x8 px tiles, 4 = 16x16 px tiles (2x scale)
)(
 input logic clk,
 input logic resetN,
 //from shields_block
 input logic startOfFrame,
 input logic hit_shield,
 input logic load_shield,
 input logic [SHIELD_MAX_HP_BITS-1:0] load_hp,
 input logic [SHIELD_MASK_SIZE-1:0] shape_mask,
 input logic signed [10:0] load_x,
 input logic signed [10:0] load_y,
 //from VGA
 input logic signed [10:0]  pixelX,
 input logic signed [10:0]  pixelY,
 //to shields_block
 output logic drawingRequest,
 output logic [7:0] RGBout
);

localparam int WIDTH_X = 1 << (SHIELD_X_SECTIONS_BITS + TILE_SIZE_BITS);
localparam int HEIGHT_Y = 1 << (SHIELD_Y_SECTIONS_BITS + TILE_SIZE_BITS);

logic signed [10:0]topLeftX, topLeftY;
logic [10:0] offsetX, offsetY;
logic in_bounds;
logic [SHIELD_MAX_HP_BITS-1:0] shield_hp, max_hp;
logic [SHIELD_X_SECTIONS_BITS-1:0] cur_col, hit_col;
logic [SHIELD_Y_SECTIONS_BITS-1:0] cur_row, hit_row;
logic hit_active;

shields_logic u_logic(
    .clk(clk),
    .resetN(resetN),
    .startOfFrame(startOfFrame),
    .hit_shield(hit_shield), .hit_active(hit_active),
    .cur_col(cur_col), .cur_row(cur_row),
    .hit_col(hit_col), .hit_row(hit_row),
    .load_shield(load_shield),
    .load_x(load_x), .load_y(load_y),
    .load_hp(load_hp),
    .shape_mask(shape_mask),
    .shield_hp(shield_hp), .max_hp(max_hp),
    .topLeftX(topLeftX), .topLeftY(topLeftY)
);

shields_draw #(
    .TILE_SIZE_BITS(TILE_SIZE_BITS)
)u_draw(
    .clk(clk),
    .resetN(resetN),
    .offsetX(offsetX), .offsetY(offsetY),
    .in_bounds(in_bounds),
    .shield_hp(shield_hp),
    .max_hp(max_hp),
    .cur_col(cur_col), .cur_row(cur_row),
    .hit_col(hit_col), .hit_row(hit_row),
    .hit_active(hit_active),
    .drawingRequest(drawingRequest),
    .RGBout(RGBout)
);

bounding_box #(
    .OBJECT_WIDTH_X(WIDTH_X),
    .OBJECT_HEIGHT_Y(HEIGHT_Y)
) u_box (
    .clk(clk),
    .resetN(resetN),
    .pixelX(pixelX), .pixelY(pixelY),
    .topLeftX(topLeftX), .topLeftY(topLeftY),
    .offsetX(offsetX), .offsetY(offsetY),
    .drawingRequest(in_bounds),
    .RGBout()
);

endmodule
