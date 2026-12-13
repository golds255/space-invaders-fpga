module aliens_draw (
    input logic clk,
    input logic resetN,
    // From bounding_box
    input logic [10:0] offsetX,
    input logic [10:0] offsetY,
    input logic in_bounds,
    // From aliens_logic
    input logic anim_frame,
    input logic cell_alive,
    input logic [1:0] cell_type,
    input logic [1:0] cell_color,
    // Combinational lookup back to aliens_logic
    output logic [2:0] cur_row,
    output logic [3:0] cur_col,
    // Pipelined hit coords back to aliens logic
    output logic [2:0] hit_row,
    output logic [3:0] hit_col,
    // Video outputs
    output logic drawingRequest,
    output logic [7:0] RGBout
);

  localparam logic [7:0] TRANSPARENT = 8'hFF;

  logic [7:0] squid0_px, squid1_px;
  logic [7:0] crab0_px, crab1_px;
  logic [7:0] octo0_px, octo1_px;
  logic [7:0] explode_px;

  logic [6:0] rom_addr;
  logic in_sprite_y;
  logic [7:0] rom_px, tint_rgb;
  logic valid_d, anim_d;
  logic [1:0] type_d, color_d;
  logic [2:0] row_d;
  logic [3:0] col_d;

  sprite_rom #(
      .MIF_FILE("rtl/aliens/squid-0.mif")
  ) u_squid0 (
      .clk(clk),
      .address(rom_addr),
      .q(squid0_px)
  );
  sprite_rom #(
      .MIF_FILE("rtl/aliens/squid-1.mif")
  ) u_squid1 (
      .clk(clk),
      .address(rom_addr),
      .q(squid1_px)
  );
  sprite_rom #(
      .MIF_FILE("rtl/aliens/crab-0.mif")
  ) u_crab0 (
      .clk(clk),
      .address(rom_addr),
      .q(crab0_px)
  );
  sprite_rom #(
      .MIF_FILE("rtl/aliens/crab-1.mif")
  ) u_crab1 (
      .clk(clk),
      .address(rom_addr),
      .q(crab1_px)
  );
  sprite_rom #(
      .MIF_FILE("rtl/aliens/octopus-0.mif")
  ) u_octo0 (
      .clk(clk),
      .address(rom_addr),
      .q(octo0_px)
  );
  sprite_rom #(
      .MIF_FILE("rtl/aliens/octopus-1.mif")
  ) u_octo1 (
      .clk(clk),
      .address(rom_addr),
      .q(octo1_px)
  );
  sprite_rom #(
      .MIF_FILE("rtl/aliens/alien_explosion.mif")
  ) u_explode (
      .clk(clk),
      .address(rom_addr),
      .q(explode_px)
  );

  assign cur_col = offsetX[8:5];
  assign cur_row = offsetY[7:5];
  assign in_sprite_y = ~offsetY[4];  // Splits cell halfway (sprite is 16px tall)
  assign rom_addr = {offsetY[3:1], offsetX[4:1]};

  always_comb begin : sprite_mux
    case ({
      type_d, anim_d
    })
      3'b000: rom_px = squid0_px;
      3'b001: rom_px = squid1_px;
      3'b010: rom_px = crab0_px;
      3'b011: rom_px = crab1_px;
      3'b100: rom_px = octo0_px;
      3'b101: rom_px = octo1_px;
      3'b110, 3'b111: rom_px = explode_px;
      default: rom_px = TRANSPARENT;
    endcase
  end

  always_comb begin : color_palette
    case (color_d)
      2'd0:    tint_rgb = 8'hE2;
      2'd1:    tint_rgb = 8'h1F;
      2'd2:    tint_rgb = 8'hFC;
      default: tint_rgb = 8'hFE;
    endcase
  end

  always_ff @(posedge clk or negedge resetN) begin : draw_pipeline
    if (!resetN) begin
      valid_d <= 1'b0;
      type_d  <= 2'd0;
      color_d <= 2'd0;
      anim_d  <= 1'b0;
      row_d   <= 3'd0;
      col_d   <= 4'd0;
      hit_row <= 3'd0;
      hit_col <= 4'd0;
      RGBout  <= TRANSPARENT;
    end else begin
      // Delaying by 1 clk cycle
      valid_d <= (in_bounds && in_sprite_y && cell_alive);
      type_d  <= cell_type;
      color_d <= cell_color;
      anim_d  <= anim_frame;
      row_d   <= cur_row;
      col_d   <= cur_col;

      // Pushing delayed output
      hit_row <= row_d;
      hit_col <= col_d;
      RGBout  <= (valid_d && (rom_px != TRANSPARENT)) ? tint_rgb : TRANSPARENT;
    end
  end

  assign drawingRequest = (RGBout != TRANSPARENT);

endmodule
