module aliens_logic
  import game_pkg::*;
#(
    parameter int START_X = 32,
    parameter int START_Y = 48,
    parameter int STEP_X  = 8,
    parameter int STEP_Y  = 16
) (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic game_active,
    input logic round_resetN,
    input logic [2:0] cur_row,
    input logic [3:0] cur_col,
    input logic [2:0] hit_row,
    input logic [3:0] hit_col,
    input logic hit_alien,
    input logic [2:0] shoot_row,
    input logic [3:0] shoot_col,
    input logic [7:0] step_period,
    output logic anim_frame,
    output logic all_dead,
    output logic reached_bottom,
    output logic cell_alive,  // cell data for aliens_draw module
    output logic [1:0] cell_type,
    output logic [1:0] cell_color,
    output logic signed [10:0] topLeftX,  // output the top left corner
    output logic signed [10:0] topLeftY,  // can be negative , if the object is partliy outside
    output logic shoot_alive,
    output logic [1:0] shoot_type,
    output logic [1:0] hit_alien_type
);

  localparam logic [4:0] EXPLODE_FRAMES = 5'd15;

  typedef enum logic [1:0] {
    ST_STEP,
    ST_DROP,
    ST_END
  } aliens_sm_t;

  typedef struct packed {
    logic        is_alive;    // alien_cell_t[4]   -> is_alive
    alien_type_t alien_type;  // alien_cell_t[3:2] -> alien_type_t
    logic [1:0]  color_idx;   // alien_cell_t[1:0] -> color idx
  } alien_cell_t;

  alien_cell_t matrix[ALIEN_ROWS][ALIEN_COLS];
  aliens_sm_t curr_state;

  logic signed [10:0] x_pos, y_pos;
  logic [ALIEN_COLS-1:0] col_alive;
  logic [ALIEN_ROWS-1:0] row_alive;
  logic hit_right;
  logic hit_left;
  logic hit_edge;
  logic dir_right;
  logic [8:0] step_count;

  // Explosion registers
  logic [2:0] explode_row;
  logic [3:0] explode_col;
  logic [4:0] explode_timer;

  always_ff @(posedge clk or negedge resetN) begin : matrix_memory
    if (!resetN) begin
      explode_row   <= 3'd0;
      explode_col   <= 4'd0;
      explode_timer <= 5'd0;

      // Populate matrix, currently only one level type
      for (int r = 0; r < ALIEN_ROWS; r++) begin
        for (int c = 0; c < ALIEN_COLS; c++) begin
          case (r)
            0:       matrix[r][c] <= '{is_alive: 1'b1, alien_type: SQUID, color_idx: 2'd0};
            1, 2:    matrix[r][c] <= '{is_alive: 1'b1, alien_type: CRAB, color_idx: 2'd1};
            3, 4:    matrix[r][c] <= '{is_alive: 1'b1, alien_type: OCTOPUS, color_idx: 2'd2};
            default: matrix[r][c] <= '{is_alive: 1'b0, alien_type: SQUID, color_idx: 2'd0};
          endcase
        end
      end

      // ==================================================================
    end else if (!round_resetN) begin  // TEMPORARY
      explode_row   <= 3'd0;
      explode_col   <= 4'd0;
      explode_timer <= 5'd0;

      // Populate matrix, currently only one level type
      for (int r = 0; r < ALIEN_ROWS; r++) begin
        for (int c = 0; c < ALIEN_COLS; c++) begin
          case (r)
            0:       matrix[r][c] <= '{is_alive: 1'b1, alien_type: SQUID, color_idx: 2'd0};
            1, 2:    matrix[r][c] <= '{is_alive: 1'b1, alien_type: CRAB, color_idx: 2'd1};
            3, 4:    matrix[r][c] <= '{is_alive: 1'b1, alien_type: OCTOPUS, color_idx: 2'd2};
            default: matrix[r][c] <= '{is_alive: 1'b0, alien_type: SQUID, color_idx: 2'd0};
          endcase
        end
      end
      // ===============================================================

    end else begin
      if (hit_alien && (hit_row < ALIEN_ROWS) && (hit_col < ALIEN_COLS) && matrix[hit_row][hit_col].is_alive) begin
        matrix[hit_row][hit_col].is_alive <= 1'b0;  // Hit detection
        explode_row <= hit_row;
        explode_col <= hit_col;
        explode_timer <= EXPLODE_FRAMES;
      end else if (startOfFrame) begin
        if (explode_timer > 5'd0) explode_timer <= explode_timer - 5'd1;
      end
    end
  end

  always_comb begin : dynamic_bounds
    int min_col, max_col, max_row;
    int left_edge_x, right_edge_x, bottom_edge_y;

    col_alive = '0;
    row_alive = '0;
    for (int r = 0; r < ALIEN_ROWS; r++) begin
      for (int c = 0; c < ALIEN_COLS; c++) begin
        if (matrix[r][c].is_alive) begin
          col_alive[c] = 1'b1;
          row_alive[r] = 1'b1;
        end
      end
    end

    all_dead = (row_alive == '0);

    // Last alive from left -> right is max_col
    max_col  = 0;
    for (int c = 0; c < ALIEN_COLS; c++) begin
      if (col_alive[c]) max_col = c;
    end

    // Last alive from right -> left is min_col
    min_col = ALIEN_COLS - 1;
    for (int c = ALIEN_COLS - 1; c >= 0; c--) begin
      if (col_alive[c]) min_col = c;
    end

    max_row = 0;
    for (int r = 0; r < ALIEN_ROWS; r++) begin
      if (row_alive[r]) max_row = r;
    end

    // Convert active matrix bounds to screen pixel coordinates
    left_edge_x    = x_pos + (min_col * ALIEN_CELL_W);
    right_edge_x   = x_pos + ((max_col + 1) * ALIEN_CELL_W);
    bottom_edge_y  = y_pos + ((max_row + 1) * ALIEN_CELL_H);

    // Calculate if next step crosses a wall
    hit_right      = (right_edge_x + STEP_X) > (SCREEN_W - BORDER_MARGIN);
    hit_left       = (left_edge_x - STEP_X) < (BORDER_MARGIN);
    hit_edge       = (dir_right && hit_right) || (!dir_right && hit_left);
    reached_bottom = !all_dead && (bottom_edge_y >= PLAYFIELD_BOTTOM_Y);
  end

  always_ff @(posedge clk or negedge resetN) begin : movement_fsm
    if (!resetN) begin
      x_pos <= START_X[10:0];
      y_pos <= START_Y[10:0];
      dir_right <= 1'b1;
      anim_frame <= 1'b0;
      step_count <= 9'b0;
      curr_state <= ST_STEP;
    end else if (!round_resetN) begin
      x_pos <= START_X[10:0];
      y_pos <= START_Y[10:0];
      dir_right <= 1'b1;
      anim_frame <= 1'b0;
      step_count <= 9'b0;
      curr_state <= ST_STEP;
    end else begin
      if (game_active) begin
        if (all_dead || reached_bottom) begin
          curr_state <= ST_END;
        end else if (startOfFrame) begin
          if (step_count < step_period - 1) begin
            step_count <= step_count + 9'd1;  // Frame Counter
          end else begin
            step_count <= 9'd0;
            anim_frame <= ~anim_frame;

            case (curr_state)
              ST_STEP: begin
                if (hit_edge) begin
                  curr_state <= ST_DROP;  // wait at wall, drop on next beat
                end else begin
                  x_pos <= dir_right ? (x_pos + STEP_X[10:0]) : (x_pos - STEP_X[10:0]);
                end
              end

              ST_DROP: begin
                y_pos <= y_pos + STEP_Y[10:0];
                dir_right <= ~dir_right;
                curr_state <= ST_STEP;
              end

              ST_END: ;  // Frozen until resetN

              default: curr_state <= ST_STEP;
            endcase
          end
        end
      end
    end
  end

  always_comb begin : draw_lookup
    topLeftX = x_pos;
    topLeftY = y_pos;

    if ((explode_timer > 0) && (cur_row == explode_row) && (cur_col == explode_col)) begin
      cell_alive = 1'b1;
      cell_type  = 2'd3;
      cell_color = 2'd3;
    end else if ((cur_row < ALIEN_ROWS) && (cur_col < ALIEN_COLS)) begin
      cell_alive = matrix[cur_row][cur_col].is_alive;
      cell_type  = matrix[cur_row][cur_col].alien_type;
      cell_color = matrix[cur_row][cur_col].color_idx;
    end else begin
      cell_alive = 1'd0;
      cell_type  = 2'd0;
      cell_color = 2'd0;
    end
  end

  always_comb begin : shoot_lookup
    if ((shoot_row < 3'(ALIEN_ROWS)) && (shoot_col < 4'(ALIEN_COLS))) begin
      shoot_alive = matrix[shoot_row][shoot_col].is_alive;
      shoot_type  = matrix[shoot_row][shoot_col].alien_type;
    end else begin
      shoot_alive = 1'b0;
      shoot_type  = 2'd0;
    end
  end

  always_comb begin : hit_lookup
    if ((hit_row < 3'(ALIEN_ROWS)) && (hit_col < 4'(ALIEN_COLS)) && matrix[hit_row][hit_col].is_alive) begin
      hit_alien_type = matrix[hit_row][hit_col].alien_type;
    end else begin
      hit_alien_type = EXPLODE;
    end
  end

endmodule
