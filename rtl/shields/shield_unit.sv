module shield_unit #(
    parameter int MAX_HP_BITS = 2,
    parameter int X_SECTIONS_BITS = 2,
    parameter int Y_SECTIONS_BITS = 2,
    parameter int TILE_SIZE_BITS = 3
)(
 input logic clk,
 input logic resetN,
 //from shields logic
 input logic startOfFrame,
 input logic hit_shield,
 input logic load_shield,
 input logic [MAX_HP_BITS-1:0] load_hp,
 input logic [(1<<(X_SECTIONS_BITS + Y_SECTIONS_BITS))-1:0] shape_mask,
 input logic signed [10:0] load_x,
 input logic signed [10:0] load_y,
 //from bounding box
 input logic signed [10:0]  pixelX,
 input logic signed [10:0]  pixelY,
 //to shields draw
 output logic drawingRequest,
 output logic [7:0] RGBout
);

localparam int WIDTH_X = 1 << (X_SECTIONS_BITS + TILE_SIZE_BITS);
localparam int HEIGHT_Y = 1 << (Y_SECTIONS_BITS + TILE_SIZE_BITS);

logic signed [10:0]topLeftX, topLeftY;
logic [10:0] offsetX, offsetY;
logic in_bounds;
logic [MAX_HP_BITS-1:0] shield_hp, max_hp;
logic [X_SECTIONS_BITS-1:0] cur_col, hit_col;
logic [Y_SECTIONS_BITS-1:0] cur_row, hit_row;
logic hit_active;

shields_logic #(
    .MAX_HP_BITS(MAX_HP_BITS),
    .X_SECTIONS_BITS(X_SECTIONS_BITS),
    .Y_SECTIONS_BITS(Y_SECTIONS_BITS)
)u_logic(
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
    .MAX_HP_BITS(MAX_HP_BITS),
    .TILE_SIZE_BITS(TILE_SIZE_BITS),
    .X_SECTIONS_BITS(X_SECTIONS_BITS),
    .Y_SECTIONS_BITS(Y_SECTIONS_BITS)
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
