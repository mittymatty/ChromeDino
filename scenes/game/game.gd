extends Node2D

@export var basic_chunks: Array[PackedScene]

@onready var ground: Parallax2D = $Ground
@onready var obstacle_spawn_point: Marker2D = $ObstacleSpawnPoint
@onready var obstacles_container: Node2D = $ObstaclesContainer
@onready var spawn_obstacle_timeout: Timer = $SpawnObstacleTimeout

@onready var dino: Dino = $Dino
@onready var dino_spawn: Marker2D = $DinoSpawn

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

func dino_hurt () -> void:
	GameStatus.current_dino_state = GameStatus.DINO_STATE.DEAD

func _process(delta: float) -> void:
	if GameStatus.current_dino_state == GameStatus.DINO_STATE.ALIVE:
		ground.autoscroll.x = GameStatus.movement_speed
		shift_obstacles()
		GameStatus.score += int(delta * 60)
	else:
		ground.autoscroll.x = 0.0

func shift_obstacles() -> void:
	for obstacle: Node2D in get_tree().get_nodes_in_group("obstacles"):
		obstacle.global_position.x += GameStatus.movement_speed * .0165

func clear_obstacles() -> void:
	for obstacle: Node2D in get_tree().get_nodes_in_group("obstacles"):
		obstacle.queue_free()

func _on_spawn_obstacle_timeout() -> void:
	spawn_obstacle_timeout.wait_time = randf_range(GameStatus.min_obstacle_interval,GameStatus.max_obstacle_interval)
	var new_chunk: Node2D = basic_chunks.pick_random().instantiate()
	new_chunk.global_position = obstacle_spawn_point.global_position
	obstacles_container.add_child(new_chunk)
