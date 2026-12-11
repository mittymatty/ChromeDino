extends EnemyDino

var speed: float = -200.0
@onready var animated_sprite_2d: AnimatedSprite2D = $Visuals/AnimatedSprite2D

func _process(delta: float) -> void:
	if GameStatus.current_dino_state == GameStatus.DINO_STATE.ALIVE:
		animated_sprite_2d.play("run")
		global_position.x += speed * delta
	else:
		animated_sprite_2d.stop()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("cacti"):
		area.destroy()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
