module shields_logic #(
    parameter int MAX_HP_BITS = 2,  //2^2 = 4-1 >= 3
    parameter int X_SECTIONS_BITS = 2,  // 2^2 = 4
    parameter int Y_SECTIONS_BITS = 2
)(
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic hit_shield, //from hit detector
    //from shields draw
    input logic hit_active,
    input logic [X_SECTIONS_BITS-1:0] cur_col,
    input logic [Y_SECTIONS_BITS-1:0] cur_row,
    input logic [X_SECTIONS_BITS-1:0] hit_col,
    input logic [Y_SECTIONS_BITS-1:0] hit_row,
    //loading a new shield
    input logic load_shield,
    input logic signed [10:0] load_x,
    input logic signed [10:0] load_y,
    input logic [MAX_HP_BITS-1:0] load_hp,
    input logic [(1<<(X_SECTIONS_BITS+Y_SECTIONS_BITS))-1:0] shape_mask,
    //to shields draw
    output logic [MAX_HP_BITS-1:0] shield_hp,
    output logic [MAX_HP_BITS-1:0] max_hp,
    output logic signed [10:0] topLeftX,
    output logic signed [10:0] topLeftY
);

localparam int ROWS = 1 << Y_SECTIONS_BITS;
localparam int COLS = 1 << X_SECTIONS_BITS;
localparam int MASK_SIZE = ROWS*COLS;

logic [MAX_HP_BITS-1:0] level_max_hp;
logic signed [10:0] x_pos;
logic signed [10:0] y_pos;
logic [MAX_HP_BITS-1:0] hp_matrix[ROWS][COLS];

always_ff @(posedge clk or negedge resetN) begin: shield_matrix_memory
    if(!resetN) begin
        x_pos <= '0;
        y_pos <= '0;
        level_max_hp <= '0;
        for (int r = 0; r < ROWS; r++)begin
            for (int c = 0; c < COLS; c++)
                hp_matrix[r][c] <= '0;
        end
    end else if(load_shield) begin
        x_pos <= load_x[10:0];
        y_pos <= load_y[10:0];
        level_max_hp <= load_hp;
        for (int r = 0; r < ROWS; r++)begin
            for (int c = 0; c < COLS; c++)
                hp_matrix[r][c] <= (shape_mask[(ROWS-r-1)*COLS + COLS-c-1] == 1'b1)?
                    load_hp[MAX_HP_BITS-1:0]: '0;
        end
    end else begin
        if (hit_shield && hit_active && (hp_matrix[hit_row][hit_col] > '0))
            hp_matrix[hit_row][hit_col] <= hp_matrix[hit_row][hit_col] - 1'b1;
    end
end

always_comb begin : draw_lookup
    topLeftX = x_pos[10:0];
    topLeftY = y_pos[10:0];
    shield_hp = hp_matrix[cur_row][cur_col];
    max_hp = level_max_hp[MAX_HP_BITS-1:0];
end

endmodule
