extends Node
## Autoload GameSession — carries player's 3D garage / menu selections into main_world.tscn

var selected_vehicle_index: int = 0
var selected_vehicle_path: String = "res://assets/models/vehicles/police.glb"
var selected_vehicle_color: Color = Color("#000000")
var selected_character_index: int = 0
var selected_character_path: String = "res://assets/models/chars/player.glb"
var selected_weapon_index: int = 0
var selected_map_index: int = 0
var selected_map_path: String = "res://assets/models/core_world_map_3.glb"
var selected_zone_index: int = 0
var menu_style_id: String = "tactical_action_hub"

var vehicles: Array = [
	{"name": "POLICE CAR - Belgian VW Transporter", "path": "res://assets/models/vehicles/police.glb"},
	{"name": "Jiotto Caspita F1 Road Car 1989 By Alex.Ka.", "path": "res://assets/models/vehicles/car_sport.glb"},
	{"name": "Oldsmobile Cutlass Supreme Sedan '71", "path": "res://assets/models/core_sedan_car.glb"},
	{"name": "BMW M3 Coupe (E30) 1986", "path": "res://assets/models/core_sports_car.glb"},
	{"name": "Police car", "path": "res://assets/models/core_police_cruiser.glb"},
	{"name": "4x4 Buggy/ UTV / off-road Cross kart", "path": "res://assets/models/core_offroad_buggy.glb"},
	{"name": "Gmc Sierra Work Truck", "path": "res://assets/models/core_heavy_truck.glb"}
]

var characters: Array = [
	{"name": "Miles from Spider-Man: Across The Spider Verse", "path": "res://assets/models/chars/player.glb"},
	{"name": "GBVGR - Construction Worker Ghost", "path": "res://assets/models/characters/npc_worker_2.glb"},
	{"name": "Arab Man -RIGGED-", "path": "res://assets/models/characters/npc_civilian_m2_3.glb"},
	{"name": "Sophia Animated 003 - Animated 3D Woman", "path": "res://assets/models/characters/npc_civilian_f1_4.glb"},
	{"name": "Casual Man -RIGGED-", "path": "res://assets/models/characters/npc_civilian_m1_5.glb"},
	{"name": "Female Police Officer fully rigged 3d character", "path": "res://assets/models/characters/npc_police_6.glb"},
	{"name": "Animated Red Sports Car with Driver Loop", "path": "res://assets/models/characters/npc_driver_7.glb"},
	{"name": "Businessman (Rigged)", "path": "res://assets/models/characters/npc_merchant_8.glb"},
	{"name": "Apocalypse: Geared Survivor [Female]", "path": "res://assets/models/characters/npc_soldier_9.glb"},
	{"name": "Just man", "path": "res://assets/models/characters/npc_pedestrian_10.glb"},
	{"name": "Free - Desert Nomad Warrior Girl (Rigged)", "path": "res://assets/models/characters/npc_nomad_11.glb"},
	{"name": "Security Guard – Rigged 3D Model", "path": "res://assets/models/characters/npc_guard_12.glb"},
	{"name": "Sci Fi Labor Worker Woman", "path": "res://assets/models/characters/npc_mechanic_13.glb"}
]

var maps: Array = [
	{"name": "landscape forest & mountains", "path": "res://assets/models/core_world_map_3.glb"},
	{"name": "city", "path": "res://assets/models/core_world_map_2.glb"},
	{"name": "Full Gameready City Buildings IV [HongKong]", "path": "res://assets/models/core_world_map_1.glb"},
	{"name": "Postwar City - Exterior Scene", "path": "res://assets/models/world/city.glb"},
	{"name": "Road / Highway", "path": "res://assets/models/core_world_map_4.glb"},
	{"name": "Tree House", "path": "res://assets/models/world_building.glb"},
	{"name": "Tree", "path": "res://assets/models/world_tree.glb"}
]

var zones: Array = [
	{"id": "downtown_center", "name": "مركز المدينة", "x": 0.0, "z": 0.0},
	{"id": "sandy_shores", "name": "شواطئ الرمال", "x": 5000.0, "z": 5000.0},
	{"id": "luxury_hills", "name": "تلال الأثرياء", "x": -1500.0, "z": 2000.0},
	{"id": "military_base_z", "name": "القاعدة العسكرية", "x": 6000.0, "z": -2000.0}
]

var weapons: Array = [
	{"id": "pistol_9mm", "name": "مسدس 9 ملم", "damage": 25},
	{"id": "carbine_rifle", "name": "بندقية كاربين", "damage": 45}
]

var paint_presets: Array = [
	Color("#000000"),
	Color("#ffffff"),
	Color("#ff0000"),
	Color("#ffff00"),
	Color("#0000ff"),
	Color("#00ff00")
]

func _ready() -> void:
	_refresh_from_models_index()

func _refresh_from_models_index() -> void:
	if not FileAccess.file_exists("res://assets/models_index.json"):
		return
	var raw := FileAccess.get_file_as_string("res://assets/models_index.json")
	var parsed = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		return
	var models: Array = parsed.get("models", [])
	for m in models:
		if not (m is Dictionary):
			continue
		var rp := str(m.get("resPath", ""))
		if rp.is_empty():
			continue
		var low := rp.to_lower()
		if ("car" in low or "suv" in low or "truck" in low or "vehicle" in low) and not _has_path(vehicles, rp):
			vehicles.append({"name": str(m.get("name", rp.get_file())), "path": rp})
		elif ("map" in low or "city" in low or "desert" in low or "terrain" in low or "landscape" in low or "arena" in low) and not _has_path(maps, rp):
			maps.append({"name": str(m.get("name", rp.get_file())), "path": rp})
		elif ("char" in low or "hero" in low or "soldier" in low or "player" in low or "fighter" in low) and not _has_path(characters, rp):
			characters.append({"name": str(m.get("name", rp.get_file())), "path": rp})
	if selected_vehicle_path.is_empty() and vehicles.size() > 0:
		selected_vehicle_path = vehicles[0]["path"]
	if selected_character_path.is_empty() and characters.size() > 0:
		selected_character_path = characters[0]["path"]
	if selected_map_path.is_empty() and maps.size() > 0:
		selected_map_path = maps[0]["path"]

func _has_path(arr: Array, rp: String) -> bool:
	for item in arr:
		if item is Dictionary and str(item.get("path", "")) == rp:
			return true
	return false

func get_spawn_position() -> Vector3:
	if zones.size() > 0:
		var z: Dictionary = zones[selected_zone_index % zones.size()]
		return Vector3(float(z.get("x", 0.0)), 0.0, float(z.get("z", 0.0)))
	return Vector3.ZERO
