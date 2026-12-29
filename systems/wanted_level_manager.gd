extends Node

signal wanted_level_changed(new_level: int)
signal arrest_started
signal escape_status_changed(is_escaping: bool)

@export var current_wanted_level: int = 0
@export var max_wanted_level: int = 5
@export var evasion_time_required: float = 30.0

var crimes_committed: float = 0.0
var is_in_pursuit: bool = false
var evasion_timer: float = 0.0
var police_spawn_interval: float = 5.0
var last_spawn_time: float = 0.0

func _process(delta: float) -> void:
	if current_wanted_level > 0:
		update_evasion_logic(delta)
		manage_police_deployment(delta)

func add_crime_score(points: float) -> void:
	crimes_committed += points
	var old_level = current_wanted_level
	
	if crimes_committed >= 100: current_wanted_level = 5
	elif crimes_committed >= 70: current_wanted_level = 4
	elif crimes_committed >= 40: current_wanted_level = 3
	elif crimes_committed >= 20: current_wanted_level = 2
	elif crimes_committed >= 5: current_wanted_level = 1
	
	if old_level != current_wanted_level:
		wanted_level_changed.emit(current_wanted_level)
		evasion_timer = 0.0
		is_in_pursuit = true

func update_evasion_logic(delta: float) -> void:
	if not is_player_seen_by_police():
		evasion_timer += delta
		if evasion_timer >= evasion_time_required:
			clear_wanted_level()
	else:
		evasion_timer = 0.0

func is_player_seen_by_police() -> bool:
	# Logic to determine if any police NPC has line of sight
	var police_units = get_tree().get_nodes_in_group("police_units")
	for unit in police_units:
		if unit.has_method("can_see_player") and unit.can_see_player():
			return true
	return false

func manage_police_deployment(delta: float) -> void:
	last_spawn_time += delta
	var cooldown = police_spawn_interval / float(current_wanted_level)
	if last_spawn_time >= cooldown:
		last_spawn_time = 0.0
		spawn_police_unit()

func spawn_police_unit() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player: return
	
	var spawn_pos = player.global_position + Vector3(randf_range(50, 100), 0, randf_range(50, 100))
	var police_scene = load("res://assets/models/core_police_cruiser.glb")
	# Logic to instantiate and set target to player

func clear_wanted_level() -> void:
	current_wanted_level = 0
	crimes_committed = 0
	is_in_pursuit = false
	wanted_level_changed.emit(0)
