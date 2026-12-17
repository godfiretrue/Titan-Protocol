extends "res://scripts/levels/greybox_arena.gd"

## Connected city world: three district chunks, a shared traversal plane,
## elevated highway links, and the first mission spread across the districts.

const UNDERCITY_SCENE := preload("res://scenes/levels/undercity_district.tscn")
const MARKET_SCENE := preload("res://scenes/levels/neon_market_district.tscn")
const CORPORATE_SCENE := preload("res://scenes/levels/corporate_core_district.tscn")
const BRIDGE_SCENE := preload("res://assets/models/city_skybridge.glb")
const SIGN_SCENE := preload("res://assets/models/city_sign_frame.glb")

const UNDERCITY_OFFSET := Vector3(0.0, 0.0, 0.0)
const MARKET_OFFSET := Vector3(0.0, 0.0, 120.0)
const CORPORATE_OFFSET := Vector3(0.0, 0.0, 260.0)

@onready var districts: Node3D = $Districts

var _checkpoint_stage: int = 0

func _ready() -> void:
	super._ready()
	_setup_city_environment()
	_build_districts()
	_add_traversal_plane()
	_add_highway_links()
	_add_rain()
	_add_interiors()
	player.set_checkpoint(Vector3(0.0, 1.0, 12.0))
	_checkpoint_stage = 0

func _process(_delta: float) -> void:
	_update_checkpoints()
	_update_waypoint()

func _update_checkpoints() -> void:
	if player == null:
		return
	if _checkpoint_stage < 1 and player.global_position.z > 108.0:
		player.set_checkpoint(Vector3(0.0, 1.0, 130.0))
		_checkpoint_stage = 1
		hud.show_consequence("CHECKPOINT — NEON MARKET")
	elif _checkpoint_stage < 2 and player.global_position.z > 248.0:
		player.set_checkpoint(Vector3(0.0, 1.0, 270.0))
		_checkpoint_stage = 2
		hud.show_consequence("CHECKPOINT — CORPORATE CORE")

func _update_waypoint() -> void:
	if hud == null or player == null:
		return
	var targets: Array = get_tree().get_nodes_in_group("mission_target")
	var best: EnemyBot = null
	var best_distance: float = INF
	for target: Node in targets:
		var bot: EnemyBot = target as EnemyBot
		if bot == null or bot.state != EnemyBot.State.ACTIVE:
			continue
		var distance: float = player.global_position.distance_to(bot.global_position)
		if distance < best_distance:
			best = bot
			best_distance = distance
	if best == null:
		hud.show_waypoint("")
		return
	var to_target: Vector3 = best.global_position - player.global_position
	var forward: Vector3 = -player.global_transform.basis.z
	var right: Vector3 = player.global_transform.basis.x
	var ahead: float = to_target.normalized().dot(forward)
	var side: float = to_target.normalized().dot(right)
	var bearing: String = "ahead"
	if side > 0.35:
		bearing = "right"
	elif side < -0.35:
		bearing = "left"
	elif ahead < -0.35:
		bearing = "behind"
	hud.show_waypoint("TARGET  %dm %s" % [int(best_distance), bearing])

func _setup_city_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.025, 0.055)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.5, 0.7)
	env.ambient_light_energy = 1.5
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	get_viewport().world_3d.environment = env

func _build_districts() -> void:
	var entries := [
		[UNDERCITY_SCENE, UNDERCITY_OFFSET],
		[MARKET_SCENE, MARKET_OFFSET],
		[CORPORATE_SCENE, CORPORATE_OFFSET],
	]
	for entry: Array in entries:
		var packed: PackedScene = entry[0] as PackedScene
		if packed == null:
			continue
		var district: Node3D = packed.instantiate() as Node3D
		if district == null:
			continue
		district.position = entry[1] as Vector3
		districts.add_child(district)
		_tame_showcase(district)

func _tame_showcase(district: Node3D) -> void:
	for camera: Node in district.find_children("*", "Camera3D", true, false):
		if camera is Camera3D:
			(camera as Camera3D).current = false
	for light: Node in district.find_children("*", "DirectionalLight3D", true, false):
		if light is DirectionalLight3D:
			(light as DirectionalLight3D).light_energy = 0.0

func _add_traversal_plane() -> void:
	var body := StaticBody3D.new()
	body.name = "CityGroundCollision"
	body.collision_layer = 1
	body.collision_mask = 1
	add_child(body)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(320.0, 2.0, 520.0)
	shape.shape = box
	body.add_child(shape)
	body.position = Vector3(0.0, -1.5, 120.0)
	var visual := MeshInstance3D.new()
	var slab := BoxMesh.new()
	slab.size = Vector3(320.0, 0.2, 520.0)
	visual.mesh = slab
	var slab_mat := StandardMaterial3D.new()
	slab_mat.albedo_color = Color(0.07, 0.08, 0.12)
	slab_mat.roughness = 0.85
	visual.material_override = slab_mat
	visual.global_position = Vector3(0.0, -0.12, 120.0)
	add_child(visual)

func _add_highway_links() -> void:
	_add_bridge_run(66.0, 112.0)
	_add_bridge_run(206.0, 252.0)
	_add_sign(Vector3(0.0, 9.0, 96.0), Color(1.0, 0.2, 0.55))
	_add_sign(Vector3(0.0, 11.0, 228.0), Color(0.2, 0.9, 1.0))

