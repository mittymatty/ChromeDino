extends Sprite2D

func _process(_delta: float) -> void:
	var in_combat: bool = GameStatus.current_gameplay_state == GameStatus.GAMEPLAY_STATE.COMBAT
	global_position = get_global_mouse_position()
	visible = in_combat
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if in_combat else Input.MOUSE_MODE_VISIBLE
