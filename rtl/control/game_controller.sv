module game_controller
  import game_pkg::*, shields_lib::*;
#(
    parameter logic       ENDLESS_MODE    = 1'b0,
    parameter logic [6:0] RESPAWN_TIMER   = 7'd75,
    parameter logic [6:0] NEW_ROUND_TIMER = 7'd110
) (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic key_start,
    input logic key_pause,
    input logic key_debug_skip,
    input logic key_debug_die,
    input logic hit_alien,
    input logic hit_player,
    // input logic hit_ufo,
    input logic [1:0] hit_alien_type,
    input logic all_dead,
    input logic reached_bottom,
    output logic [2:0] game_state,
    output logic game_active,  // High only during ST_PLAY
    output logic round_resetN,  // 1-cycle active-low sync reset on new game / next wave
    output logic [3:0] round_num,
    output logic [7:0] fire_cooldown,
    output logic [7:0] step_period,
    output logic missile_resetN,  // Active-low reset for missiles (new wave + player hit)
    output logic [15:0] score,
    output logic [2:0] lives,
    //shields load
    output logic shield_load,
    output logic [2:0] shield_idx,
    output logic signed [10:0] shield_load_x,
    output logic signed [10:0] shield_load_y,
    output logic [2:0] shield_load_hp,
    output logic [31:0] shield_shape_mask
);
  // ======================================================================
  // Local Parameters
  // ======================================================================
  localparam logic [7:0] INIT_FIRE_CD     = 8'd110;
  localparam logic [7:0] MIN_FIRE_CD      = 8'd30;
  localparam logic [7:0] INIT_STEP_PERIOD = 8'd80;
  localparam logic [7:0] MIN_STEP_PERIOD  = 8'd15;

  // ======================================================================
  // Internal Registers & Combinational Wires
  // ======================================================================
  game_state_t curr_state;
  logic [6:0] timer;  // Shared frame countdown (respawn / round clear, up to 127 frames)
  logic [3:0] keys_sync, keys_d;  // 2-stage key pipeline for rising-edge pulses
  logic start_pulse, pulse_pause, pulse_skip, pulse_die;
  logic [7:0] next_fc, next_sp;  // Next wave's decayed fire_cooldown & step_period

  // ======================================================================
  // Continuous Assignments
  // ======================================================================
  assign {start_pulse, pulse_pause, pulse_skip, pulse_die} = keys_sync & ~keys_d;
  assign game_active = (curr_state == ST_PLAY);
  assign game_state = curr_state;
  assign missile_resetN = round_resetN && (curr_state != ST_PLAYER_HIT);
  assign next_fc = fire_cooldown - (fire_cooldown >> 4) - (fire_cooldown >> 5);  // ~10% (9.375%)
  assign next_sp = step_period - (step_period >> 4) - (step_period >> 5);  // ~10% (9.375%)

  // ======================================================================
  // Sequential Logic
  // ======================================================================
  // Rising-edge detector for control & debug keys
  always_ff @(posedge clk or negedge resetN) begin : key_edges
    if (!resetN) begin
      keys_sync <= 4'b0;
      keys_d    <= 4'b0;
    end else begin
      keys_sync <= {key_start, key_pause, key_debug_skip, key_debug_die};
      keys_d    <= keys_sync;
    end
  end

  // Main game state machine
  always_ff @(posedge clk or negedge resetN) begin : game_sm
    if (!resetN) begin
      round_resetN <= 1'b1;
      round_num    <= 4'd1;
      timer        <= 7'b0;
      lives        <= 3'd0;
      curr_state   <= ST_TITLE;
    end else begin

      round_resetN <= 1'b1;  // default: inactive every clock

      case (curr_state)
        ST_TITLE: begin
          if (start_pulse) begin
            round_resetN <= 1'b0;  // Fresh wave setup
            round_num    <= 4'd1;
            lives        <= 3'd3;
            curr_state   <= ST_PLAY;
          end
        end

        ST_PLAY: begin
          if (pulse_pause) curr_state <= ST_PAUSE;
          else if ((hit_player || pulse_die) && (lives > 3'd1)) begin
            // Non-fatal hit -> brief freeze & clear missiles
            lives      <= lives - 3'd1;
            timer      <= RESPAWN_TIMER;
            curr_state <= ST_PLAYER_HIT;
          end else if (all_dead || pulse_skip) begin
            timer      <= NEW_ROUND_TIMER;
            curr_state <= ST_ROUND_CLEAR;
          end else if (reached_bottom || ((hit_player || pulse_die) && (lives == 1))) begin
            // Fatal hit or invasion reached bottom
            lives      <= 3'd0;
            curr_state <= ST_GAMEOVER;
          end
        end

        ST_PAUSE: begin
          if (pulse_pause) curr_state <= ST_PLAY;
          else if (start_pulse) curr_state <= ST_TITLE;  // Quit to title
        end

        ST_PLAYER_HIT: begin
          // Freeze gameplay while missiles clear, then resume
          if (startOfFrame) begin
            if (timer == 7'd0) begin
              curr_state <= ST_PLAY;
            end else timer <= timer - 7'd1;
          end
        end

        ST_ROUND_CLEAR: begin
          // Short wave-clear delay before winning or starting next round
          if (startOfFrame) begin
            if (timer == 7'd0) begin
              if (!ENDLESS_MODE && round_num == MAX_ROUNDS) begin
                curr_state <= ST_WIN;
              end else begin
                round_num    <= round_num + 4'd1;
                round_resetN <= 1'b0;
                curr_state   <= ST_PLAY;
              end
            end else begin
              timer <= timer - 7'd1;
            end
          end
        end

        ST_GAMEOVER: begin
          if (start_pulse) curr_state <= ST_TITLE;
        end

        ST_WIN: begin
          if (start_pulse) curr_state <= ST_TITLE;
        end

        default: curr_state <= ST_TITLE;
      endcase
    end
  end

  // Score tracker (resets on new game from title)
  always_ff @(posedge clk or negedge resetN) begin : score_seq
    if (!resetN) begin
      score <= 16'b0;
    end else if ((curr_state == ST_TITLE) && start_pulse) begin
      score <= 16'b0;
    end else begin
      if (game_active && hit_alien) begin
        case (alien_type_t'(hit_alien_type))
          SQUID:   score <= score + SQUID_PTS;
          CRAB:    score <= score + CRAB_PTS;
          OCTOPUS: score <= score + OCTOPUS_PTS;
          default: score <= score;
        endcase
      end
      // Award wave clear bonus once when all aliens die during active play
      if ((curr_state == ST_PLAY) && all_dead && !pulse_pause) begin
        score <= score + WAVE_CLEAR_BONUS;
      end
    end
  end

  // Difficulty scaling (updates on the same clock round_resetN pulses for the next wave)
  always_ff @(posedge clk or negedge resetN) begin : difficulty_seq
    if (!resetN) begin
      fire_cooldown <= INIT_FIRE_CD;
      step_period   <= INIT_STEP_PERIOD;
    end else if ((curr_state == ST_TITLE) && start_pulse) begin
      fire_cooldown <= INIT_FIRE_CD;
      step_period   <= INIT_STEP_PERIOD;
    end else if ((curr_state == ST_ROUND_CLEAR) && startOfFrame && (timer == 7'd0) && ((round_num < MAX_ROUNDS) || ENDLESS_MODE)) begin
      fire_cooldown <= (next_fc < MIN_FIRE_CD) ? MIN_FIRE_CD : next_fc;
      step_period   <= (next_sp < MIN_STEP_PERIOD) ? MIN_STEP_PERIOD : next_sp;
    end
  end

  // Shield Loading
  logic shield_loading;
  shield_cfg_t cur_shield;

  always_ff @(posedge clk or negedge resetN) begin : shield_load_pipe
    if (!resetN) begin
      shield_loading <= '0;
      shield_idx <= '0;
    end else if (!round_resetN) begin
      shield_loading <= 1'b1;
      shield_idx <= '0;
    end else if (shield_loading) begin
      if (shield_idx == 3'd7) shield_loading <= '0;
      else shield_idx <= shield_idx + 3'd1;
    end
  end

  always_comb begin : shield_setup
    cur_shield = get_shield_cfg(round_num, shield_idx);
    shield_load = shield_loading;
    shield_load_x = cur_shield.x;
    shield_load_y = cur_shield.y;
    shield_load_hp = cur_shield.hp;
    shield_shape_mask = cur_shield.mask;
  end

endmodule