func _add_bridge_run(from_z: float, to_z: float) -> void:
	var z: float = from_z
	while z <= to_z:
		var bridge: Node3D = BRIDGE_SCENE.instantiate() as Node3D
		if bridge != null:
			bridge.position = Vector3(0.0, 11.0, z)
			bridge.scale = Vector3(3.6, 1.0, 1.2)
			add_child(bridge)
		z += 7.0

func _add_rain() -> void:
	var layer := CanvasLayer.new()
	layer.name = "RainOverlay"
	layer.layer = 20
	add_child(layer)
	var rect := ColorRect.new()
	rect.color = Color(1, 1, 1, 1)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader: Shader = load("res://shaders/city_rain.gdshader") as Shader
	if shader != null:
		var mat := ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("density", 0.5)
		mat.set_shader_parameter("speed", 2.2)
		mat.set_shader_parameter("tint", Color(0.55, 0.75, 1.0, 0.35))
		rect.material = mat
	layer.add_child(rect)

func _add_sign(pos: Vector3, color: Color) -> void:
	var sign: Node3D = SIGN_SCENE.instantiate() as Node3D
	if sign == null:
		return
	sign.position = pos
	sign.rotation_degrees = Vector3(0.0, 0.0, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission = color
	mat.emission_energy_multiplier = 3.0
	for child: Node in sign.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = child as MeshInstance3D
		if mesh != null and String(mesh.name).to_lower().contains("panel"):
			mesh.material_override = mat
	add_child(sign)

func _add_interiors() -> void:
	_build_market_bar()
	_build_corporate_lobby()
	_build_maintenance_tunnel()

func _build_market_bar() -> void:
	var base := Vector3(13.0, 0.0, 60.0)
	_box("BarCounter", base + Vector3(0.0, 0.6, 0.0), Vector3(1.2, 1.2, 7.0), Color(0.16, 0.06, 0.12), Color(1.0, 0.1, 0.45), 2.0)
	_box("BarBackShelf", base + Vector3(2.4, 1.4, 0.0), Vector3(0.4, 2.8, 7.5), Color(0.08, 0.09, 0.14), Color(0.0, 0.3, 0.4), 1.5)
	for i: int in range(4):
		_cyl("BarStool%d" % i, base + Vector3(-1.4, 0.5, -2.4 + float(i) * 1.6), 0.35, 1.0, Color(0.2, 0.2, 0.25))
	_box("BarNeonSign", base + Vector3(0.0, 3.2, 0.0), Vector3(0.15, 0.6, 4.5), Color(0.0, 0.8, 1.0), Color(0.0, 0.9, 1.0), 5.0)

func _build_corporate_lobby() -> void:
	var base := Vector3(-16.0, 0.0, 285.0)
	_box("LobbyDesk", base + Vector3(0.0, 0.7, 0.0), Vector3(2.0, 1.4, 5.0), Color(0.1, 0.16, 0.22), Color(0.0, 0.4, 0.6), 2.0)
	for i: int in range(4):
		_cyl("LobbyColumn%d" % i, base + Vector3(-2.5 + float(i % 2) * 5.0, 3.0, -3.0 + float(i / 2) * 6.0), 0.45, 6.0, Color(0.18, 0.24, 0.32))
	_box("LobbyHolo", base + Vector3(0.0, 4.5, 0.0), Vector3(0.12, 1.2, 4.0), Color(0.4, 0.9, 1.0), Color(0.3, 0.9, 1.0), 6.0)
	var disc := MeshInstance3D.new()
	disc.name = "LobbyFloorDisc"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 5.0
	cyl.bottom_radius = 5.0
	cyl.height = 0.12
	cyl.radial_segments = 32
	disc.mesh = cyl
	disc.material_override = _mat(Color(0.12, 0.2, 0.28), Color(0.0, 0.5, 0.7), 1.5)
	disc.position = base + Vector3(0.0, 0.06, 0.0)
	add_child(disc)

func _build_maintenance_tunnel() -> void:
	var z0 := 92.0
	for side: int in [-1, 1]:
		_box("TunnelWall%d" % side, Vector3(float(side) * 4.2, 2.5, z0), Vector3(0.3, 5.0, 18.0), Color(0.12, 0.14, 0.18))
	_box("TunnelCeiling", Vector3(0.0, 5.0, z0), Vector3(9.0, 0.3, 18.0), Color(0.1, 0.12, 0.16))
	for i: int in range(3):
		_cyl("TunnelPipe%d" % i, Vector3(-2.0 + float(i) * 2.0, 4.2, z0), 0.2, 18.0, Color(0.3, 0.32, 0.36), true)
	for i: int in range(5):
		_box("TunnelLight%d" % i, Vector3(0.0, 4.7, z0 - 7.0 + float(i) * 3.5), Vector3(0.4, 0.12, 1.4), Color(0.7, 0.9, 1.0), Color(0.4, 0.8, 1.0), 4.0)

func _mat(albedo: Color, emission: Color, energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.emission = emission
	mat.emission_energy_multiplier = energy
	mat.roughness = 0.75
	return mat

func _box(node_name: String, pos: Vector3, size: Vector3, albedo: Color, emission: Color = Color.BLACK, energy: float = 0.0) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _mat(albedo, emission, energy)
	mesh.position = pos
	add_child(mesh)
	return mesh

func _cyl(node_name: String, pos: Vector3, radius: float, height: float, albedo: Color, rotate_x: bool = false) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.name = node_name
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = height
	cyl.radial_segments = 8
	mesh.mesh = cyl
	mesh.material_override = _mat(albedo, Color.BLACK, 0.0)
	if rotate_x:
		mesh.rotation_degrees.x = 90.0
	mesh.position = pos
	add_child(mesh)
	return mesh
