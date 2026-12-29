package shields_lib;

  import game_pkg::*;

  // ======================================================================
  // Shield Configuration Struct (per shield unit, per round)
  // ======================================================================
  typedef struct packed {
    logic signed [10:0]             x;
    logic signed [10:0]             y;
    logic [SHIELD_MAX_HP_BITS-1:0]  hp;
    logic [SHIELD_MASK_SIZE-1:0]    mask;
  } shield_cfg_t;

  // ======================================================================
  // Reusable 8x4 (32-bit) Shape Masks
  // Bit order matches shields_logic.sv (MSB-first, top-left aligned):
  //   row 0 (top)    = bits [31:24], col 0 (left) = bit 31
  //   row 1          = bits [23:16]
  //   row 2          = bits [15:8]
  //   row 3 (bottom) = bits [7:0]
  // At TILE_SIZE_BITS = 4, each '1' bit is a 16x16 px tile (max 128x64 px).
  // ======================================================================
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_EMPTY = 32'h0000_0000;

  // Classic 4x4 arch (64x64 px)
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_ARCH_4X4 = {
    8'b0110_0000,
    8'b1111_0000,
    8'b1111_0000,
    8'b1001_0000
  };

  // Compact 4x3 arch (64x48 px)
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_ARCH_4X3 = {
    8'b0110_0000,
    8'b1111_0000,
    8'b1001_0000,
    8'b0000_0000
  };

  // Wide 6x3 bunker (96x48 px)
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_BUNKER_6X3 = {
    8'b0111_1000,
    8'b1111_1100,
    8'b1100_1100,
    8'b0000_0000
  };

  // Heavy 8x4 fortress (128x64 px)
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_FORTRESS_8X4 = {
    8'b0111_1110,
    8'b1111_1111,
    8'b1110_0111,
    8'b1100_0011
  };

  // Long 8x2 wall (128x32 px)
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_WALL_8X2 = {
    8'b1111_1111,
    8'b1111_1111,
    8'b0000_0000,
    8'b0000_0000
  };

  // Floating 6x2 canopy bar (96x32 px)
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_BAR_6X2 = {
    8'b0111_1000,
    8'b1111_1100,
    8'b0000_0000,
    8'b0000_0000
  };

  // Small 2x2 mini-bunker (32x32 px)
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_MINI_2X2 = {
    8'b1100_0000,
    8'b1100_0000,
    8'b0000_0000,
    8'b0000_0000
  };

  // Tall 2x4 pillar (32x64 px)
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_PILLAR_2X4 = {
    8'b1100_0000,
    8'b1100_0000,
    8'b1100_0000,
    8'b1100_0000
  };

  // 6x3 pyramid bastion (96x48 px)
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_PYRAMID_6X3 = {
    8'b0011_0000,
    8'b0111_1000,
    8'b1111_1100,
    8'b0000_0000
  };

  // 4x3 T-shaped deflector (64x48 px)
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_T_SHIELD_4X3 = {
    8'b1111_0000,
    8'b0110_0000,
    8'b0110_0000,
    8'b0000_0000
  };

  // 8x3 twin-tower battlement (128x48 px)
  localparam logic [SHIELD_MASK_SIZE-1:0] MASK_TWIN_TOWERS_8X3 = {
    8'b1100_0011,
    8'b1111_1111,
    8'b1100_0011,
    8'b0000_0000
  };

  // Disabled shield entry (all tiles HP = 0)
  localparam shield_cfg_t EMPTY_SHIELD = '{
    x:    11'sd0,
    y:    11'sd0,
    hp:   '0,
    mask: MASK_EMPTY
  };

  // Helper to construct a shield_cfg_t cleanly (Quartus 17.0 safe)
  function automatic shield_cfg_t make_shield(
      input logic signed [10:0]            x,
      input logic signed [10:0]            y,
      input logic [SHIELD_MAX_HP_BITS-1:0] hp,
      input logic [SHIELD_MASK_SIZE-1:0]   mask
  );
    shield_cfg_t cfg;
    cfg.x    = x;
    cfg.y    = y;
    cfg.hp   = hp;
    cfg.mask = mask;
    return cfg;
  endfunction

  // ======================================================================
  // Per-Level Shield Formations (Rounds 1..10, plus endless default)
  // Screen width = 640, all visible bounding boxes symmetric & non-overlapping.
  // ======================================================================
  function automatic shield_cfg_t get_shield_cfg(
      input logic [3:0]                        round_num,
      input logic [SHIELD_MAX_SHIELDS_BITS-1:0] idx
  );
    case (round_num)
      // ------------------------------------------------------------------
      // Round 1: Classic 4 Arches (4x4, HP=3)
      // ------------------------------------------------------------------
      4'd1: begin
        case (idx)
          3'd0:    return make_shield(11'sd48,  11'sd350, 3'd3, MASK_ARCH_4X4);
          3'd1:    return make_shield(11'sd208, 11'sd350, 3'd3, MASK_ARCH_4X4);
          3'd2:    return make_shield(11'sd368, 11'sd350, 3'd3, MASK_ARCH_4X4);
          3'd3:    return make_shield(11'sd528, 11'sd350, 3'd3, MASK_ARCH_4X4);
          default: return EMPTY_SHIELD;
        endcase
      end

      // ------------------------------------------------------------------
      // Round 2: Wide Bunkers (3x 6x3, HP=3)
      // ------------------------------------------------------------------
      4'd2: begin
        case (idx)
          3'd0:    return make_shield(11'sd64,  11'sd366, 3'd3, MASK_BUNKER_6X3);
          3'd1:    return make_shield(11'sd272, 11'sd366, 3'd3, MASK_BUNKER_6X3);
          3'd2:    return make_shield(11'sd480, 11'sd366, 3'd3, MASK_BUNKER_6X3);
          default: return EMPTY_SHIELD;
        endcase
      end

      // ------------------------------------------------------------------
      // Round 3: Twin-Tier Defense (4x 4x3 lower arches + 2x 6x2 canopies, HP=3)
      // ------------------------------------------------------------------
      4'd3: begin
        case (idx)
          3'd0:    return make_shield(11'sd48,  11'sd368, 3'd3, MASK_ARCH_4X3);
          3'd1:    return make_shield(11'sd208, 11'sd368, 3'd3, MASK_ARCH_4X3);
          3'd2:    return make_shield(11'sd368, 11'sd368, 3'd3, MASK_ARCH_4X3);
          3'd3:    return make_shield(11'sd528, 11'sd368, 3'd3, MASK_ARCH_4X3);
          3'd4:    return make_shield(11'sd112, 11'sd324, 3'd3, MASK_BAR_6X2);
          3'd5:    return make_shield(11'sd432, 11'sd324, 3'd3, MASK_BAR_6X2);
          default: return EMPTY_SHIELD;
        endcase
      end

      // ------------------------------------------------------------------
      // Round 4: Great Wall (4x 8x2 walls, HP=4)
      // ------------------------------------------------------------------
      4'd4: begin
        case (idx)
          3'd0:    return make_shield(11'sd40,  11'sd372, 3'd4, MASK_WALL_8X2);
          3'd1:    return make_shield(11'sd184, 11'sd372, 3'd4, MASK_WALL_8X2);
          3'd2:    return make_shield(11'sd328, 11'sd372, 3'd4, MASK_WALL_8X2);
          3'd3:    return make_shield(11'sd472, 11'sd372, 3'd4, MASK_WALL_8X2);
          default: return EMPTY_SHIELD;
        endcase
      end

      // ------------------------------------------------------------------
      // Round 5: Mini-Bunker Swarm (all 8 shields, staggered 2x2, HP=4)
      // ------------------------------------------------------------------
      4'd5: begin
        case (idx)
          3'd0:    return make_shield(11'sd56,  11'sd336, 3'd4, MASK_MINI_2X2);
          3'd1:    return make_shield(11'sd200, 11'sd336, 3'd4, MASK_MINI_2X2);
          3'd2:    return make_shield(11'sd408, 11'sd336, 3'd4, MASK_MINI_2X2);
          3'd3:    return make_shield(11'sd552, 11'sd336, 3'd4, MASK_MINI_2X2);
          3'd4:    return make_shield(11'sd128, 11'sd380, 3'd4, MASK_MINI_2X2);
          3'd5:    return make_shield(11'sd272, 11'sd380, 3'd4, MASK_MINI_2X2);
          3'd6:    return make_shield(11'sd336, 11'sd380, 3'd4, MASK_MINI_2X2);
          3'd7:    return make_shield(11'sd480, 11'sd380, 3'd4, MASK_MINI_2X2);
          default: return EMPTY_SHIELD;
        endcase
      end

      // ------------------------------------------------------------------
      // Round 6: Twin Fortresses (2x 8x4 fortresses + 2x 2x4 flanks, HP=5)
      // ------------------------------------------------------------------
      4'd6: begin
        case (idx)
          3'd0:    return make_shield(11'sd48,  11'sd350, 3'd5, MASK_PILLAR_2X4);
          3'd1:    return make_shield(11'sd144, 11'sd350, 3'd5, MASK_FORTRESS_8X4);
          3'd2:    return make_shield(11'sd368, 11'sd350, 3'd5, MASK_FORTRESS_8X4);
          3'd3:    return make_shield(11'sd560, 11'sd350, 3'd5, MASK_PILLAR_2X4);
          default: return EMPTY_SHIELD;
        endcase
      end

      // ------------------------------------------------------------------
      // Round 7: Pyramid Bastions (3x 6x3 pyramids + 2x 4x3 T-shields, HP=5)
      // ------------------------------------------------------------------
      4'd7: begin
        case (idx)
          3'd0:    return make_shield(11'sd48,  11'sd366, 3'd5, MASK_PYRAMID_6X3);
          3'd1:    return make_shield(11'sd272, 11'sd366, 3'd5, MASK_PYRAMID_6X3);
          3'd2:    return make_shield(11'sd496, 11'sd366, 3'd5, MASK_PYRAMID_6X3);
          3'd3:    return make_shield(11'sd176, 11'sd322, 3'd5, MASK_T_SHIELD_4X3);
          3'd4:    return make_shield(11'sd400, 11'sd322, 3'd5, MASK_T_SHIELD_4X3);
          default: return EMPTY_SHIELD;
        endcase
      end

      // ------------------------------------------------------------------
      // Round 8: Battlement Corridor (2x 8x3 twin-towers + 4x 2x2 diamond, HP=6)
      // ------------------------------------------------------------------
      4'd8: begin
        case (idx)
          3'd0:    return make_shield(11'sd64,  11'sd366, 3'd6, MASK_TWIN_TOWERS_8X3);
          3'd1:    return make_shield(11'sd448, 11'sd366, 3'd6, MASK_TWIN_TOWERS_8X3);
          3'd2:    return make_shield(11'sd256, 11'sd332, 3'd6, MASK_MINI_2X2);
          3'd3:    return make_shield(11'sd352, 11'sd332, 3'd6, MASK_MINI_2X2);
          3'd4:    return make_shield(11'sd216, 11'sd380, 3'd6, MASK_MINI_2X2);
          3'd5:    return make_shield(11'sd392, 11'sd380, 3'd6, MASK_MINI_2X2);
          default: return EMPTY_SHIELD;
        endcase
      end

      // ------------------------------------------------------------------
      // Round 9: Thin Line (6x 2x4 pillars, HP=6)
      // ------------------------------------------------------------------
      4'd9: begin
        case (idx)
          3'd0:    return make_shield(11'sd56,  11'sd350, 3'd6, MASK_PILLAR_2X4);
          3'd1:    return make_shield(11'sd152, 11'sd350, 3'd6, MASK_PILLAR_2X4);
          3'd2:    return make_shield(11'sd248, 11'sd350, 3'd6, MASK_PILLAR_2X4);
          3'd3:    return make_shield(11'sd360, 11'sd350, 3'd6, MASK_PILLAR_2X4);
          3'd4:    return make_shield(11'sd456, 11'sd350, 3'd6, MASK_PILLAR_2X4);
          3'd5:    return make_shield(11'sd552, 11'sd350, 3'd6, MASK_PILLAR_2X4);
          default: return EMPTY_SHIELD;
        endcase
      end

      // ------------------------------------------------------------------
      // Round 10 & Endless Default: Final Citadel (7 shields, HP=7)
      // ------------------------------------------------------------------
      default: begin
        case (idx)
          3'd0:    return make_shield(11'sd256, 11'sd350, 3'd7, MASK_FORTRESS_8X4);
          3'd1:    return make_shield(11'sd56,  11'sd366, 3'd7, MASK_BUNKER_6X3);
          3'd2:    return make_shield(11'sd488, 11'sd366, 3'd7, MASK_BUNKER_6X3);
          3'd3:    return make_shield(11'sd88,  11'sd324, 3'd7, MASK_MINI_2X2);
          3'd4:    return make_shield(11'sd184, 11'sd324, 3'd7, MASK_MINI_2X2);
          3'd5:    return make_shield(11'sd424, 11'sd324, 3'd7, MASK_MINI_2X2);
          3'd6:    return make_shield(11'sd520, 11'sd324, 3'd7, MASK_MINI_2X2);
          default: return EMPTY_SHIELD;
        endcase
      end
    endcase
  endfunction

endpackage
