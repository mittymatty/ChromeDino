class_name EnemyDino extends Area2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func die () -> void: #Called by the explosion node on contact with an enemy
	animation_player.play("die")
