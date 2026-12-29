module shields_block
  import game_pkg::*;
#(
    parameter int TILE_SIZE_BITS = 4  // >= 3; 3 = 8x8 px tiles, 4 = 16x16 px tiles (2x scale)
)(
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic signed [10:0] pixelX,
    input logic signed [10:0] pixelY,
    input logic hit_shield,
    input logic load_shield,
    input logic [2:0] load_idx,     // SHIELD_MAX_SHIELDS_BITS = 3 (plain literal for Quartus .bsf)
    input logic signed [10:0] load_x,
    input logic signed [10:0] load_y,
    input logic [2:0] load_hp,      // SHIELD_MAX_HP_BITS = 3 (plain literal for Quartus .bsf)
    input logic [31:0] shape_mask,  // SHIELD_MASK_SIZE = 32 (plain literal for Quartus .bsf)
    output logic shieldsDR,
    output logic [7:0] shieldsRGB
);

logic [SHIELD_MAX_SHIELDS-1:0] unit_load, unit_dr;
logic [7:0] unit_rgb [SHIELD_MAX_SHIELDS];

genvar i;
generate
    for (i = 0; i < SHIELD_MAX_SHIELDS; i++) begin : gen_shields
        assign unit_load[i] = load_shield && (load_idx == i[SHIELD_MAX_SHIELDS_BITS-1:0]);

        shield_unit #(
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

    for (int j = 0; j < SHIELD_MAX_SHIELDS; j++) begin
        if (unit_dr[j] == 1'b1) begin
            shieldsDR = 1'b1;
            shieldsRGB = unit_rgb[j];
        end
    end
end


endmodule
