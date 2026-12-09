extends Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:

	SignalBus.hit_hazard.connect(Callable.create(animated_sprite_2d,"stop")) # I could've connected a function, but this was faster.
