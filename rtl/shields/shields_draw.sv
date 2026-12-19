module shields_draw #(
    parameter int X_SECTIONS_BITS = 2,
    parameter int Y_SECTIONS_BITS = 2,
    parameter int MAX_HP_BITS = 2,
    parameter int TILE_SIZE_BITS = 3
)(
    input logic clk,
    input logic resetN,
    //from bounding box
    input logic [10:0] offsetX,
    input logic [10:0] offsetY,
    input logic in_bounds,
    //from shields logic
    input logic [MAX_HP_BITS-1:0] shield_hp,
    input logic [MAX_HP_BITS-1:0] max_hp,
    //to shields logic
    output logic [X_SECTIONS_BITS-1:0] cur_col,
    output logic [Y_SECTIONS_BITS-1:0] cur_row,
    output logic [X_SECTIONS_BITS-1:0] hit_col,
    output logic [Y_SECTIONS_BITS-1:0] hit_row,
    output logic hit_active,
    //to video
    output logic drawingRequest,
    output logic [7:0] RGBout
);

localparam logic [7:0] TRANSPARENT = 8'hFF;

logic [5:0] rom_addr;
logic [7:0] rom_px;
logic [7:0] shield_100_px, shield_66_px, shield_33_px;
logic valid_d;
logic [Y_SECTIONS_BITS-1:0] row_d1;
logic [X_SECTIONS_BITS-1:0] col_d1;
logic [Y_SECTIONS_BITS-1:0] row_d2;
logic [X_SECTIONS_BITS-1:0] col_d2;
logic [MAX_HP_BITS-1:0] hp_d;
logic [MAX_HP_BITS+1:0] hp3, max1, max2;

assign cur_col = offsetX[TILE_SIZE_BITS +: X_SECTIONS_BITS];
assign cur_row = offsetY[TILE_SIZE_BITS +: Y_SECTIONS_BITS];
assign rom_addr = {offsetY[TILE_SIZE_BITS-1 -: 3], offsetX[TILE_SIZE_BITS-1 -: 3]};

sprite_rom #(
    .ADDR_WIDTH(6),
    .NUMWORDS(64),
    .MIF_FILE("rtl/shields/shield_100.mif")
) u_shield_100 (
    .clk(clk),
    .address(rom_addr),
    .q(shield_100_px)
);

sprite_rom #(
    .ADDR_WIDTH(6),
    .NUMWORDS(64),
    .MIF_FILE("rtl/shields/shield_66.mif")
) u_shield_66 (
    .clk(clk),
    .address(rom_addr),
    .q(shield_66_px)
);

sprite_rom #(
    .ADDR_WIDTH(6),
    .NUMWORDS(64),
    .MIF_FILE("rtl/shields/shield_33.mif")
) u_shield_33 (
    .clk(clk),
    .address(rom_addr),
    .q(shield_33_px)
);

always_comb begin : sprite_mux
    hp3 = {2'b00, hp_d} + {1'b0, hp_d, 1'b0};
    max1 = {2'b00, max_hp};
    max2 = {1'b0, max_hp, 1'b0};
    if (hp3 > max2)
        rom_px = shield_100_px;
    else if (hp3 > max1)
        rom_px = shield_66_px;
    else if (hp_d > '0)
        rom_px = shield_33_px;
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
