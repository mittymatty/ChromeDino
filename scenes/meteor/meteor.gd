extends Node2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalBus.send_meteor.connect(Callable.create(animation_player,"play").bind("crash_land"))

func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	SignalBus.add_camera_trauma.emit(10.0)
