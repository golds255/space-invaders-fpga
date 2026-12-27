module background_draw
  import game_pkg::*;
(
    input logic clk,
    input logic resetN,
    input logic [10:0] pixelX,
    input logic [10:0] pixelY,
    output logic [7:0] backgroundRGB
);

  logic [16:0] address;
  logic [ 7:0] color;

  assign address = (pixelX < 11'(SCREEN_W) && pixelY < 11'(SCREEN_H))
    ? ({1'b0, pixelY[8:1], 8'b0} + {3'b0, pixelY[8:1], 6'b0} + {8'b0, pixelX[9:1]})
    : 17'd0;
  sprite_rom #(
      .MIF_FILE  ("rtl/vga/background.mif"),
      .WIDTH     (8),
      .ADDR_WIDTH(17),
      .NUMWORDS  (76800)
  ) rom_inst (
      .clk    (clk),
      .address(address),
      .q      (color)
  );

  always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
      backgroundRGB <= COLOR_BLACK;
    end else begin
      backgroundRGB <= color;
    end
  end

endmodule
