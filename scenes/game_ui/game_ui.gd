extends Control
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var game_over: Label = $MarginContainer/GameOver
@onready var score: Label = $MarginContainer/VBoxContainer/Score
@onready var jump_to_start: Label = $MarginContainer/JumpToStart
@onready var required_score_bar: TextureProgressBar = $MarginContainer/VBoxContainer/RequiredScoreBar

func _ready() -> void:
	SignalBus.start_game.connect(on_game_start)
	SignalBus.hit_hazard.connect(on_game_over)
	SignalBus.gamemode_changed.connect(Callable.create(animation_player,"play").bind("hide_required_score_bar"))
	SignalBus.game_win.connect(Callable.create(animation_player,"play").bind("show_win"))
	required_score_bar.max_value = GameStatus.change_phase_score

func on_game_start () -> void:
	game_over.hide()
	animation_player.play("hide_jump_to_start") # Animation isn't visible after the first game start because the label is permanently hidden after your first death

func on_game_over () -> void:
	game_over.show()
	jump_to_start.hide()
	animation_player.play("show_game_over")

func _process(_delta: float) -> void: # Update the score label every frame
	score.text = "SCORE: " + "%08d" % int(GameStatus.score)
	required_score_bar.value = GameStatus.score
