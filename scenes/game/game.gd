extends Node2D

@export var basic_chunks: Array[PackedScene]
@export var combat_chunks: Array[PackedScene]

@onready var ground: Parallax2D = $Ground
@onready var mountains: Parallax2D = $Mountains
@onready var obstacles_container: Node2D = $ObstaclesContainer

@onready var clouds_container: Node2D = $CloudsContainer

@onready var spawn_obstacle_timeout: Timer = $SpawnObstacleTimeout
@onready var spawn_cloud_timeout: Timer = $SpawnCloudTimeout

@onready var dino: Dino = $Dino

@onready var obstacle_spawn_point: Marker2D = $Spawns/ObstacleSpawnPoint
@onready var stego_spawn_point_rear: Marker2D = $Spawns/StegoSpawnPointRear
@onready var stego_spawn_point_front: Marker2D = $Spawns/StegoSpawnPointFront
@onready var cloud_spawn_point: Marker2D = $Spawns/CloudSpawnPoint
@onready var dino_spawn: Marker2D = $Spawns/DinoSpawn

@onready var peace_music: AudioStreamPlayer = $PeaceMusic
@onready var combat_music: AudioStreamPlayer = $CombatMusic
@onready var score_sound: AudioStreamPlayer = $ScoreSound

const CLOUD = preload("uid://jkdlgp08b8mr")
const CACTI_LAUNCHER = preload("uid://b3ia6qsbdebxh")
const LANDED_UFO = preload("uid://d0ysx0y4fqcb2")

var can_present_ufo: bool = true

signal reached_needed_score

func _ready() -> void:
	SignalBus.start_game.connect(start_game)
	SignalBus.hit_hazard.connect(dino_hurt)
	SignalBus.enemy_defeated.connect(on_enemy_defeated)
	prepare_game()

func prepare_game () -> void:
	clear_obstacles()
	GameStatus.score = 0
	spawn_obstacle_timeout.wait_time = GameStatus.initial_obstacle_delay
	dino.position = dino_spawn.position

func start_game () -> void:
	prepare_game()
	GameStatus.current_dino_state = GameStatus.DINO_STATE.ALIVE
	
	if GameStatus.current_gameplay_state == GameStatus.GAMEPLAY_STATE.CLASSIC:
		peace_music.play()
		GameStatus.movement_speed = GameStatus.classic_mode_speed
	else:
		combat_music.play()
		GameStatus.movement_speed = GameStatus.combat_mode_speed
	
	spawn_obstacle_timeout.start()
	spawn_cloud_timeout.start()
	
	if GameStatus.current_gameplay_state == GameStatus.GAMEPLAY_STATE.CLASSIC:
		await reached_needed_score
		SignalBus.send_meteor.emit()
		spawn_obstacle_timeout.stop()
		kill_obstacles()
		present_cacti_launcher()
		await SignalBus.gamemode_changed
		enter_combat_phase()

func present_ufo () -> void:
	GameStatus.score_per_sec = 0.0
	spawn_obstacle_timeout.stop()
	kill_obstacles()
	var slow_down_tween: Tween = create_tween()
	slow_down_tween.tween_property(GameStatus, "movement_speed", -100.0, 3.0)
	await slow_down_tween.finished
	var new_ufo: Area2D = LANDED_UFO.instantiate()
	new_ufo.global_position = obstacle_spawn_point.global_position
	obstacles_container.add_child(new_ufo)
	await SignalBus.entered_ufo
	GameStatus.movement_speed = 0.0

func present_cacti_launcher () -> void:
	await get_tree().create_timer(4.0).timeout
	if GameStatus.current_dino_state != GameStatus.DINO_STATE.ALIVE : return
	var slow_down_tween: Tween = create_tween()
	slow_down_tween.tween_property(GameStatus, "movement_speed", -100.0, 3.0)
	await slow_down_tween.finished
	var cacti_launcher: Node2D = CACTI_LAUNCHER.instantiate()
	cacti_launcher.global_position = obstacle_spawn_point.global_position
	obstacles_container.add_child(cacti_launcher)
	SignalBus.spawned_launcher.emit()

func enter_combat_phase () -> void:
	var speed_up_tween: Tween = create_tween()
	speed_up_tween.tween_property(peace_music,"volume_db",-30.0,2.0)
	speed_up_tween.tween_property(GameStatus, "movement_speed", GameStatus.combat_mode_speed, 3.0)
	await speed_up_tween.finished
	
	spawn_obstacle_timeout.start()
	combat_music.play()

func on_enemy_defeated () -> void:
	score_sound.play()
	GameStatus.score += 300.0

func dino_hurt () -> void:
	spawn_obstacle_timeout.stop()
	spawn_cloud_timeout.stop()
	GameStatus.current_dino_state = GameStatus.DINO_STATE.DEAD
	peace_music.stop()
	combat_music.stop()

func _process(delta: float) -> void:
	if GameStatus.current_dino_state == GameStatus.DINO_STATE.ALIVE:
		shift_obstacles_and_map(delta)
		GameStatus.score += GameStatus.score_per_sec * delta
	
	if GameStatus.current_gameplay_state == GameStatus.GAMEPLAY_STATE.CLASSIC and GameStatus.score >= GameStatus.change_phase_score:
		reached_needed_score.emit()
	
	if GameStatus.score >= GameStatus.ufo_spawn_score and can_present_ufo:
		can_present_ufo = false
		present_ufo()

func shift_obstacles_and_map(delta: float) -> void:
	for obstacle: Node2D in get_tree().get_nodes_in_group("obstacles"):
			obstacle.global_position.x += GameStatus.movement_speed * delta
	
	for cloud: Node2D in get_tree().get_nodes_in_group("clouds"):
		cloud.global_position.x += GameStatus.movement_speed * delta * 0.25
	
	ground.scroll_offset.x += GameStatus.movement_speed * delta
	mountains.scroll_offset.x += GameStatus.movement_speed * delta * 0.1

func clear_obstacles() -> void:
	for obstacle: Node2D in get_tree().get_nodes_in_group("obstacles"):
		obstacle.queue_free()
	for enemy: Node2D in get_tree().get_nodes_in_group("enemy_dinos"):
		enemy.queue_free()

func kill_obstacles () -> void:
	for obstacle: Obstacle in get_tree().get_nodes_in_group("obstacles"):
		obstacle.destroy()
	for enemy: EnemyDino in get_tree().get_nodes_in_group("enemy_dinos"):
		enemy.die()

func _on_spawn_obstacle_timeout() -> void:
	spawn_obstacle_timeout.wait_time = randf_range(GameStatus.min_obstacle_interval,GameStatus.max_obstacle_interval)
	var new_chunk: Node2D = basic_chunks.pick_random().instantiate() if GameStatus.current_gameplay_state == GameStatus.GAMEPLAY_STATE.CLASSIC else combat_chunks.pick_random().instantiate()
	new_chunk.global_position = obstacle_spawn_point.global_position if !new_chunk is EnemyDino else (stego_spawn_point_rear.global_position if new_chunk.name == "Stegosaurus" else stego_spawn_point_front.global_position)
	obstacles_container.add_child(new_chunk)

func _on_spawn_cloud_timeout_timeout() -> void:
	spawn_cloud_timeout.wait_time = randf_range(4.0,8.0)
	var new_cloud: Node2D = CLOUD.instantiate()
	new_cloud.global_position = cloud_spawn_point.global_position + Vector2(0.0,randf_range(-10.0,10.0))
	clouds_container.add_child(new_cloud)
	
