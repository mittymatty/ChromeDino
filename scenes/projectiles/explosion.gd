class_name Explosion extends Area2D

@onready var explosion: AudioStreamPlayer2D = $Explosion

func scan (_delta: float) -> void:
	for enemy: EnemyDino in get_overlapping_areas():
		if enemy.dead: continue
		enemy.die()
		SignalBus.enemy_defeated.emit()

func _physics_process(delta: float) -> void:
	scan(delta)

func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	SignalBus.add_camera_trauma.emit(0.1)
	queue_free()

func _ready() -> void:
	explosion.play()
	SignalBus.start_game.connect(Callable.create(self,"queue_free"))
