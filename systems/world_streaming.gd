extends Node3D

## World Streaming System for GrandAutoUrbana
## Handles dynamic loading/unloading of chunks based on player position.

@export_group("Streaming Settings")
@export var chunk_size: float = 250.0
@export var load_radius: int = 2
@export var unload_margin: int = 1
@export var player_node_path: NodePath

var _player: Node3D
var _loaded_chunks: Dictionary = {} # Key: Vector2i, Value: Node3D
var _last_player_chunk: Vector2i = Vector2i(-999, -999)

# Map Layout Configuration
# Mapping grid coordinates to specific .glb scenes provided in assets
var chunk_map: Dictionary = {
	Vector2i(0, 0): "res://assets/models/core_world_map_1.glb",
	Vector2i(0, 1): "res://assets/models/core_world_map_2.glb",
	Vector2i(1, 0): "res://assets/models/core_world_map_3.glb",
	Vector2i(1, 1): "res://assets/models/core_world_map_4.glb",
	Vector2i(-1, 0): "res://assets/models/world/city.glb",
	Vector2i(0, -1): "res://assets/models/world_building.glb"
}

func _ready() -> void:
	if player_node_path:
		_player = get_node(player_node_path) as Node3D
	
	# Initial update
	_update_chunks(true)

func _process(_delta: float) -> void:
	if not _player:
		return
	
	var current_chunk = _get_chunk_coords(_player.global_position)
	if current_chunk != _last_player_chunk:
		_last_player_chunk = current_chunk
		_update_chunks()

func _get_chunk_coords(pos: Vector3) -> Vector2i:
	return Vector2i(
		floor(pos.x / chunk_size),
		floor(pos.z / chunk_size)
	)

func _update_chunks(immediate: bool = false) -> void:
	var current_coord = _get_chunk_coords(_player.global_position)
	var chunks_to_keep: Array[Vector2i] = []
	
	# Determine chunks that should be loaded
	for x in range(-load_radius, load_radius + 1):
		for z in range(-load_radius, load_radius + 1):
			var target_coord = current_coord + Vector2i(x, z)
			chunks_to_keep.append(target_coord)
			
			if not _loaded_chunks.has(target_coord):
				_load_chunk(target_coord)

	# Unload chunks that are too far away
	var keys_to_remove = []
	for coord in _loaded_chunks.keys():
		if coord.distance_to(current_coord) > float(load_radius + unload_margin):
			keys_to_remove.append(coord)
	
	for coord in keys_to_remove:
		_unload_chunk(coord)

func _load_chunk(coord: Vector2i) -> void:
	if not chunk_map.has(coord):
		return
	
	var path = chunk_map[coord]
	# In a production environment, use ResourceLoader.load_threaded_request
	# For this implementation, we simulate streaming with standard load
	var scene_resource = load(path)
	if scene_resource:
		var instance = scene_resource.instantiate() as Node3D
		instance.position = Vector3(coord.x * chunk_size, 0, coord.y * chunk_size)
		add_child(instance)
		_loaded_chunks[coord] = instance
		print("WorldStreamer: Loaded chunk at ", coord)

func _unload_chunk(coord: Vector2i) -> void:
	if _loaded_chunks.has(coord):
		var chunk_node = _loaded_chunks[coord]
		chunk_node.queue_free()
		_loaded_chunks.erase(coord)
		print("WorldStreamer: Unloaded chunk at ", coord)
