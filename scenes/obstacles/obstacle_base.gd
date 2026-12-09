class_name Obstacle extends Area2D

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free() # Deletes itself once off screen.
