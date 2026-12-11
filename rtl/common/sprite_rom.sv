module sprite_rom #(
    parameter MIF_FILE = "",
    parameter int WIDTH = 8,
    parameter int ADDR_WIDTH = 7,
    parameter int NUMWORDS = 128
) (
    input logic clk,
    input logic [ADDR_WIDTH-1:0] address,
    output logic [WIDTH-1:0] q
);

  lpm_rom #(
      .LPM_WIDTH             (WIDTH),
      .LPM_WIDTHAD           (ADDR_WIDTH),
      .LPM_NUMWORDS          (NUMWORDS),
      .LPM_FILE              (MIF_FILE),
      .LPM_TYPE              ("LPM_ROM"),
      .LPM_ADDRESS_CONTROL   ("REGISTERED"),
      .LPM_OUTDATA           ("UNREGISTERED"),
      .AUTO_CARRY_CHAINS     ("ON"),
      .AUTO_CASCADE_BUFFERS  ("ON"),
      .INTENDED_DEVICE_FAMILY("Cyclone V")
  ) rom_inst (
      .address(address),
      .inclock(clk),
      .q      (q)
  );

endmodule
