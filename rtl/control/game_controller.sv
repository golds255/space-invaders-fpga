module game_controller (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,  // short pulse every start of frame 30Hz
    input logic drawing_request_smiley,
    input logic drawing_request_number,
    output logic collision,  // active in case of collision between two objects
    output logic SingleHitPulse  // critical code, generating A single pulse in a frame
);

  logic flag ; // a semaphore to set the output only once per frame regardless of number of collisions
  logic collision_smiley_number;  // collision between Smiley and number - is not output

  assign collision_smiley_number = (drawing_request_smiley && drawing_request_number);

  always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
      flag <= 1'b0;
      SingleHitPulse <= 1'b0;
    end else begin
      SingleHitPulse <= 1'b0;  // default
      if (startOfFrame) flag <= 1'b0;  // reset for next time
      if (collision_smiley_number && (flag == 1'b0)) begin
        flag <= 1'b1;  // to enter only once
        SingleHitPulse <= 1'b1;
      end
    end
  end

endmodule
