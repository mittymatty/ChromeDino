extends Control
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var game_over: Label = $MarginContainer/GameOver
@onready var score: Label = $MarginContainer/VBoxContainer/Score
@onready var jump_to_start: Label = $MarginContainer/JumpToStart

@onready var required_score_bar: TextureProgressBar = $MarginContainer/VBoxContainer/RequiredScoreBar

func _ready() -> void:
	SignalBus.start_game.connect(on_game_start)
	SignalBus.hit_hazard.connect(on_game_over)
	SignalBus.spawned_launcher.connect(on_spawned_launcher)
	SignalBus.gamemode_changed.connect(on_gamemode_changed)
	SignalBus.game_win.connect(Callable.create(animation_player,"play").bind("show_win"))
	required_score_bar.max_value = GameStatus.change_phase_score

func on_game_start () -> void:
	game_over.hide()
	animation_player.play("hide_jump_to_start") # Animation isn't visible after the first game start because the label is permanently hidden after your first death

func on_game_over () -> void:
	game_over.show()
	jump_to_start.hide()
	animation_player.play("show_game_over")

func on_spawned_launcher () -> void:
	animation_player.play("hide_required_score_bar")

func on_gamemode_changed () -> void:
	required_score_bar.tint_progress = Color("f2002b")
	required_score_bar.max_value = GameStatus.ufo_spawn_score
	animation_player.play_backwards("hide_required_score_bar")

func _process(_delta: float) -> void: # Update the score label every frame
	score.text = "SCORE: " + "%06d" % int(GameStatus.score)
	required_score_bar.value = GameStatus.score
