class_name Dino extends CharacterBody2D

@onready var standing_hurtbox: Area2D = $StandingHurtbox
@onready var crouching_hurtbox: Area2D = $CrouchingHurtbox
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var gun_component: GunComponent = $GunComponent

@onready var launcher: Sprite2D = $Launcher

@onready var pickup_launcher_sound: AudioStreamPlayer2D = $PickupLauncherSound
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound
@onready var die_sound: AudioStreamPlayer2D = $DieSound

var last_frame_in_air: bool = false

const JUMP_VELOCITY = -350.0

signal jumped
signal landed

func animate () -> void:
	var dino_is_chill: bool = GameStatus.current_gameplay_state == GameStatus.GAMEPLAY_STATE.CLASSIC
	var decided_anim: String = "chill_run"  if dino_is_chill else "angry_run" # If nothing else changes it, we'll play this animation by default
	var is_dead: bool = GameStatus.current_dino_state == GameStatus.DINO_STATE.DEAD
	var is_crouching: bool = Input.is_action_pressed("Crouch") and is_on_floor() and !is_dead
	
	if !is_on_floor() or GameStatus.current_dino_state == GameStatus.DINO_STATE.IDLE: # Jumping and standing still have same animation
		decided_anim = "chill_still" if dino_is_chill else "angry_still"
	
	if is_crouching:
		decided_anim = "chill_crouch" if dino_is_chill else "angry_crouch"
	
	if is_dead: # Check last so that other anims can't override it
		decided_anim = "death"
	
	standing_hurtbox.monitoring = !is_crouching #Only one can be scanning for obstacles at a time this way
	crouching_hurtbox.monitoring = is_crouching
	
	if animated_sprite_2d.animation != decided_anim: # No need to tell it to play an animation it's already playing
		animated_sprite_2d.play(decided_anim)

func jump () -> void:
	var dead: bool = GameStatus.current_dino_state == GameStatus.DINO_STATE.DEAD
	if !dead and is_on_floor(): #Idle or alive
		velocity.y = JUMP_VELOCITY
		jump_sound.play()
	elif dead: # Is dead
		SignalBus.start_game.emit()
	jumped.emit()

func handle_gravity (delta: float) -> void:
	var dead: bool = GameStatus.current_dino_state == GameStatus.DINO_STATE.DEAD #to save time later
	
	if !is_on_floor() and !dead: # Can't fall after dying, because yes
		velocity += get_gravity() * delta
		last_frame_in_air = true

	elif last_frame_in_air and !dead: #Check if we've just landed
		landed.emit()
	
	elif dead: # Frozen in time
		velocity = Vector2.ZERO

func handle_gun (delta: float) -> void:
	var is_attack_held: bool = Input.is_action_just_pressed("Shoot")
	gun_component.handle_gun(delta, get_global_mouse_position(),is_attack_held and visible,false)

func _physics_process(delta: float) -> void: # Called basically very frame
	
	# Add the gravity.
	handle_gravity(delta)
	
	# Handle jump.
	if Input.is_action_just_pressed("Jump") and !Input.is_action_pressed("Crouch"): #Can't jump while holding crouch!
		jump()
	
	if GameStatus.current_gameplay_state == GameStatus.GAMEPLAY_STATE.COMBAT and GameStatus.current_dino_state != GameStatus.DINO_STATE.DEAD:
		handle_gun(delta)
	
	animate()
	move_and_slide()

func _ready() -> void:
	await jumped
	await landed
	# Waits to start the map scrolling until after we've jumped and landed.
	SignalBus.start_game.emit()
	# The UI also listens for this signal, and uses it to hide the "jump to start" message

func _on_hurtbox_area_entered(_area: Area2D) -> void:
	die_sound.play()
	SignalBus.hit_hazard.emit() # Basically the "death" signal. these hurtboxes can only detect obstacles, not the map


func _on_collection_box_area_entered(area: Area2D) -> void:
	if !area is UFO: # Cactus Launcher
		area.queue_free()
		launcher.visible = true
		GameStatus.current_gameplay_state = GameStatus.GAMEPLAY_STATE.COMBAT
		SignalBus.gamemode_changed.emit()
		pickup_launcher_sound.play()
	else: #It IS a UFO
		SignalBus.entered_ufo.emit()
		visible = false
