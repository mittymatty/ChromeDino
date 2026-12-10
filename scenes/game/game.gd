extends Node2D

@export var basic_chunks: Array[PackedScene]

@onready var ground: Parallax2D = $Ground
@onready var obstacle_spawn_point: Marker2D = $ObstacleSpawnPoint
@onready var obstacles_container: Node2D = $ObstaclesContainer

@onready var cloud_spawn_point: Marker2D = $CloudSpawnPoint
@onready var clouds_container: Node2D = $CloudsContainer

@onready var spawn_obstacle_timeout: Timer = $SpawnObstacleTimeout
@onready var spawn_cloud_timeout: Timer = $SpawnCloudTimeout

@onready var dino: Dino = $Dino
@onready var dino_spawn: Marker2D = $DinoSpawn

const CLOUD = preload("uid://jkdlgp08b8mr")

func _ready() -> void:
	SignalBus.start_game.connect(start_game)
	SignalBus.hit_hazard.connect(dino_hurt)
	prepare_game()

func prepare_game () -> void:
	clear_obstacles()
	GameStatus.score = 0
	spawn_obstacle_timeout.wait_time = GameStatus.initial_obstacle_delay
	dino.position = dino_spawn.position

func start_game () -> void:
	prepare_game()
	GameStatus.current_dino_state = GameStatus.DINO_STATE.ALIVE
	spawn_obstacle_timeout.start()
	spawn_cloud_timeout.start()

func dino_hurt () -> void:
	spawn_obstacle_timeout.stop()
	spawn_cloud_timeout.stop()
	GameStatus.current_dino_state = GameStatus.DINO_STATE.DEAD

func _process(delta: float) -> void:
	if GameStatus.current_dino_state == GameStatus.DINO_STATE.ALIVE:
		#ground.autoscroll.x = GameStatus.movement_speed
		shift_obstacles(delta)
		GameStatus.score += GameStatus.score_per_sec * delta
	else:
		pass
		#ground.autoscroll.x = 0.0

func shift_obstacles(delta: float) -> void:
	for obstacle: Node2D in get_tree().get_nodes_in_group("obstacles"):
		obstacle.global_position.x += GameStatus.movement_speed * delta
	for cloud: Node2D in get_tree().get_nodes_in_group("clouds"):
		cloud.global_position.x += GameStatus.movement_speed * delta * 0.1
	ground.scroll_offset.x += GameStatus.movement_speed * delta

func clear_obstacles() -> void:
	for obstacle: Node2D in get_tree().get_nodes_in_group("obstacles"):
		obstacle.queue_free()

func _on_spawn_obstacle_timeout() -> void:
	spawn_obstacle_timeout.wait_time = randf_range(GameStatus.min_obstacle_interval,GameStatus.max_obstacle_interval)
	var new_chunk: Node2D = basic_chunks.pick_random().instantiate()
	new_chunk.global_position = obstacle_spawn_point.global_position
	obstacles_container.add_child(new_chunk)

func _on_spawn_cloud_timeout_timeout() -> void:
	spawn_cloud_timeout.wait_time = randf_range(4.0,8.0)
	var new_cloud: Node2D = CLOUD.instantiate()
	new_cloud.global_position = cloud_spawn_point.global_position + Vector2(0.0,randf_range(-10.0,10.0))
	clouds_container.add_child(new_cloud)
	
