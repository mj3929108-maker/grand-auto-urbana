extends Node

@export var characters: Array[Node3D] = []
@export var switch_ui_fade_speed: float = 2.0

var current_index: int = 0
var is_switching: bool = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_character") and not is_switching:
		var next_idx = (current_index + 1) % characters.size()
		switch_to_character(next_idx)

func switch_to_character(index: int) -> void:
	if index == current_index: return
	is_switching = true
	
	var old_char = characters[current_index]
	var new_char = characters[index]
	
	# 1. Disable old character input/physics
	old_char.set_process_input(false)
	if old_char.has_method("set_active"): old_char.set_active(false)
	
	# 2. Camera Animation (Simulating GTA Zoom Out/In)
	await zoom_camera_sequence(old_char.global_position, new_char.global_position)
	
	# 3. Enable new character
	current_index = index
	new_char.set_process_input(true)
	if new_char.has_method("set_active"): new_char.set_active(true)
	
	# 4. Update Camera Target
	get_viewport().get_camera_3d().global_position = new_char.global_position + Vector3(0, 10, 10)
	
	is_switching = false

func zoom_camera_sequence(start_pos: Vector3, end_pos: Vector3) -> void:
	var cam = get_viewport().get_camera_3d()
	var tween = create_tween().set_parallel(false)
	
	# Zoom Up
	tween.tween_property(cam, "global_position", start_pos + Vector3(0, 300, 0), 1.0).set_trans(Tween.TRANS_CUBIC)
	# Pan across map
	tween.tween_property(cam, "global_position", end_pos + Vector3(0, 300, 0), 1.5).set_trans(Tween.TRANS_LINEAR)
	# Zoom Down
	tween.tween_property(cam, "global_position", end_pos + Vector3(0, 2, 5), 1.0).set_trans(Tween.TRANS_CUBIC)
	
	await tween.finished
