module const_val #(
    parameter int WIDTH = 8,
    parameter logic [WIDTH-1:0] VALUE = '0
) (
    output unsigned [WIDTH-1:0] value
);

  assign value = VALUE;

endmodule
