extends VehicleBody3D

@export var max_engine_force: float = 1200.0
@export var max_brake_force: float = 50.0
@export var max_steer_angle: float = 0.6
@export var damage_multiplier: float = 0.5

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

var is_exploded: bool = false
var tire_integrity: Array[float] = [1.0, 1.0, 1.0, 1.0]

func _physics_process(delta: float) -> void:
	if is_exploded: return
	
	# Basic Driving Inputs
	engine_force = Input.get_axis("ui_down", "ui_up") * max_engine_force
	steering = Input.get_axis("ui_right", "ui_left") * max_steer_angle
	
	if Input.is_action_pressed("ui_select"):
		brake = max_brake_force
	else:
		brake = 0.0
		
	check_tire_friction()

func check_tire_friction() -> void:
	# Simulate flat tires
	for i in range(get_child_count()):
		var child = get_child(i)
		if child is VehicleWheel3D:
			if tire_integrity[i % 4] < 0.2:
				child.wheel_friction_slip = 0.5

func _on_body_entered(body: Node) -> void:
	var impact_velocity = linear_velocity.length()
	if impact_velocity > 10.0:
		apply_deformation(impact_velocity)

func apply_deformation(force: float) -> void:
	# Visual Mesh Deformation Logic using Vertex Offset or simple scaling
	var damage_amount = force * damage_multiplier
	if damage_amount > 50.0:
		# Pop a random tire
		tire_integrity[randi() % 4] = 0.0
		
	if damage_amount > 150.0:
		explode_vehicle()

func explode_vehicle() -> void:
	if is_exploded: return
	is_exploded = true
	engine_force = 0
	# Spawn Fire Particles
	var explosion_effect = GPUParticles3D.new()
	add_child(explosion_effect)
	explosion_effect.emitting = true
	# Change material to burnt
	if mesh_instance:
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color.BLACK
		mesh_instance.set_surface_override_material(0, mat)
