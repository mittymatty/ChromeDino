class_name Dino extends CharacterBody2D

@export var animated_sprite_2d: AnimatedSprite2D
var last_frame_in_air: bool = false

const JUMP_VELOCITY = -350.0

signal jumped
signal landed

func animate () -> void:
	var decided_anim: String = "chill_run"
	if !is_on_floor() or GameStatus.current_dino_state == GameStatus.DINO_STATE.IDLE:
		decided_anim = "chill_still"
	
	if animated_sprite_2d.animation != decided_anim:
		animated_sprite_2d.play(decided_anim)

func jump () -> void:
	velocity.y = JUMP_VELOCITY
	jumped.emit()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if !is_on_floor():
		velocity += get_gravity() * delta
		last_frame_in_air = true
	elif last_frame_in_air:
		landed.emit()
	
	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		jump()
	
	animate()
	move_and_slide()

func _ready() -> void:
	await jumped
	await landed
	SignalBus.start_game.emit()
