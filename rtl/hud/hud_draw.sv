module hud_draw (
    input logic clk,
    input logic resetN,
    input logic signed [10:0] pixelX,
    input logic signed [10:0] pixelY,
    input logic [19:0] score_bcd,
    input logic [2:0] player_lives,
    output logic hudDR,
    output logic [7:0] hudRGB
);

localparam logic [7:0] TRANSPARENT = 8'hFF;
localparam int WIDTH_SCORE = 8;
localparam int ADDR_WIDTH = 12;
localparam int NUMWORDS_SCORE = 4096;
localparam logic signed [10:0] SCORE_OFFSET = 11'sd 528;

logic signed [10:0] lives_end_x;
assign lives_end_x = 11'sd136 + ($signed({3'b0, player_lives, 5'b0}));

logic [7:0] score_px, life_px, label_px, nextRGB;
logic [11:0] score_addr;
logic [6:0] life_addr;
logic [11:0] label_addr;
logic [3:0] cur_digit;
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

assign shift_y = pixelY - 11'sd8;
assign score_x = pixelX - SCORE_OFFSET;
assign score_addr = {cur_digit, shift_y, score_x};
assign life_x = pixelX - 11'sd136;
assign life_addr = {shift_y[3:1], life_x[4:1]};
assign label_x = (cur_draw == ZONE_LIVES_TEXT)? (pixelX - 11'sd32) : (pixelX - 11'sd424) ;
assign label_sel = (cur_draw == ZONE_LIVES_TEXT);
assign label_addr = {label_sel, shift_y[3:0], label_x[6:0]};
assign hudDR = (hudRGB != TRANSPARENT);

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
    if ((pixelY >= 11'sd8) && (pixelY < 11'sd24)) begin
        if ((11'sd32<=pixelX)&&(11'sd127>=pixelX)) cur_draw = ZONE_LIVES_TEXT;
        if ((11'sd136<=pixelX)&&((lives_end_x > pixelX))) cur_draw = ZONE_LIVES_SPRITE;
        if ((11'sd424<=pixelX)&&((11'sd519 >= pixelX))) cur_draw = ZONE_SCORE_TEXT;
        if ((11'sd528<=pixelX)&&((11'sd607 >= pixelX))) cur_draw = ZONE_SCORE_DIGIT;
    end
end

always_comb begin : select_mux
    if ((pixelX - SCORE_OFFSET) < 11'sd16) cur_digit = score_bcd[19:16];
    else if ((pixelX - SCORE_OFFSET) < 11'sd32) cur_digit = score_bcd[15:12];
    else if ((pixelX - SCORE_OFFSET) < 11'sd48) cur_digit = score_bcd[11:8];
    else if ((pixelX - SCORE_OFFSET) < 11'sd64) cur_digit = score_bcd[7:4];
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
