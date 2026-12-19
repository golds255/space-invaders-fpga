module aliens_missile_draw
  import game_pkg::*;
#(
    parameter int NUM_MISSILES = 8
) (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic signed [10:0] pixelX,
    input logic signed [10:0] pixelY,
    input missile_t [NUM_MISSILES-1:0] missiles,
    output logic [$clog2(NUM_MISSILES)-1:0] hit_slot,
    output logic drawingRequest,
    output logic [7:0] RGBout
);

  localparam int SLOT_W = $clog2(NUM_MISSILES);

  // 4x8 native sprites (scaled 2x -> 8x16 on screen), 2 animation frames per type
  localparam logic [0:7][0:3] SQUID_F0 = {
    4'b0110, 4'b0110, 4'b0110, 4'b1111, 4'b0110, 4'b0110, 4'b0110, 4'b0110
  };
  localparam logic [0:7][0:3] SQUID_F1 = {
    4'b0110, 4'b1111, 4'b0110, 4'b0110, 4'b0110, 4'b1111, 4'b0110, 4'b0110
  };
  localparam logic [0:7][0:3] CRAB_F0 = {
    4'b0100, 4'b1000, 4'b0100, 4'b0010, 4'b0100, 4'b1000, 4'b0100, 4'b0010
  };
  localparam logic [0:7][0:3] CRAB_F1 = {
    4'b0010, 4'b0100, 4'b1000, 4'b0100, 4'b0010, 4'b0100, 4'b1000, 4'b0100
  };
  localparam logic [0:7][0:3] OCTO_F0 = {
    4'b0100, 4'b0100, 4'b1110, 4'b0100, 4'b0100, 4'b0100, 4'b0100, 4'b0100
  };
  localparam logic [0:7][0:3] OCTO_F1 = {
    4'b0100, 4'b0100, 4'b0100, 4'b0100, 4'b0100, 4'b1110, 4'b0100, 4'b0100
  };

  // 2-frame animation toggle (flips every 8 frames)
  logic [3:0] anim_cnt;
  logic anim_frame;
  assign anim_frame = anim_cnt[3];

  always_ff @(posedge clk or negedge resetN) begin : anim_frame_counter
    if (!resetN) anim_cnt <= '0;
    else if (startOfFrame) anim_cnt <= anim_cnt + 4'd1;
  end

  // Check all active missile bounding boxes (lowest index wins)
  logic match_found;
  logic [SLOT_W-1:0] match_slot;
  alien_type_t match_type;
  logic [2:0] match_off_x;
  logic [3:0] match_off_y;

  always_comb begin : bounds_check
    match_found = 1'b0;
    match_slot  = '0;
    match_type  = SQUID;
    match_off_x = '0;
    match_off_y = '0;

    for (int i = NUM_MISSILES - 1; i >= 0; i--) begin
      if (missiles[i].active
       && (pixelX >= missiles[i].x)
        && (pixelX < (missiles[i].x + ALIEN_MISSILE_W))
         && (pixelY >= missiles[i].y)
          && (pixelY < (missiles[i].y + ALIEN_MISSILE_H))) begin
        match_found = 1'b1;
        match_slot  = SLOT_W'(i);
        match_type  = missiles[i].m_type;
        match_off_x = 3'(pixelX - missiles[i].x);
        match_off_y = 4'(pixelY - missiles[i].y);
      end
    end
  end

  // Stage 1 -> Stage 2 registers
  logic valid_s1;
  logic [SLOT_W-1:0] slot_s1;
  alien_type_t type_s1;
  logic [1:0] px_x_s1;
  logic [2:0] px_y_s1;

  // (Stage 2) sprite bitmap & color lookup
  logic [0:7][0:3] cur_sprite;
  logic [7:0] missile_color;
  logic pixel_on;

  always_comb begin : sprite_and_color
    case ({
      type_s1, anim_frame
    })
      {SQUID, 1'b0} :   cur_sprite = SQUID_F0;
      {SQUID, 1'b1} :   cur_sprite = SQUID_F1;
      {CRAB, 1'b0} :    cur_sprite = CRAB_F0;
      {CRAB, 1'b1} :    cur_sprite = CRAB_F1;
      {OCTOPUS, 1'b0} : cur_sprite = OCTO_F0;
      {OCTOPUS, 1'b1} : cur_sprite = OCTO_F1;
      default:          cur_sprite = '0;
    endcase

    case (type_s1)
      SQUID:   missile_color = COLOR_MAGENTA;
      CRAB:    missile_color = COLOR_CYAN;
      OCTOPUS: missile_color = COLOR_YELLOW;
      default: missile_color = COLOR_WHITE;
    endcase

    pixel_on = valid_s1 && cur_sprite[px_y_s1][px_x_s1];
  end

  // Pipeline: 2 cycles to RGBout/drawingRequest, +1 cycle to hit_slot for hit_detector
  logic [SLOT_W-1:0] draw_slot;

  always_ff @(posedge clk or negedge resetN) begin : draw_pipeline
    if (!resetN) begin
      valid_s1  <= 1'b0;
      slot_s1   <= '0;
      type_s1   <= SQUID;
      px_x_s1   <= '0;
      px_y_s1   <= '0;
      draw_slot <= '0;
      hit_slot  <= '0;
      RGBout    <= TRANSPARENT;
    end else begin
      // Stage 1: latch matched missile
      valid_s1  <= match_found;
      slot_s1   <= match_slot;
      type_s1   <= match_type;
      px_x_s1   <= match_off_x[2:1];
      px_y_s1   <= match_off_y[3:1];

      // Stage 2: output pixel & slot currently being drawn
      RGBout    <= pixel_on ? missile_color : TRANSPARENT;
      draw_slot <= slot_s1;

      // Stage 3: align hit_slot with hit_detector's 1-cycle registered hit_a_missile pulse
      hit_slot  <= draw_slot;
    end
  end

  assign drawingRequest = (RGBout != TRANSPARENT);

endmodule
