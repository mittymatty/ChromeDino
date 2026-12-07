extends Node2D
@export var ground: Parallax2D
@export var spawn_obstacle_timeout: Timer

func _process(_delta: float) -> void:
	ground.autoscroll.x = GameStatus.movement_speed

func _on_spawn_obstacle_timeout() -> void:
	spawn_obstacle_timeout.wait_time = randf_range(GameStatus.min_obstacle_interval,GameStatus.max_obstacle_interval)
	
