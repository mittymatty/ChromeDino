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
	
	if GameStatus.current_dino_state == GameStatus.DINO_STATE.DEAD:
		decided_anim = "death"
	
	if animated_sprite_2d.animation != decided_anim:
		animated_sprite_2d.play(decided_anim)

func jump () -> void:
	var dead: bool = GameStatus.current_dino_state == GameStatus.DINO_STATE.DEAD
	if !dead and is_on_floor(): #Idle or alive
		velocity.y = JUMP_VELOCITY
	elif dead: # Is dead
		SignalBus.start_game.emit()
	jumped.emit()

func handle_gravity (delta: float) -> void:
	var dead: bool = GameStatus.current_dino_state == GameStatus.DINO_STATE.DEAD
	if !is_on_floor() and !dead:
		velocity += get_gravity() * delta
		last_frame_in_air = true
	elif last_frame_in_air and !dead:
		landed.emit()
	elif dead:
		velocity = Vector2.ZERO

func _physics_process(delta: float) -> void:
	# Add the gravity.
	handle_gravity(delta)
	
	# Handle jump.
	if Input.is_action_just_pressed("Jump"):
		jump()
	
	animate()
	move_and_slide()

func _ready() -> void:
	await jumped
	await landed
	SignalBus.start_game.emit()

func _on_hurtbox_area_entered(_area: Area2D) -> void:
	SignalBus.hit_hazard.emit()
