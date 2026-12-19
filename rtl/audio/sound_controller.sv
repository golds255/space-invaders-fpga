module sound_controller (
    input logic clk,
    input logic resetN,
    input logic startOfFrame,
    input logic alien_anim,  // From ALIENS_BLOCK
    input logic p_missile_active,  // FROM PLAYER_MISSILE_BLOCK
    output logic [3:0] tone,
    output logic [2:0] octave,
    output logic EnableSoundOut
);

  logic alien_anim_d;
  logic alien_step_pulse;
  logic [1:0] march_idx;
  logic [3:0] march_timer;

  logic p_missile_active_d;
  logic shoot_pulse;
  logic [3:0] shoot_timer;

  always_ff @(posedge clk or negedge resetN) begin : sound_seq
    if (!resetN) begin
      alien_anim_d       <= 1'b0;
      p_missile_active_d <= 1'b0;
      march_idx          <= 2'd3;
      march_timer        <= 4'd0;
      shoot_timer        <= 4'd0;
    end else begin
      alien_anim_d <= alien_anim;
      p_missile_active_d <= p_missile_active;

      // Marching
      if (alien_step_pulse) begin
        march_idx   <= march_idx + 2'd1;  // Overflows every 4 beats
        march_timer <= 4'd10;  // Controls note length
      end else if (startOfFrame) begin
        if (march_timer > 4'd0) march_timer <= march_timer - 4'd1;
      end

      // Player laser
      if (shoot_pulse) shoot_timer <= 4'd8;
      else if (startOfFrame && shoot_timer > 4'd0) shoot_timer <= shoot_timer - 4'd1;
    end
  end

  always_comb begin : sound_comb
    alien_step_pulse = alien_anim ^ alien_anim_d;  // Pulse on animation toggle
    shoot_pulse      = p_missile_active && !p_missile_active_d;

    // Defaults
    tone             = 4'd0;
    octave           = 3'd2;
    EnableSoundOut   = 1'b0;

    if (shoot_timer > 4'd0) begin
      // Player laser sweep
      tone = shoot_timer + 4'd3;
      octave = 3'd5;
      EnableSoundOut = 1'b1;
    end else if (march_timer > 4'd0) begin
      // Descending bass notes - alien march
      octave = 3'd3;
      EnableSoundOut = 1'b1;
      case (march_idx)
        2'd0:    tone = 4'd5;  // F
        2'd1:    tone = 4'd4;  // E
        2'd2:    tone = 4'd3;  // D#
        2'd3:    tone = 4'd2;  // D
        default: tone = 4'd0;
      endcase
    end
  end

endmodule
