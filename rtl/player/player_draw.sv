
module player_draw (
    input logic clk,
    input logic resetN,
    input logic [10:0] offsetX,  // offset from top left corner
    input logic [10:0] offsetY,
    input logic InsideRectangle,  // input that the pixel is within a bracket 
    output logic drawingRequest,  // output that the pixel should be dispalyed 
    output logic [7:0] RGBout
);

  // this is the divider used to access the right pixel 
  localparam int OBJECT_NUMBER_OF_Y_BITS = 4;  // 2^4 = 16 
  localparam int OBJECT_NUMBER_OF_X_BITS = 3;  // 2^3 = 8 
  localparam int ADDR_WIDTH = OBJECT_NUMBER_OF_X_BITS + OBJECT_NUMBER_OF_Y_BITS;  // 7 bits

  localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF;

  logic [ADDR_WIDTH-1:0] address;
  logic [7:0] color;

  assign address = {offsetY[3:1], offsetX[4:1]};  // Scaling sprite by x2

  lpm_rom #(
      .LPM_WIDTH             (8),
      .LPM_WIDTHAD           (ADDR_WIDTH),
      .LPM_NUMWORDS          (128),
      .LPM_FILE              ("rtl/player/player_sprite.mif"),
      .LPM_TYPE              ("LPM_ROM"),
      .LPM_ADDRESS_CONTROL   ("REGISTERED"),
      .LPM_OUTDATA           ("UNREGISTERED"),
      .AUTO_CARRY_CHAINS     ("ON"),
      .AUTO_CASCADE_BUFFERS  ("ON"),
      .INTENDED_DEVICE_FAMILY("Cyclone V")
  ) rom_inst (
      .address(address),
      .inclock(clk),
      .q      (color)
  );


  always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
      RGBout <= TRANSPARENT_ENCODING;
    end else begin
      RGBout <= TRANSPARENT_ENCODING;  // default  

      if (InsideRectangle == 1'b1) begin
        RGBout <= color;
      end
    end
  end

  assign drawingRequest = (RGBout != TRANSPARENT_ENCODING) ? 1'b1 : 1'b0;
endmodule
