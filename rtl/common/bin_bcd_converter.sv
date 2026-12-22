module bin_bcd_converter(
    input logic [15:0] binary,
    output logic [19:0] bcd
);

localparam int DIGITS = 5;

always_comb begin : converter
    bcd = '0;
    for (int i = 15; i >= 0; i--) begin
        for (int j = 0; j < DIGITS; j++) begin
            if (bcd[j*4 +: 4] >= 4'd5) bcd[j*4 +: 4] += 4'd3;
        end
        bcd = {bcd[18:0], binary[i]};
    end
end

endmodule
