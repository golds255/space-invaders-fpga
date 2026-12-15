module shields_block #(
    parameter int MAX_SHIELDS_BITS = 2,
    parameter int MAX_HP_BITS = 2,
    parameter int X_SECTIONS_BITS = 2,
    parameter int Y_SECTIONS_BITS = 2,
    parameter int TILE_SIZE_BITS = 3,
    parameter int MASK_SIZE = 1 << (X_SECTIONS_BITS + Y_SECTIONS_BITS)
)(
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic signed [10:0] pixelX,
    input logic signed [10:0] pixelY,
    input logic load_shield,
    input logic hit_shield,
    input logic [MAX_SHIELDS_BITS-1:0] load_idx,
    input logic signed [10:0] load_x,
    input logic signed [10:0] load_y,
    input logic [MAX_HP_BITS-1:0] load_hp,
    input logic [MASK_SIZE-1:0] shape_mask,
    output logic shieldsDR,
    output logic [7:0] shieldsRGB
);

localparam int MAX_SHIELDS = 1 << MAX_SHIELDS_BITS;
localparam logic [7:0] TRANSPARENT = 8'hFF;

logic [MAX_SHIELDS-1:0] unit_load, unit_dr;
logic [7:0] unit_rgb [MAX_SHIELDS];

genvar i;
generate
    for (i = 0; i < MAX_SHIELDS; i++) begin : gen_shields
        assign unit_load[i] = load_shield && (load_idx == i);

        shield_unit #(
            .MAX_HP_BITS(MAX_HP_BITS),
            .X_SECTIONS_BITS(X_SECTIONS_BITS),
            .Y_SECTIONS_BITS(Y_SECTIONS_BITS),
            .TILE_SIZE_BITS(TILE_SIZE_BITS)
        ) u_shield (
            .clk(clk),
            .resetN(resetN),
            .startOfFrame(startOfFrame),
            .load_shield(unit_load[i]),
            .hit_shield(hit_shield),
            .load_hp(load_hp),
            .shape_mask(shape_mask),
            .load_x(load_x), .load_y(load_y),
            .pixelX(pixelX), .pixelY(pixelY),
            .drawingRequest(unit_dr[i]),
            .RGBout(unit_rgb[i])
        );
    end
endgenerate

always_comb begin : shield_mux
    shieldsDR = 1'b0;
    shieldsRGB = TRANSPARENT;

    for (int j = 0; j < MAX_SHIELDS; j++) begin
        if (unit_dr[j] == 1'b1) begin
            shieldsDR = 1'b1;
            shieldsRGB = unit_rgb[j];
        end
    end
end


endmodule
