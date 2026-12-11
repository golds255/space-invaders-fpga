module video_mux (
    input logic clk,
    input logic resetN,
    input logic playerDR,
    input logic [7:0] playerRGB,
    input logic aliensDR,
    input logic [7:0] aliensRGB,
    input logic [7:0] backgroundRGB,
    output logic [7:0] RGBOut
);

  always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
      RGBOut <= 8'b0;
    end else begin
      if (playerDR == 1'b1) RGBOut <= playerRGB;
      else if (aliensDR == 1'b1) RGBOut <= aliensRGB;
      else RGBOut <= backgroundRGB;
    end
  end

endmodule
