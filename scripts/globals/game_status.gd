extends Node

enum GAMEPLAY_STATE {CLASSIC, COMBAT}
enum DINO_STATE {IDLE,ALIVE,DEAD}

var current_gameplay_state: GAMEPLAY_STATE = GAMEPLAY_STATE.CLASSIC
var current_dino_state: DINO_STATE = DINO_STATE.ALIVE

var movement_speed: float = -160.0

var max_obstacle_interval: float = 2.0
var min_obstacle_interval: float = 1.0
