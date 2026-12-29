module shields_loader
  import game_pkg::*;
(
    input logic clk,
    input logic resetN,
    output logic load_shield,
    output logic [2:0] load_idx,     // SHIELD_MAX_SHIELDS_BITS = 3 (plain literal for Quartus .bsf)
    output logic signed [10:0] load_x,
    output logic signed [10:0] load_y,
    output logic [2:0] load_hp,      // SHIELD_MAX_HP_BITS = 3 (plain literal for Quartus .bsf)
    output logic [31:0] shape_mask   // SHIELD_MASK_SIZE = 32 (plain literal for Quartus .bsf)
);

localparam logic [SHIELD_MASK_SIZE-1:0]        DEFAULT_SHAPE = 32'b0110_0000_1111_0000_1111_0000_1001_0000;
localparam logic [SHIELD_MAX_SHIELDS-1:0]      SHIELDS_ARR   = 8'b1111_0000; // 4 active shields at idx 0..3
localparam logic [SHIELD_MAX_SHIELDS_BITS-1:0] SHIELDS_NUM   = 3'd3;       // 4 shields (3+1)
localparam logic [SHIELD_MAX_HP_BITS-1:0]      SHIELDS_HP    = 3'd3;
localparam logic signed [10:0] SHIELDS_Y = 11'sd350;
localparam logic signed [10:0] SHIELD_0X = 11'sd48;
localparam logic signed [10:0] SHIELD_1X = 11'sd208;
localparam logic signed [10:0] SHIELD_2X = 11'sd368;
localparam logic signed [10:0] SHIELD_3X = 11'sd527;

typedef enum logic [1:0] {
    ST_DELAY,
    ST_LOAD,
    ST_IDLE
} shields_state_t;

shields_state_t state;
logic [SHIELD_MAX_SHIELDS_BITS-1:0] shield_idx;

always_ff @(posedge clk or negedge resetN) begin : shields_load_fsm
    if (!resetN) begin
        state <= ST_DELAY;
        shield_idx <= '0;
    end else begin
        case(state)
            ST_DELAY: begin
                state <= ST_LOAD;
                shield_idx <= '0;
            end
            ST_LOAD: begin
                if (shield_idx == SHIELDS_NUM)
                    state <= ST_IDLE;
                else shield_idx <= shield_idx + 1'b1;
            end
            ST_IDLE: begin
                state <= ST_IDLE;
            end
            default: begin
                state <= ST_IDLE;
            end
        endcase
    end
end

always_comb begin : set_outputs
    load_shield = (state == ST_LOAD);
    load_idx = shield_idx;
    load_y = SHIELDS_Y;
    load_hp = SHIELDS_HP;
    shape_mask = (SHIELDS_ARR[SHIELD_MAX_SHIELDS-1-shield_idx])? DEFAULT_SHAPE: '0;

    case (shield_idx)
        3'd0: load_x = SHIELD_0X;
        3'd1: load_x = SHIELD_1X;
        3'd2: load_x = SHIELD_2X;
        3'd3: load_x = SHIELD_3X;
        default: load_x = 11'sd0;
    endcase
end

endmodule
