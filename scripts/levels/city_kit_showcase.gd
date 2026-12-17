extends Node3D

const SHELL := "res://assets/models/city_building_shell.glb"
const SIGN := "res://assets/models/city_sign_frame.glb"
const AWNING := "res://assets/models/city_awning.glb"
const KIOSK := "res://assets/models/city_kiosk.glb"
const RAIL := "res://assets/models/city_rail.glb"
const CAR := "res://assets/models/city_hovercar.glb"
const CRATE := "res://assets/models/city_crate.glb"
const BRIDGE := "res://assets/models/city_skybridge.glb"

const FACADE_MAT := "res://assets/materials/m_city_facade.tres"
const METAL_MAT := "res://assets/materials/m_rusted_metal.tres"
const ASPHALT_MAT := "res://assets/materials/m_wet_asphalt.tres"

func _ready() -> void:
	_setup_world()

	_spawn(SHELL, Vector3(-12, 6, 0), Vector3(0, 0, 0), Vector3(1, 1, 1), "shell", FACADE_MAT)
	_spawn(SHELL, Vector3(0, 9.6, 0), Vector3(0, 0, 0), Vector3(1.1, 1.6, 1.1), "shell", FACADE_MAT)
	_spawn(SHELL, Vector3(12, 4.8, 0), Vector3(0, 0, 0), Vector3(1, 0.8, 1), "shell", FACADE_MAT)

	_spawn(SIGN, Vector3(-12, 8, -4.4), Vector3(0, 0, 0))
	_spawn(SIGN, Vector3(0, 11, -4.8), Vector3(0, 0, 0))
	_spawn(SIGN, Vector3(12, 6, -4.4), Vector3(0, 0, 0))

	_spawn(KIOSK, Vector3(0, 1.2, -6), Vector3(0, 0, 0), Vector3.ONE, "kiosk", METAL_MAT)
	_spawn(AWNING, Vector3(0, 3.4, -6.9), Vector3(0, 0, 0))
	_spawn(RAIL, Vector3(-6, 0.6, -7), Vector3(0, 0, 0), Vector3.ONE, "rail", METAL_MAT)
	_spawn(RAIL, Vector3(6, 0.6, -7), Vector3(0, 0, 0), Vector3.ONE, "rail", METAL_MAT)
	_spawn(CRATE, Vector3(-7, 1.3, -5.5), Vector3(0, 25, 0), Vector3.ONE, "crates", METAL_MAT)
	_spawn(CRATE, Vector3(7, 0.65, -5.5), Vector3(0, -15, 0), Vector3.ONE, "crates", METAL_MAT)

	_spawn(BRIDGE, Vector3(-6, 10, 0), Vector3(0, 0, 0), Vector3.ONE, "bridge", METAL_MAT)
	_spawn(CAR, Vector3(-4, 5.2, -5), Vector3(0, 0, 0), Vector3(1.2, 1.2, 1.2))
	_spawn(CAR, Vector3(5, 7.4, -4), Vector3(0, 12, 0))

	var ground := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(70, 0.4, 50)
	ground.mesh = box
	ground.material_override = load(ASPHALT_MAT)
	ground.position = Vector3(0, -0.2, 0)
	add_child(ground)

func _setup_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.02, 0.035)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.32, 0.38, 0.5)
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 30, 0)
	sun.light_energy = 0.7
	sun.shadow_enabled = false
	add_child(sun)

func _spawn(path: String, pos: Vector3, rot: Vector3, scale: Vector3 = Vector3.ONE, mesh_filter: String = "", material_path: String = "") -> Node3D:
	var packed: PackedScene = load(path)
	var inst := packed.instantiate() as Node3D
	inst.position = pos
	inst.rotation_degrees = rot
	inst.scale = scale
	add_child(inst)
	if material_path != "":
		var mat: Material = load(material_path)
		for child in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := child as MeshInstance3D
			if mi.mesh == null or mesh_filter == "":
				continue
			if mesh_filter.to_lower() in mi.mesh.resource_name.to_lower() or mesh_filter.to_lower() in mi.name.to_lower():
				mi.material_override = mat
	return inst
