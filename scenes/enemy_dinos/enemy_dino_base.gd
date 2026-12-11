class_name EnemyDino extends Area2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var dead: bool = false

func die () -> void: #Called by the explosion node on contact with an enemy
	dead = true
	animation_player.play("die")
