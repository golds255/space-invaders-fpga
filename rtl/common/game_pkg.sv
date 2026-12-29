package game_pkg;

  // Shared Types
  typedef enum logic [1:0] {
    SQUID   = 2'd0,
    CRAB    = 2'd1,
    OCTOPUS = 2'd2,
    EXPLODE = 2'd3
  } alien_type_t;

  typedef enum logic [2:0] {
    ST_TITLE,
    ST_PLAY,
    ST_PAUSE,
    ST_PLAYER_HIT,
    ST_ROUND_CLEAR,
    ST_GAMEOVER,
    ST_WIN
  } game_state_t;

  typedef struct packed {
    logic               active;
    alien_type_t        m_type;  // SQUID=0, CRAB=1, OCTOPUS=2
    logic signed [10:0] x;
    logic signed [10:0] y;
    logic signed [2:0]  vx;      // Horizontal step per frame (optional)
  } missile_t;

  // Screen & Playfield Geometry
  localparam int          SCREEN_W           = 640;
  localparam int          SCREEN_H           = 480;
  localparam int          BORDER_MARGIN      = 32;
  localparam int          PLAYFIELD_BOTTOM_Y = 400;

  // Alien Grid Dimensions
  localparam int          ALIEN_ROWS         = 5;
  localparam int          ALIEN_COLS         = 11;
  localparam int          ALIEN_CELL_W       = 32;
  localparam int          ALIEN_CELL_H       = 32;
  localparam int          ALIEN_SPRITE_H     = 16;

  // Alien Missile Dimensions
  localparam int          ALIEN_MISSILE_W    = 8;
  localparam int          ALIEN_MISSILE_H    = 16;

  // Player Dimensions
  localparam int          PLAYER_W           = 32;
  localparam int          PLAYER_H           = 16;

  // Player Bounds & Starting Position
  localparam int          X_MIN              = BORDER_MARGIN;
  localparam int          X_MAX              = SCREEN_W - BORDER_MARGIN - PLAYER_W;
  localparam int          INITIAL_X          = (SCREEN_W - PLAYER_W) / 2;
  localparam int          FIXED_Y            = SCREEN_H - 20 - PLAYER_H;

  // Player Missile Dimensions
  localparam int          PLAYER_MISSILE_W   = 2;
  localparam int          PLAYER_MISSILE_H   = 8;

  // Shield Capacity & Dimensions
  localparam int          SHIELD_MAX_SHIELDS_BITS = 3;                               // Up to 8 shields
  localparam int          SHIELD_MAX_SHIELDS      = 1 << SHIELD_MAX_SHIELDS_BITS;    // 8
  localparam int          SHIELD_MAX_HP_BITS      = 3;                               // Up to 7 HP per tile
  localparam int          SHIELD_X_SECTIONS_BITS  = 3;                               // 8 cols per shield
  localparam int          SHIELD_Y_SECTIONS_BITS  = 2;                               // 4 rows per shield
  localparam int          SHIELD_COLS             = 1 << SHIELD_X_SECTIONS_BITS;     // 8
  localparam int          SHIELD_ROWS             = 1 << SHIELD_Y_SECTIONS_BITS;     // 4
  localparam int          SHIELD_MASK_SIZE        = SHIELD_COLS * SHIELD_ROWS;       // 32 bits

  // Video & Color Palette
  localparam logic [ 7:0] TRANSPARENT        = 8'hFF;
  localparam logic [ 7:0] COLOR_BLACK        = 8'h00;
  localparam logic [ 7:0] COLOR_WHITE        = 8'hFE;
  localparam logic [ 7:0] COLOR_MAGENTA      = 8'hE2;                                // Squid
  localparam logic [ 7:0] COLOR_CYAN         = 8'h1F;                                // Crab
  localparam logic [ 7:0] COLOR_YELLOW       = 8'hFC;                                // Octopus

  // Score Points
  localparam logic [15:0] SQUID_PTS          = 30;
  localparam logic [15:0] CRAB_PTS           = 20;
  localparam logic [15:0] OCTOPUS_PTS        = 10;
  localparam logic [15:0] WAVE_CLEAR_BONUS   = 100;

  // Game Rules
  localparam logic [ 3:0] MAX_ROUNDS         = 10;

endpackage
