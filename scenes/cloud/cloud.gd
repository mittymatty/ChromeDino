extends Sprite2D

@export var possible_sprites: Array[CompressedTexture2D]

func _ready() -> void:
	texture = possible_sprites.pick_random()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
