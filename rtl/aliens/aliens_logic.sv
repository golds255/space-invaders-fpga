module aliens_logic (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,  //short pulse every start of frame 30Hz 
    input logic collision,  // Collision of rockets with alien
    output logic signed [10:0] topLeftX,  // output the top left corner 
    output logic signed [10:0] topLeftY  // can be negative , if the object is partliy outside 
);



endmodule