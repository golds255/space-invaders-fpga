module background_draw (
    input logic clk,
    input logic resetN,
    input logic [10:0] pixelX,
    input logic [10:0] pixelY,
    output logic [7:0] backgroundRGB
);

  localparam logic [7:0] COLOR_BLACK = 8'h00;

  always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
      backgroundRGB <= COLOR_BLACK;
    end else begin
      backgroundRGB <= COLOR_BLACK;  // current background place holder
    end
  end

endmodule
