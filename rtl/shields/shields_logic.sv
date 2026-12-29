module shields_logic
  import game_pkg::*;
(
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic hit_shield, //from hit detector
    //from shields draw
    input logic hit_active,
    input logic [SHIELD_X_SECTIONS_BITS-1:0] cur_col,
    input logic [SHIELD_Y_SECTIONS_BITS-1:0] cur_row,
    input logic [SHIELD_X_SECTIONS_BITS-1:0] hit_col,
    input logic [SHIELD_Y_SECTIONS_BITS-1:0] hit_row,
    //loading a new shield
    input logic load_shield,
    input logic signed [10:0] load_x,
    input logic signed [10:0] load_y,
    input logic [SHIELD_MAX_HP_BITS-1:0] load_hp,
    input logic [SHIELD_MASK_SIZE-1:0] shape_mask,
    //to shields draw
    output logic [SHIELD_MAX_HP_BITS-1:0] shield_hp,
    output logic [SHIELD_MAX_HP_BITS-1:0] max_hp,
    output logic signed [10:0] topLeftX,
    output logic signed [10:0] topLeftY
);

logic [SHIELD_MAX_HP_BITS-1:0] level_max_hp;
logic signed [10:0] x_pos;
logic signed [10:0] y_pos;
logic [SHIELD_MAX_HP_BITS-1:0] hp_matrix[SHIELD_ROWS][SHIELD_COLS];

always_ff @(posedge clk or negedge resetN) begin: shield_matrix_memory
    if(!resetN) begin
        x_pos <= '0;
        y_pos <= '0;
        level_max_hp <= '0;
        for (int r = 0; r < SHIELD_ROWS; r++)begin
            for (int c = 0; c < SHIELD_COLS; c++)
                hp_matrix[r][c] <= '0;
        end
    end else if(load_shield) begin
        x_pos <= load_x;
        y_pos <= load_y;
        level_max_hp <= load_hp;
        for (int r = 0; r < SHIELD_ROWS; r++)begin
            for (int c = 0; c < SHIELD_COLS; c++)
                hp_matrix[r][c] <= (shape_mask[(SHIELD_ROWS-r-1)*SHIELD_COLS + SHIELD_COLS-c-1] == 1'b1)?
                    load_hp: '0;
        end
    end else begin
        if (hit_shield && hit_active && (hp_matrix[hit_row][hit_col] > '0))
            hp_matrix[hit_row][hit_col] <= hp_matrix[hit_row][hit_col] - 1'b1;
    end
end

always_comb begin : draw_lookup
    topLeftX = x_pos;
    topLeftY = y_pos;
    shield_hp = hp_matrix[cur_row][cur_col];
    max_hp = level_max_hp;
end

endmodule
