class_name Obstacle extends Area2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free() # Deletes itself once off screen.

func destroy () -> void:
	animation_player.play("destroy")
