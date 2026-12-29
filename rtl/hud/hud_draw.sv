module hud_draw
  import game_pkg::*;
(
    input logic clk,
    input logic resetN,
    input logic signed [10:0] pixelX,
    input logic signed [10:0] pixelY,
    input logic [19:0] score_bcd,
    input logic [2:0] player_lives,
    output logic hudDR,
    output logic [7:0] hudRGB
);

// Sprite ROM parameters
localparam int WIDTH_SCORE    = 8;
localparam int ADDR_WIDTH     = 12;
localparam int NUMWORDS_SCORE = 4096;

// HUD zone layout (derived from game_pkg SCREEN_W and BORDER_MARGIN)
localparam logic signed [10:0] HUD_Y_START       = 11'sd8;
localparam logic signed [10:0] HUD_HEIGHT        = 11'sd16;
localparam logic signed [10:0] HUD_Y_END         = HUD_Y_START + HUD_HEIGHT;       // 24
localparam logic signed [10:0] LABEL_W           = 11'sd96;
localparam logic signed [10:0] DIGIT_W           = 11'sd16;
localparam int                 NUM_DIGITS        = 5;
localparam logic signed [10:0] SCORE_DIGITS_W    = DIGIT_W * 11'sd5;               // 80
localparam logic signed [10:0] ZONE_GAP          = 11'sd8;

localparam logic signed [10:0] LIVES_TEXT_X      = 11'(BORDER_MARGIN);             // 32
localparam logic signed [10:0] LIVES_TEXT_X_END  = LIVES_TEXT_X + LABEL_W - 11'sd1;// 127
localparam logic signed [10:0] LIVES_SPRITE_X    = LIVES_TEXT_X + LABEL_W + ZONE_GAP; // 136

localparam logic signed [10:0] PLAYFIELD_RIGHT_X = 11'(SCREEN_W - BORDER_MARGIN);  // 608
localparam logic signed [10:0] SCORE_DIGIT_X     = PLAYFIELD_RIGHT_X - SCORE_DIGITS_W; // 528
localparam logic signed [10:0] SCORE_DIGIT_X_END = SCORE_DIGIT_X + SCORE_DIGITS_W - 11'sd1; // 607
localparam logic signed [10:0] SCORE_TEXT_X      = SCORE_DIGIT_X - ZONE_GAP - LABEL_W; // 424
localparam logic signed [10:0] SCORE_TEXT_X_END  = SCORE_TEXT_X + LABEL_W - 11'sd1;// 519

logic signed [10:0] lives_end_x;
assign lives_end_x = LIVES_SPRITE_X + $signed({3'b0, player_lives, 5'b0});

logic [7:0] score_px, life_px, label_px, nextRGB;
logic [11:0] score_addr;
logic [6:0] life_addr;
logic [11:0] label_addr;
logic [3:0] cur_digit;
logic signed [10:0] rel_y, rel_score_x, rel_life_x, rel_label_x;
logic [3:0] score_x;
logic [3:0] shift_y;
logic [4:0] life_x;
logic label_sel;
logic [6:0] label_x;

typedef enum logic [2:0] {
    ZONE_SCORE_DIGIT,
    ZONE_SCORE_TEXT,
    ZONE_LIVES_SPRITE,
    ZONE_LIVES_TEXT,
    ZONE_EMPTY
} type_t;

type_t cur_draw;
type_t cur_draw_d;

assign rel_y       = pixelY - HUD_Y_START;
assign rel_score_x = pixelX - SCORE_DIGIT_X;
assign rel_life_x  = pixelX - LIVES_SPRITE_X;
assign rel_label_x = (cur_draw == ZONE_LIVES_TEXT) ? (pixelX - LIVES_TEXT_X) : (pixelX - SCORE_TEXT_X);

assign shift_y    = rel_y[3:0];
assign score_x    = rel_score_x[3:0];
assign score_addr = {cur_digit, shift_y, score_x};
assign life_x     = rel_life_x[4:0];
assign life_addr  = {shift_y[3:1], life_x[4:1]};
assign label_x    = rel_label_x[6:0];
assign label_sel  = (cur_draw == ZONE_LIVES_TEXT);
assign label_addr = {label_sel, shift_y[3:0], label_x[6:0]};
assign hudDR      = (hudRGB != TRANSPARENT);

sprite_rom #(
    .MIF_FILE("rtl/hud/digits.mif"),
    .WIDTH(WIDTH_SCORE),
    .ADDR_WIDTH(ADDR_WIDTH),
    .NUMWORDS(NUMWORDS_SCORE)
)u_score(
    .clk(clk),
    .address(score_addr),
    .q(score_px)
);

sprite_rom #(
    .MIF_FILE("rtl/hud/labels.mif"),
    .WIDTH(WIDTH_SCORE),
    .ADDR_WIDTH(ADDR_WIDTH),
    .NUMWORDS(NUMWORDS_SCORE)
)u_label(
    .clk(clk),
    .address(label_addr),
    .q(label_px)
);

sprite_rom #(
    .MIF_FILE("rtl/player/player_sprite.mif")
)u_life(
    .clk(clk),
    .address(life_addr),
    .q(life_px)
);

always_comb begin : zone_mux
    cur_draw = ZONE_EMPTY;
    if ((pixelY >= HUD_Y_START) && (pixelY < HUD_Y_END)) begin
        if ((LIVES_TEXT_X <= pixelX) && (LIVES_TEXT_X_END >= pixelX)) cur_draw = ZONE_LIVES_TEXT;
        if ((LIVES_SPRITE_X <= pixelX) && (lives_end_x > pixelX)) cur_draw = ZONE_LIVES_SPRITE;
        if ((SCORE_TEXT_X <= pixelX) && (SCORE_TEXT_X_END >= pixelX)) cur_draw = ZONE_SCORE_TEXT;
        if ((SCORE_DIGIT_X <= pixelX) && (SCORE_DIGIT_X_END >= pixelX)) cur_draw = ZONE_SCORE_DIGIT;
    end
end

always_comb begin : select_mux
    if (rel_score_x < DIGIT_W) cur_digit = score_bcd[19:16];
    else if (rel_score_x < (DIGIT_W * 11'sd2)) cur_digit = score_bcd[15:12];
    else if (rel_score_x < (DIGIT_W * 11'sd3)) cur_digit = score_bcd[11:8];
    else if (rel_score_x < (DIGIT_W * 11'sd4)) cur_digit = score_bcd[7:4];
    else cur_digit = score_bcd[3:0];

end

always_comb begin : rgb_mux
    case (cur_draw_d)
        ZONE_EMPTY : nextRGB = TRANSPARENT;
        ZONE_LIVES_SPRITE : nextRGB = life_px;
        ZONE_SCORE_DIGIT : nextRGB = score_px;
        ZONE_LIVES_TEXT, ZONE_SCORE_TEXT : nextRGB = label_px;
        default: nextRGB = TRANSPARENT;
    endcase
end

always_ff @(posedge clk or negedge resetN) begin : draw_delay
    if (!resetN) begin
        cur_draw_d <= ZONE_EMPTY;
        hudRGB <= TRANSPARENT;
    end else begin
        cur_draw_d <= cur_draw;
        hudRGB <= nextRGB;
    end
end

endmodule
