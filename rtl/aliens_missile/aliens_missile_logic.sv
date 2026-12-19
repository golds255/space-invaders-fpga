module aliens_missile_logic
  import game_pkg::*;
#(
    parameter int NUM_MISSILES = 8
) (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic game_active,
    input logic round_resetN,  // Sync reset between waves (clears missiles, reloads fire_cooldown)
    input logic all_dead,
    input logic [7:0] fire_cooldown,
    input logic [15:0] rand_in,
    input logic signed [10:0] a_topLeftX,
    input logic signed [10:0] a_topLeftY,
    input logic hit_missile,
    input logic shoot_alive,  // Combinational lookup from aliens_logic for (shoot_row, shoot_col)
    input logic [1:0] shoot_type,  // Like shoot_alive
    input logic [$clog2(NUM_MISSILES)-1:0] hit_slot,  // Pipelined from aliens_missile_draw
    output missile_t [NUM_MISSILES-1:0] missiles,
    output logic [2:0] shoot_row,
    output logic [3:0] shoot_col
);

  // ======================================================================
  // Local Parameters
  // ======================================================================
  localparam int SLOT_W = $clog2(NUM_MISSILES);
  localparam logic [8:0] INIT_CD = 9'd120;
  localparam logic signed [10:0] SPAWN_OFF_X = (ALIEN_CELL_W - ALIEN_MISSILE_W) / 2;
  localparam logic signed [10:0] SPAWN_OFF_Y = ALIEN_SPRITE_H;
  localparam logic signed [10:0] DESPAWN_Y = SCREEN_H - ALIEN_MISSILE_H;
  localparam logic signed [10:0] MISSILE_VY[4] = '{
      11'sd3,  // 0: SQUID
      11'sd2,  // 1: CRAB
      11'sd1,  // 2: OCTOPUS
      11'sd1  // 3: default / unused
  };

  // ======================================================================
  // Internal Registers & Combinational Wires
  // ======================================================================
  logic scanning;
  logic [8:0] cooldown_timer;
  logic [2:0] scan_row;
  logic [3:0] scan_col;
  logic rand_valid;

  logic has_free_slot;
  logic [SLOT_W-1:0] free_slot_idx;

  assign shoot_row  = scan_row;
  assign shoot_col  = scan_col;

  assign rand_valid = (rand_in[2:0] < 3'(ALIEN_ROWS)) && (rand_in[6:3] < 4'(ALIEN_COLS));

  // Priority encoder: lowest inactive slot index wins
  always_comb begin : find_free_slot
    has_free_slot = 1'b0;
    free_slot_idx = '0;
    for (int i = NUM_MISSILES - 1; i >= 0; i--) begin
      if (!missiles[i].active) begin
        has_free_slot = 1'b1;
        free_slot_idx = SLOT_W'(i);
      end
    end
  end

  // ======================================================================
  // Sequential Logic
  // ======================================================================
  always_ff @(posedge clk or negedge resetN) begin : missile_ctrl
    if (!resetN) begin
      scanning       <= 1'b0;
      cooldown_timer <= INIT_CD;
      scan_row       <= '0;
      scan_col       <= '0;
      missiles       <= '0;
    end else if (!round_resetN) begin
      scanning       <= 1'b0;
      cooldown_timer <= {1'b0, fire_cooldown};
      scan_row       <= '0;
      scan_col       <= '0;
      missiles       <= '0;
    end else begin

      // Hit deactivation
      if (hit_missile) begin
        missiles[hit_slot].active <= 1'b0;
      end

      // Per-frame movement & bottom despawn
      if (game_active && startOfFrame) begin
        for (int i = 0; i < NUM_MISSILES; i++) begin
          if (missiles[i].active) begin
            if ((missiles[i].y + MISSILE_VY[missiles[i].m_type]) >= DESPAWN_Y) begin
              missiles[i].active <= 1'b0;
            end else begin
              missiles[i].x <= missiles[i].x + {{8{missiles[i].vx[2]}}, missiles[i].vx};
              missiles[i].y <= missiles[i].y + MISSILE_VY[missiles[i].m_type];
            end
          end
        end
      end

      // Firing & alive-alien picker
      if (!scanning) begin
        if (game_active && !all_dead) begin
          if (cooldown_timer > 9'd0) begin
            if (startOfFrame) cooldown_timer <= cooldown_timer - 9'd1;
          end else if (has_free_slot && rand_valid) begin
            scan_row <= rand_in[2:0];
            scan_col <= rand_in[6:3];
            scanning <= 1'b1;
          end
        end
      end else if (all_dead || !game_active || !has_free_slot) begin
        scanning <= 1'b0;
      end else if (shoot_alive) begin
        missiles[free_slot_idx] <= '{
            active: 1'b1,
            m_type: alien_type_t'(shoot_type),
            x: a_topLeftX + $signed({2'b0, scan_col, 5'b0}) + SPAWN_OFF_X,
            y: a_topLeftY + $signed({3'b0, scan_row, 5'b0}) + SPAWN_OFF_Y,
            vx: 3'sd0
        };
        cooldown_timer <= {1'b0, fire_cooldown} + {3'b0, rand_in[12:7]};
        scanning <= 1'b0;
      end else if (rand_valid) begin
        scan_row <= rand_in[2:0];
        scan_col <= rand_in[6:3];
      end
    end
  end

endmodule
