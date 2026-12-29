module shields_draw
  import game_pkg::*;
#(
    parameter int TILE_SIZE_BITS = 4  // >= 3; 3 = 8x8 px tiles, 4 = 16x16 px tiles (2x scale)
)(
    input logic clk,
    input logic resetN,
    //from bounding box
    input logic [10:0] offsetX,
    input logic [10:0] offsetY,
    input logic in_bounds,
    //from shields logic
    input logic [SHIELD_MAX_HP_BITS-1:0] shield_hp,
    input logic [SHIELD_MAX_HP_BITS-1:0] max_hp,
    //to shields logic
    output logic [SHIELD_X_SECTIONS_BITS-1:0] cur_col,
    output logic [SHIELD_Y_SECTIONS_BITS-1:0] cur_row,
    output logic [SHIELD_X_SECTIONS_BITS-1:0] hit_col,
    output logic [SHIELD_Y_SECTIONS_BITS-1:0] hit_row,
    output logic hit_active,
    //to video
    output logic drawingRequest,
    output logic [7:0] RGBout
);

logic [5:0] rom_addr;
logic [7:0] rom_px;
logic [7:0] shield_7_px, shield_6_px, shield_5_px, shield_4_px, shield_3_px, shield_2_px, shield_1_px;
logic valid_d;
logic [SHIELD_Y_SECTIONS_BITS-1:0] row_d1;
logic [SHIELD_X_SECTIONS_BITS-1:0] col_d1;
logic [SHIELD_Y_SECTIONS_BITS-1:0] row_d2;
logic [SHIELD_X_SECTIONS_BITS-1:0] col_d2;
logic [SHIELD_MAX_HP_BITS-1:0] hp_d;
logic [SHIELD_MAX_HP_BITS+2:0] hp7, max6, max5, max4, max3, max2, max1;

assign cur_col = offsetX[TILE_SIZE_BITS +: SHIELD_X_SECTIONS_BITS];
assign cur_row = offsetY[TILE_SIZE_BITS +: SHIELD_Y_SECTIONS_BITS];
assign rom_addr = {offsetY[TILE_SIZE_BITS-1 -: 3], offsetX[TILE_SIZE_BITS-1 -: 3]};

sprite_rom #(
    .ADDR_WIDTH(6),
    .NUMWORDS(64),
    .MIF_FILE("rtl/shields/shield_7.mif")
) u_shield_7 (
    .clk(clk),
    .address(rom_addr),
    .q(shield_7_px)
);

sprite_rom #(
    .ADDR_WIDTH(6),
    .NUMWORDS(64),
    .MIF_FILE("rtl/shields/shield_6.mif")
) u_shield_6 (
    .clk(clk),
    .address(rom_addr),
    .q(shield_6_px)
);

sprite_rom #(
    .ADDR_WIDTH(6),
    .NUMWORDS(64),
    .MIF_FILE("rtl/shields/shield_5.mif")
) u_shield_5 (
    .clk(clk),
    .address(rom_addr),
    .q(shield_5_px)
);

sprite_rom #(
    .ADDR_WIDTH(6),
    .NUMWORDS(64),
    .MIF_FILE("rtl/shields/shield_4.mif")
) u_shield_4 (
    .clk(clk),
    .address(rom_addr),
    .q(shield_4_px)
);

sprite_rom #(
    .ADDR_WIDTH(6),
    .NUMWORDS(64),
    .MIF_FILE("rtl/shields/shield_3.mif")
) u_shield_3 (
    .clk(clk),
    .address(rom_addr),
    .q(shield_3_px)
);

sprite_rom #(
    .ADDR_WIDTH(6),
    .NUMWORDS(64),
    .MIF_FILE("rtl/shields/shield_2.mif")
) u_shield_2 (
    .clk(clk),
    .address(rom_addr),
    .q(shield_2_px)
);

sprite_rom #(
    .ADDR_WIDTH(6),
    .NUMWORDS(64),
    .MIF_FILE("rtl/shields/shield_1.mif")
) u_shield_1 (
    .clk(clk),
    .address(rom_addr),
    .q(shield_1_px)
);

always_comb begin : sprite_mux
    hp7 = {hp_d ,3'b000} - {3'b000, hp_d};
    max6 = {max_hp, 3'b000} - {2'b00, max_hp, 1'b0};
    max5 = {1'b0, max_hp, 2'b00} + {3'b000, max_hp};
    max4 = {1'b0, max_hp, 2'b00};
    max3 = {1'b0, max_hp, 2'b00} - {3'b000, max_hp};
    max2 = {2'b00, max_hp, 1'b0};
    max1 = {3'b000, max_hp};
    if (hp7 > max6)
        rom_px = shield_7_px;
    else if (hp7 > max5)
        rom_px = shield_6_px;
    else if (hp7 > max4)
        rom_px = shield_5_px;
    else if (hp7 > max3)
        rom_px = shield_4_px;
    else if (hp7 > max2)
        rom_px = shield_3_px;
    else if (hp7 > max1)
        rom_px = shield_2_px;
    else if (hp_d > '0)
        rom_px = shield_1_px;
    else
        rom_px = TRANSPARENT;
end

always_ff @(posedge clk or negedge resetN) begin : draw_pipeline
    if (!resetN) begin
        valid_d <= '0;
        row_d1 <= '0;
        col_d1 <= '0;
        row_d2 <= '0;
        col_d2 <='0;
        hp_d <= '0;
        hit_row <= '0;
        hit_col <= '0;
        hit_active <= '0;
        RGBout <= TRANSPARENT;
    end else begin
        valid_d <= (in_bounds && (shield_hp > '0));
        hp_d <= shield_hp;
        row_d1 <= cur_row;
        col_d1 <= cur_col;
        row_d2 <= row_d1;
        col_d2 <= col_d1;
        RGBout <= (valid_d)? rom_px : TRANSPARENT;
        hit_row <= row_d2;
        hit_col <= col_d2;
        hit_active <= drawingRequest;
    end
end

assign drawingRequest = (RGBout != TRANSPARENT);

endmodule
