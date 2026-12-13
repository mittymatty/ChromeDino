extends Node

enum GAMEPLAY_STATE {CLASSIC,COMBAT}
enum DINO_STATE {IDLE,ALIVE,DEAD}

var current_gameplay_state: GAMEPLAY_STATE = GAMEPLAY_STATE.CLASSIC
var current_dino_state: DINO_STATE = DINO_STATE.IDLE

var score: float = 0.0
var score_per_sec: float = 40.0
var change_phase_score: float = 1000.0 #1111.0
var ufo_spawn_score: float = 15000.0 #25000.0

var movement_speed: float = -185.0

var classic_mode_speed: float = -185.0
var combat_mode_speed: float = -235.0

var max_obstacle_interval: float = 2.0
var min_obstacle_interval: float = 0.75
var initial_obstacle_delay: float = 2.0
