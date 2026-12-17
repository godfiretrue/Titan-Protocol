extends "res://scripts/levels/city_district_base.gd"

const SEED: int = 20261219
const TOWER_ROWS: int = 12

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _facade_mesh: Mesh = null
var _window_mesh: Mesh = null
var _shell_mesh: Mesh = null
var _roof_mesh: Mesh = null
var _bridge_mesh: Mesh = null
var _neon_mesh: Mesh = null


func _ready() -> void:
	_rng.seed = SEED
	setup_world(
		Color(0.015, 0.03, 0.06),
		Color(0.55, 0.75, 0.95),
		2.6,
		Vector3(-50, 25, 0),
		1.7
	)
	var ground_mat := _tint(load("res://assets/materials/m_wet_asphalt.tres"), Color(0.16, 0.21, 0.28), 2.0)
	add_ground(Vector2(150.0, 150.0), ground_mat)
	var pad := MeshInstance3D.new()
	var pad_mesh := CylinderMesh.new()
	pad_mesh.top_radius = 18.0
	pad_mesh.bottom_radius = 18.0
	pad_mesh.height = 0.16
	pad_mesh.radial_segments = 32
	pad.mesh = pad_mesh
	pad.position = Vector3(0, 0.08, -20.0)
	pad.material_override = _tint(load("res://assets/materials/m_wet_asphalt.tres"), Color(0.22, 0.3, 0.4), 3.0)
	add_child(pad)
	var ring := MeshInstance3D.new()
	var ring_mesh := CylinderMesh.new()
	ring_mesh.top_radius = 18.6
	ring_mesh.bottom_radius = 18.6
	ring_mesh.height = 0.1
	ring_mesh.radial_segments = 32
	ring.mesh = ring_mesh
	ring.position = Vector3(0, 0.02, -20.0)
	ring.material_override = _emissive(Color(0.05, 0.6, 0.8), 3.0)
	add_child(ring)

	var shell_scene: PackedScene = load(SHELL_MODULE)
	var facade_scene: PackedScene = load(FACADE_MODULE)
	var bridge_scene: PackedScene = load(BRIDGE_MODULE)
	var shell_root := shell_scene.instantiate()
	var facade_root := facade_scene.instantiate()
	var bridge_root := bridge_scene.instantiate()
	_shell_mesh = find_mesh(shell_root, "_shell")
	_roof_mesh = find_mesh(shell_root, "_roof")
	_facade_mesh = find_mesh(facade_root, "_facade")
	_window_mesh = find_mesh(facade_root, "_windows")
	_bridge_mesh = find_mesh(bridge_root, "_bridge")
	_neon_mesh = find_mesh(bridge_root, "_neon")
	shell_root.free()
	facade_root.free()
	bridge_root.free()

	var shell_mat := _tint(load("res://assets/materials/m_rusted_metal.tres"), Color(0.14, 0.19, 0.26), 2.0)
	var facade_mat := _tint(load("res://assets/materials/m_city_facade.tres"), Color(0.42, 0.55, 0.7), 2.0)
	var cyan_mat := _emissive(Color(0.1, 0.8, 1.0), 7.0)
	var white_mat := _emissive(Color(0.75, 0.95, 1.0), 6.0)
	var crowd_mat := _emissive(Color(0.2, 0.7, 0.85), 1.2)

	var shell_xforms: Array[Transform3D] = []
	var roof_xforms: Array[Transform3D] = []
	var facade_xforms: Array[Transform3D] = []
	var cyan_xforms: Array[Transform3D] = []
	var white_xforms: Array[Transform3D] = []
	var bridge_xforms: Array[Transform3D] = []
	var bridge_neon_xforms: Array[Transform3D] = []

	for side: int in [-1, 1]:
		for i: int in TOWER_ROWS:
			var z: float = -40.0 + float(i) * 7.2
			var h: float = 18.0 + _rng.randf_range(0.0, 16.0)
			var w: float = 8.0 + _rng.randf_range(0.0, 2.0)
			var d: float = 8.0 + _rng.randf_range(0.0, 2.0)
			var x: float = float(side) * 16.0
			shell_xforms.append(transform(Vector3(x, h * 0.5, z), Vector3(0, _rng.randf_range(-5, 5), 0), Vector3(w / 8.4, h / 12.5, d / 8.4)))
			roof_xforms.append(transform(Vector3(x, h + 0.3, z), Vector3.ZERO, Vector3(w / 8.4 * 1.08, 1.0, d / 8.4 * 1.08)))
			_add_facade_grid(facade_xforms, cyan_xforms, white_xforms, Vector3(x, 0, z), w, d, h, -90.0 if side < 0 else 90.0)

	# Landmark tower: stacked shells with a bright white/cyan crown.
	var landmark_z: float = -34.0
	var levels: int = 5
	for level: int in levels:
		var y: float = 4.0 + float(level) * 9.0
		var s: float = 1.75 - float(level) * 0.16
		shell_xforms.append(transform(Vector3(0, y, landmark_z), Vector3.ZERO, Vector3(s, 0.72, s)))
		_facade_grid_at(facade_xforms, cyan_xforms, white_xforms, Vector3(0, y, landmark_z), 14.0 * s, 14.0 * s, level)
	roof_xforms.append(transform(Vector3(0, 5.0 * 9.0 + 4.0, landmark_z), Vector3.ZERO, Vector3(1.15, 1.0, 1.15)))
	add_prop(SIGN_MODULE, Vector3(0, 5.0 * 9.0 + 8.0, landmark_z + 6.5), Vector3.ZERO, Vector3(2.8, 2.8, 2.8), "_panel", cyan_mat)

	for y: float in [18.0, 24.0, 30.0]:
		for z: float in [-28.0, -8.0, 12.0, 32.0]:
			var t := transform(Vector3(0, y, z), Vector3(0, 90, 0), Vector3(4.2, 1.0, 1.0))
			bridge_xforms.append(t)
			bridge_neon_xforms.append(t)

	make_multimesh(_shell_mesh, shell_xforms, shell_mat, "TowerShells")
	make_multimesh(_roof_mesh, roof_xforms, shell_mat, "TowerRoofs")
	make_multimesh(_facade_mesh, facade_xforms, facade_mat, "TowerFacades")
	make_multimesh(_window_mesh, cyan_xforms, cyan_mat, "CyanWindows")
	make_multimesh(_window_mesh, white_xforms, white_mat, "WhiteWindows")
	make_multimesh(_bridge_mesh, bridge_xforms, facade_mat, "Skybridges")
	make_multimesh(_neon_mesh, bridge_neon_xforms, cyan_mat, "BridgeNeon")

	add_prop(CAR_MODULE, Vector3(-9, 13, -20), Vector3(0, 90, 0), Vector3.ONE, "", shell_mat)
	add_prop(CAR_MODULE, Vector3(10, 17, 4), Vector3(0, -90, 0), Vector3.ONE, "", shell_mat)
	add_prop(CAR_MODULE, Vector3(-10, 22, 26), Vector3(0, 90, 0), Vector3.ONE, "", shell_mat)
	add_prop(CAR_MODULE, Vector3(8, 11, -36), Vector3(0, -90, 0), Vector3.ONE, "", shell_mat)
	add_prop(SIGN_MODULE, Vector3(-11, 9, 18), Vector3(0, -90, 0), Vector3(1.4, 1.4, 1.4), "_panel", cyan_mat)
	add_prop(SIGN_MODULE, Vector3(11, 11, -12), Vector3(0, 90, 0), Vector3(1.4, 1.4, 1.4), "_panel", white_mat)
	add_prop(SIGN_MODULE, Vector3(0, 7, 22), Vector3.ZERO, Vector3(2.0, 2.0, 2.0), "_panel", cyan_mat)
	add_prop(KIOSK_MODULE, Vector3(-6, 0.9, 30), Vector3(0, 180, 0), Vector3(1.2, 1.2, 1.2), "_body", facade_mat)
	add_prop(KIOSK_MODULE, Vector3(6, 0.9, -6), Vector3.ZERO, Vector3(1.2, 1.2, 1.2), "_body", facade_mat)

	var crowd_xforms: Array[Transform3D] = []
	for i: int in 70:
		var x: float = _rng.randf_range(-6.0, 6.0)
		var z: float = _rng.randf_range(-34.0, 34.0)
		crowd_xforms.append(transform(Vector3(x, 0.9, z), Vector3(0, _rng.randf_range(0, 360), 0), Vector3(0.8, 1.0, 0.8)))
	make_multimesh(_crowd_mesh(), crowd_xforms, crowd_mat, "PlazaCrowd")

	var strip_xforms: Array[Transform3D] = []
	for i: int in 30:
		var z: float = -34.0 + float(i) * 2.4
		strip_xforms.append(transform(Vector3(-8.0, 0.06, z), Vector3.ZERO, Vector3(0.08, 1.0, 1.0)))
		strip_xforms.append(transform(Vector3(8.0, 0.06, z), Vector3.ZERO, Vector3(0.08, 1.0, 1.0)))
	make_multimesh(_neon_mesh, strip_xforms, cyan_mat, "PlazaStrips")


