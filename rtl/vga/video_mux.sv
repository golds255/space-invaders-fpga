module video_mux (
    input logic clk,
    input logic resetN,
    input logic playerDR,
    input logic [7:0] playerRGB,
    input logic p_missileDR,
    input logic [7:0] p_missileRGB,
    input logic a_missileDR,
    input logic [7:0] a_missileRGB,
    input logic aliensDR,
    input logic [7:0] aliensRGB,
    input logic shieldsDR,
    input logic [7:0] shieldsRGB,
    input logic hudDR,
    input logic [7:0] hudRGB,
    input logic [7:0] backgroundRGB,
    output logic [7:0] RGBOut
);

  always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
      RGBOut <= 8'b0;
    end else begin
      if (hudDR) RGBOut <= hudRGB;
      else if (playerDR) RGBOut <= playerRGB;
      else if (p_missileDR) RGBOut <= p_missileRGB;
      else if (a_missileDR) RGBOut <= a_missileRGB;
      else if (aliensDR) RGBOut <= aliensRGB;
      else if (shieldsDR) RGBOut <= shieldsRGB;
      else RGBOut <= backgroundRGB;
    end
  end

endmodule
