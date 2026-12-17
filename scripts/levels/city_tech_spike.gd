extends Node3D

## Session 1 tech spike: repeated Sculta facade modules with MultiMesh.
## Measures whether dense instanced city detail stays cheap on the Intel UHD 620.

const FACADE_SCENE = preload("res://assets/models/city_facade_module.glb")

@export var rows: int = 10
@export var cols: int = 20
@export var spacing_x: float = 4.0
@export var spacing_z: float = 6.0
@export var facade_tint: Color = Color(0.30, 0.38, 0.50)
@export var window_neon: Color = Color(0.0, 0.9, 1.0)
@export var sun_energy: float = 1.8

func _ready() -> void:
	_setup_environment()
	_setup_lights()
	var source := FACADE_SCENE.instantiate()
	var facade_mesh := _find_mesh(source, "facade")
	var window_mesh := _find_mesh(source, "window")
	if facade_mesh == null:
		push_error("city_tech_spike: facade mesh not found in GLB")
		return
	var transforms := _grid_transforms()
	_make_layer("FacadeLayer", facade_mesh, transforms, _facade_material())
	if window_mesh != null:
		_make_layer("WindowLayer", window_mesh, transforms, _window_material())

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.04, 0.055, 0.09)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.60, 0.75)
	env.ambient_light_energy = 2.0
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	var world := WorldEnvironment.new()
	world.name = "WorldEnvironment"
	world.environment = env
	add_child(world)

func _setup_lights() -> void:
	var sun := get_node_or_null("Sun") as DirectionalLight3D
	if sun == null:
		sun = DirectionalLight3D.new()
		sun.name = "Sun"
		add_child(sun)
	sun.light_energy = sun_energy
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.shadow_enabled = false

func _grid_transforms() -> Array[Transform3D]:
	var transforms: Array[Transform3D] = []
	for r in range(rows):
		for c in range(cols):
			var transform := Transform3D.IDENTITY
			transform.origin = Vector3(
				(c - (cols - 1) * 0.5) * spacing_x,
				1.5,
				(r - (rows - 1) * 0.5) * spacing_z
			)
			transforms.append(transform)
	return transforms

func _make_layer(name: String, mesh: Mesh, transforms: Array[Transform3D], material: Material) -> void:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	for i in range(transforms.size()):
		multimesh.set_instance_transform(i, transforms[i])
	var layer := MultiMeshInstance3D.new()
	layer.name = name
	layer.multimesh = multimesh
	layer.material_override = material
	add_child(layer)

func _facade_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = facade_tint
	mat.metallic = 0.15
	mat.roughness = 0.75
	return mat

func _window_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.01, 0.03, 0.05)
	mat.emission = window_neon
	mat.emission_energy_multiplier = 6.0
	return mat

func _find_mesh(node: Node, wanted: String) -> Mesh:
	if node is MeshInstance3D and node.name.to_lower().contains(wanted):
		return node.mesh
	for child in node.get_children():
		var found := _find_mesh(child, wanted)
		if found != null:
			return found
	return null