func _add_facade_grid(facade_xforms: Array[Transform3D], cyan_xforms: Array[Transform3D], white_xforms: Array[Transform3D], center: Vector3, w: float, d: float, h: float, rot_y: float) -> void:
	var cols: int = 2
	var rows: int = int(clampf(floorf(h / 4.0), 2.0, 7.0))
	var face_x: float = center.x + (d * 0.5 + 0.12) * (-1.0 if center.x < 0.0 else 1.0)
	for c: int in cols:
		for r: int in rows:
			var y: float = 2.2 + float(r) * 3.6
			if y > h - 1.0:
				continue
			var z: float = center.z - 2.0 + float(c) * 4.0
			var t := transform(Vector3(face_x, y, z), Vector3(0, rot_y, 0), Vector3.ONE)
			facade_xforms.append(t)
			if (r + c) % 2 == 0:
				cyan_xforms.append(t)
			else:
				white_xforms.append(t)


func _facade_grid_at(facade_xforms: Array[Transform3D], cyan_xforms: Array[Transform3D], white_xforms: Array[Transform3D], center: Vector3, w: float, d: float, level: int) -> void:
	var cols: int = 2
	for c: int in cols:
		for r: int in 2:
			var y: float = center.y + 1.0 + float(r) * 3.4
			var z: float = center.z + 6.9
			var x: float = center.x - 2.2 + float(c) * 4.4
			var t := transform(Vector3(x, y, z), Vector3(0, 180, 0), Vector3.ONE)
			facade_xforms.append(t)
			if (level + r + c) % 2 == 0:
				cyan_xforms.append(t)
			else:
				white_xforms.append(t)


func _crowd_mesh() -> Mesh:
	var cap := CapsuleMesh.new()
	cap.radius = 0.24
	cap.height = 1.6
	cap.radial_segments = 6
	cap.rings = 3
	return cap


func _tint(mat: Material, color: Color, uv_scale: float) -> StandardMaterial3D:
	var m := mat.duplicate() as StandardMaterial3D
	m.albedo_color = color
	m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	return m


func _emissive(color: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission = color
	m.emission_energy_multiplier = energy
	m.metallic = 0.1
	m.roughness = 0.35
	return m
