class_name CityDistrictBase
extends Node3D

const FACADE_MODULE := "res://assets/models/city_facade_dense.glb"
const SHELL_MODULE := "res://assets/models/city_building_shell.glb"
const SIGN_MODULE := "res://assets/models/city_sign_frame.glb"
const AWNING_MODULE := "res://assets/models/city_awning.glb"
const KIOSK_MODULE := "res://assets/models/city_kiosk.glb"
const RAIL_MODULE := "res://assets/models/city_rail.glb"
const CAR_MODULE := "res://assets/models/city_hovercar.glb"
const CRATE_MODULE := "res://assets/models/city_crate.glb"
const BRIDGE_MODULE := "res://assets/models/city_skybridge.glb"

func setup_world(background: Color, ambient: Color, ambient_energy: float, sun_rotation: Vector3, sun_energy: float) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = background
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = ambient
	env.ambient_light_energy = ambient_energy
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = sun_rotation
	sun.light_energy = sun_energy
	sun.shadow_enabled = false
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(20, sun_rotation.y + 180.0, 0)
	fill.light_energy = sun_energy * 0.35
	fill.shadow_enabled = false
	add_child(fill)

func transform(pos: Vector3, rot_deg: Vector3, scale: Vector3 = Vector3.ONE) -> Transform3D:
	var basis := Basis.IDENTITY
	basis = basis.rotated(Vector3.RIGHT, deg_to_rad(rot_deg.x))
	basis = basis.rotated(Vector3.UP, deg_to_rad(rot_deg.y))
	basis = basis.rotated(Vector3.FORWARD, deg_to_rad(rot_deg.z))
	return Transform3D(basis, pos).scaled(scale)

func find_mesh(node: Node, wanted: String) -> Mesh:
	for child in node.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if mi.mesh != null and mi.mesh.resource_name.to_lower().ends_with(wanted.to_lower()):
			return mi.mesh
	return null

func make_multimesh(mesh: Mesh, transforms: Array[Transform3D], mat: Material, node_name: String) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	if mat != null:
		mmi.material_override = mat
	add_child(mmi)
	return mmi

func add_prop(path: String, pos: Vector3, rot: Vector3, scale: Vector3 = Vector3.ONE, filter: String = "", mat: Material = null) -> Node3D:
	var packed: PackedScene = load(path)
	var inst := packed.instantiate() as Node3D
	inst.position = pos
	inst.rotation_degrees = rot
	inst.scale = scale
	add_child(inst)
	if mat != null and filter != "":
		for child in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := child as MeshInstance3D
			if mi.mesh != null and filter.to_lower() in mi.mesh.resource_name.to_lower():
				mi.material_override = mat
	return inst

func add_ground(size: Vector2, mat: Material) -> MeshInstance3D:
	var ground := MeshInstance3D.new()
	ground.name = "Ground"
	var box := BoxMesh.new()
	box.size = Vector3(size.x, 0.4, size.y)
	ground.mesh = box
	ground.material_override = mat
	ground.position = Vector3(0, -0.2, 0)
	add_child(ground)
	return ground
