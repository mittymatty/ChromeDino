class_name ShakeCamera2D extends Camera2D

@export_subgroup("Nodes")
@export var targets: Array[Node2D]

@export_subgroup("Shake Configuration")
@export var decay: float = 0.25  # How quickly the shaking stops [0, 1].
@export var max_trauma_offset: Vector2 = Vector2(10.0,10.0)  # Maximum hor/ver shake in pixels.
@export var max_roll: float = 0.1  # Maximum rotation in radians (use sparingly).

@export_subgroup("Multi-target Configuration")
@export var auto_zoom: bool = false
@export var zoom_speed = 3.0  # camera zoom lerp speed
@export var min_zoom = 2.0  # camera won't zoom closer than this
@export var max_zoom = 4.0  # camera won't zoom farther than this

var trauma_offset: Vector2 = Vector2.ZERO
var trauma: float = 0.0  # Current shake strength.
var trauma_power: int = 2  # Trauma exponent. Use [2, 3].

@onready var base_offset: Vector2 = offset
@onready var screen_size = get_viewport_rect().size

func add_trauma(amount):
	trauma = min(trauma + amount, 1.0)

func shake():
	var amount = pow(trauma, trauma_power)
	rotation = max_roll * amount * randi_range(-1, 1)
	trauma_offset.x = max_trauma_offset.x * amount * randi_range(-1, 1)
	trauma_offset.y = max_trauma_offset.y * amount * randi_range(-1, 1)

func get_average_position_of_targets () -> Vector2:
	var total: Vector2 = Vector2.ZERO
	for target: Node2D in targets:
		total += target.global_position
	return total / targets.size()

func get_necessary_zoom():
	var max_distance = get_max_player_distance()
	var zoom_level = abs(clamp(max_zoom - (max_distance / 150), min_zoom, max_zoom))
	return Vector2(zoom_level, zoom_level)

func get_max_player_distance():
	var max_distance = 0.0
	
	for target in targets:
		for control_target in targets:
			var distance = target.global_position.distance_to(control_target.global_position)
			
			if distance > max_distance:
				max_distance = distance
	return max_distance

func _process(delta):
	if targets.size() > 0:
		global_position = get_average_position_of_targets()
		if auto_zoom:
			zoom = get_necessary_zoom()
	if trauma:
		offset = base_offset + trauma_offset
		trauma = max(trauma - decay * delta, 0)
		shake()

func _ready():
	randomize()
	SignalBus.add_camera_trauma.connect(add_trauma)
	if !position_smoothing_enabled: return # Prevents the initial speedy camera pan
	position_smoothing_enabled = false
	global_position = targets.front().global_position if targets.front() else Vector2.ZERO
	await get_tree().create_timer(0.1).timeout
	position_smoothing_enabled = true
