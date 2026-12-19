package game_pkg;

  // Shared Types
  typedef enum logic [1:0] {
    SQUID   = 2'd0,
    CRAB    = 2'd1,
    OCTOPUS = 2'd2,
    EXPLODE = 2'd3
  } alien_type_t;

  typedef enum logic [1:0] {
    ST_TITLE,
    ST_PLAY,
    ST_WIN,
    ST_GAMEOVER
  } game_state_t;

  typedef struct packed {
    logic               active;
    alien_type_t        m_type;  // SQUID=0, CRAB=1, OCTOPUS=2
    logic signed [10:0] x;
    logic signed [10:0] y;
    logic signed [2:0]  vx;      // Horizontal step per frame (optional)
  } missile_t;

  // Screen & Playfield Geometry
  localparam int         SCREEN_W           = 640;
  localparam int         SCREEN_H           = 480;
  localparam int         BORDER_MARGIN      = 32;
  localparam int         PLAYFIELD_BOTTOM_Y = 400;

  // Alien Grid Dimensions
  localparam int         ALIEN_ROWS         = 5;
  localparam int         ALIEN_COLS         = 11;
  localparam int         ALIEN_CELL_W       = 32;
  localparam int         ALIEN_CELL_H       = 32;
  localparam int         ALIEN_SPRITE_H     = 16;

  // Alien Missile Dimensions
  localparam int         ALIEN_MISSILE_W    = 8;
  localparam int         ALIEN_MISSILE_H    = 16;

  // Video & Color Palette
  localparam logic [7:0] TRANSPARENT        = 8'hFF;
  localparam logic [7:0] COLOR_BLACK        = 8'h00;
  localparam logic [7:0] COLOR_WHITE        = 8'hFE;
  localparam logic [7:0] COLOR_MAGENTA      = 8'hE2;  // Squid
  localparam logic [7:0] COLOR_CYAN         = 8'h1F;  // Crab
  localparam logic [7:0] COLOR_YELLOW       = 8'hFC;  // Octopus

endpackage
