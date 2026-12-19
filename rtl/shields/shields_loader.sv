module shields_loader (
    input logic clk,
    input logic resetN,
    output logic load_shield,
    output logic [1:0] load_idx,
    output logic signed [10:0] load_x,
    output logic signed [10:0] load_y,
    output logic [1:0] load_hp,
    output logic [15:0] shape_mask
);

localparam logic [15:0] DEFAULT_SHAPE = 16'b0110_1111_1111_1001;
localparam logic [3:0] SHIELDS_ARR = 4'b1111; // shields arrangement: 1 1 1 1
localparam logic [1:0] SHIELDS_NUM = 2'd3; //4 shields (3+1)
localparam logic [1:0] SHIELDS_HP = 2'd3;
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
logic [1:0] shield_idx;

always_ff @(posedge clk or negedge resetN) begin : shields_load_fsm
    if (!resetN) begin
        state <= ST_DELAY;
        shield_idx <= 2'b0;
    end else begin
        case(state)
            ST_DELAY: begin
                state <= ST_LOAD;
                shield_idx <= 2'b0;
            end
            ST_LOAD: begin
                if (shield_idx == SHIELDS_NUM)
                    state <= ST_IDLE;
                else shield_idx <= shield_idx + 2'b01;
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
    shape_mask = (SHIELDS_ARR[3-shield_idx])? DEFAULT_SHAPE: 16'd0;

    case (shield_idx)
        2'd0: load_x = SHIELD_0X;
        2'd1: load_x = SHIELD_1X;
        2'd2: load_x = SHIELD_2X;
        2'd3: load_x = SHIELD_3X;
        default: load_x = 11'sd0;
    endcase
end

endmodule
