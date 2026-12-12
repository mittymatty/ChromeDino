class_name UFO extends Area2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func ufo_entered () -> void:
	animated_sprite_2d.play("loaded")
	await get_tree().create_timer(1.0).timeout
	SignalBus.add_camera_trauma.emit(0.5)
	animated_sprite_2d.play("liftoff")
	animation_player.play("liftoff")
	await animated_sprite_2d.animation_finished
	animated_sprite_2d.play("flying")
	animation_player.play("flying")
	await get_tree().create_timer(1.3).timeout
	SignalBus.add_camera_trauma.emit(0.5)
	await animation_player.animation_finished
	SignalBus.game_win.emit()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalBus.entered_ufo.connect(ufo_entered)
