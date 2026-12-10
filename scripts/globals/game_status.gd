extends Node

enum GAMEPLAY_STATE {CLASSIC, COMBAT}
enum DINO_STATE {IDLE,ALIVE,DEAD}

var current_gameplay_state: GAMEPLAY_STATE = GAMEPLAY_STATE.COMBAT
var current_dino_state: DINO_STATE = DINO_STATE.IDLE

var score: float = 0
var score_per_sec: float = 40.0
var change_phase_score: float = 1111.0

var movement_speed: float = -200.0

var max_obstacle_interval: float = 2.0
var min_obstacle_interval: float = 0.75
var initial_obstacle_delay: float = 2.0
