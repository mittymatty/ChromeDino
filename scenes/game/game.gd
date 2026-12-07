extends Node2D

@export var basic_chunks: Array[PackedScene]

@onready var ground: Parallax2D = $Ground
@onready var obstacle_spawn_point: Marker2D = $ObstacleSpawnPoint
@onready var obstacles_container: Node2D = $ObstaclesContainer
@onready var spawn_obstacle_timeout: Timer = $SpawnObstacleTimeout


func _process(_delta: float) -> void:
	ground.autoscroll.x = GameStatus.movement_speed
	shift_obstacles()

func shift_obstacles() -> void:
	for obstacle: Node2D in get_tree().get_nodes_in_group("obstacles"):
		obstacle.global_position.x += GameStatus.movement_speed * .0165

func _on_spawn_obstacle_timeout() -> void:
	spawn_obstacle_timeout.wait_time = randf_range(GameStatus.min_obstacle_interval,GameStatus.max_obstacle_interval)
	var new_chunk: Node2D = basic_chunks.pick_random().instantiate()
	new_chunk.global_position = obstacle_spawn_point.global_position
	obstacles_container.add_child(new_chunk)
