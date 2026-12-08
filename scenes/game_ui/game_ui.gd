extends Control
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var game_over: Label = $MarginContainer/GameOver
@onready var score: Label = $MarginContainer/Score

func _ready() -> void:
	SignalBus.start_game.connect(on_game_start)
	SignalBus.hit_hazard.connect(on_game_over)

func on_game_start () -> void:
	animation_player.play("hide_jump_to_start")

func on_game_over () -> void:
	animation_player.play("show_game_over")

func _process(_delta: float) -> void:
	score.text = "SCORE: " + "%08d" % GameStatus.score
