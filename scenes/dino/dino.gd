extends CharacterBody2D

@export var animated_sprite_2d: AnimatedSprite2D

const JUMP_VELOCITY = -350.0

func animate () -> void:
	var decided_anim: String = "chill_run"
	if !is_on_floor():
		decided_anim = "chill_still"
	
	if animated_sprite_2d.animation != decided_anim:
		animated_sprite_2d.play(decided_anim)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if !is_on_floor():
		velocity += get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	animate()
	move_and_slide()
