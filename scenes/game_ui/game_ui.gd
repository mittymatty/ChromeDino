extends Control
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var game_over: Label = $MarginContainer/GameOver
@onready var score: Label = $MarginContainer/Score
@onready var jump_to_start: Label = $MarginContainer/JumpToStart

func _ready() -> void:
	SignalBus.start_game.connect(on_game_start)
	SignalBus.hit_hazard.connect(on_game_over)

func on_game_start () -> void:
	game_over.hide()
	animation_player.play("hide_jump_to_start")

func on_game_over () -> void:
	game_over.show()
	jump_to_start.hide()
	animation_player.play("show_game_over")

func _process(_delta: float) -> void:
	score.text = "SCORE: " + "%08d" % GameStatus.score
