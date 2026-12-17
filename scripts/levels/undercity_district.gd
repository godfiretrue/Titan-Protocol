extends "res://scripts/levels/city_district_base.gd"

const FACADE_MAT := "res://assets/materials/m_city_facade.tres"
const METAL_MAT := "res://assets/materials/m_rusted_metal.tres"
const ASPHALT_MAT := "res://assets/materials/m_wet_asphalt.tres"

func _ready() -> void:
	setup_world(
		Color(0.03, 0.02, 0.05),
		Color(0.7, 0.65, 0.8),
		2.2,
		Vector3(-42, 25, 0),
		1.5
	)

	var rng := RandomNumberGenerator.new()
	rng.seed = 20261217

	var asphalt := (load(ASPHALT_MAT) as StandardMaterial3D).duplicate() as StandardMaterial3D
	asphalt.albedo_color = Color(0.3, 0.33, 0.4)
	asphalt.uv1_scale = Vector3(14, 14, 14)
	add_ground(Vector2(140, 110), asphalt)

	var facade_mat := (load(FACADE_MAT) as StandardMaterial3D).duplicate() as StandardMaterial3D
	facade_mat.albedo_color = Color(0.45, 0.5, 0.62)
	facade_mat.uv1_scale = Vector3(2, 2, 2)

	var neon := StandardMaterial3D.new()
	neon.albedo_color = Color(0.12, 0.0, 0.05)
	neon.emission_enabled = true
	neon.emission = Color(1.0, 0.12, 0.48)
	neon.emission_energy_multiplier = 5.0

	var amber := StandardMaterial3D.new()
	amber.albedo_color = Color(0.16, 0.06, 0.0)
	amber.emission_enabled = true
	amber.emission = Color(1.0, 0.48, 0.05)
	amber.emission_energy_multiplier = 2.8

	var shell_mat := (load(METAL_MAT) as StandardMaterial3D).duplicate() as StandardMaterial3D
	shell_mat.albedo_color = Color(0.24, 0.27, 0.34)
	shell_mat.uv1_scale = Vector3(2, 2, 2)

	var metal := (load(METAL_MAT) as StandardMaterial3D).duplicate() as StandardMaterial3D
	metal.albedo_color = Color(0.7, 0.65, 0.6)

	var shell_scene: PackedScene = load(SHELL_MODULE)
	var shell_tmp := shell_scene.instantiate() as Node3D
	var shell_mesh := find_mesh(shell_tmp, "_shell")
	var roof_mesh := find_mesh(shell_tmp, "_roof")
	shell_tmp.free()

	var facade_scene: PackedScene = load(FACADE_MODULE)
	var facade_tmp := facade_scene.instantiate() as Node3D
	var facade_mesh := find_mesh(facade_tmp, "_facade")
	var window_mesh := find_mesh(facade_tmp, "_windows")
	facade_tmp.free()

	var shell_xforms: Array[Transform3D] = []
	var roof_xforms: Array[Transform3D] = []
	var facade_xforms: Array[Transform3D] = []
	var window_xforms: Array[Transform3D] = []

	for side: int in [-1, 1]:
		for i in range(12):
			var x := -55.0 + i * 10.0 + rng.randf_range(-1.2, 1.2)
			var z: float = float(side) * (24.0 + rng.randf_range(-4.0, 4.0))
			var sx := rng.randf_range(0.85, 1.3)
			var sy := rng.randf_range(0.65, 1.9)
			var sz := rng.randf_range(0.85, 1.3)
			var yaw := rng.randf_range(-5.0, 5.0)

			shell_xforms.append(transform(Vector3(x, 6.0 * sy, z), Vector3(0, yaw, 0), Vector3(sx, sy, sz)))
			roof_xforms.append(transform(Vector3(x, 12.0 * sy + 0.5, z), Vector3(0, yaw, 0), Vector3(sx, 1.0, sz)))

			var toward_street: bool = side < 0
			var rot_y := 180.0 if toward_street else 0.0
			var sign: float = 1.0 if toward_street else -1.0
			var face_z := z + sign * (4.0 * sz + 0.14)
			var cols := int(round(8.0 * sx / 4.0))
			var rows := int(floor(12.0 * sy / 3.0))
			for c in range(cols):
				var fx := x + (float(c) - float(cols - 1) * 0.5) * 4.0
				for r in range(rows):
					var fy := 1.5 + float(r) * 3.0
					facade_xforms.append(transform(Vector3(fx, fy, face_z), Vector3(0, rot_y, 0)))
					window_xforms.append(transform(Vector3(fx, fy, face_z + sign * 0.16), Vector3(0, rot_y, 0)))

	make_multimesh(shell_mesh, shell_xforms, shell_mat, "BuildingShells")
	make_multimesh(roof_mesh, roof_xforms, metal, "RoofCaps")
	make_multimesh(facade_mesh, facade_xforms, facade_mat, "FacadePanels")
	make_multimesh(window_mesh, window_xforms, neon, "NeonWindows")

	# Street-level detail: kiosks, awnings, rails, crates and a few billboards.
	for i in range(9):
		var x := -48.0 + float(i) * 12.0
		add_prop(KIOSK_MODULE, Vector3(x, 1.2, -9.5), Vector3(0, 180, 0), Vector3.ONE, "kiosk", metal)
		add_prop(AWNING_MODULE, Vector3(x, 3.2, -10.4), Vector3(0, 0, 0))
		add_prop(RAIL_MODULE, Vector3(x + 3.0, 0.6, -8.0), Vector3(0, 0, 0), Vector3.ONE, "rail", metal)
		add_prop(CRATE_MODULE, Vector3(x - 4.0, 0.7, -11.5), Vector3(0, rng.randf_range(-30, 30), 0), Vector3.ONE, "crates", metal)

	for i in range(5):
		var x := -40.0 + float(i) * 20.0
		add_prop(SIGN_MODULE, Vector3(x, 6.5, -13.0), Vector3(0, 0, 0), Vector3(1.4, 1.4, 1.4))

	for i in range(6):
		var x := -45.0 + float(i) * 18.0
		var y := 7.0 + rng.randf_range(0.0, 4.0)
		add_prop(CAR_MODULE, Vector3(x, y, rng.randf_range(-8.0, 8.0)), Vector3(0, rng.randf_range(-12, 12), 0), Vector3(1.1, 1.1, 1.1))

	# Elevated highway: repeated skybridge spans with amber under-lighting.
	var bridge_scene: PackedScene = load(BRIDGE_MODULE)
	var bridge_tmp := bridge_scene.instantiate() as Node3D
	var bridge_mesh := find_mesh(bridge_tmp, "_bridge")
	bridge_tmp.free()
	var bridge_xforms: Array[Transform3D] = []
	for i in range(11):
		bridge_xforms.append(transform(Vector3(-50.0 + float(i) * 10.0, 13.0, 8.0), Vector3(0, 0, 0)))
	make_multimesh(bridge_mesh, bridge_xforms, metal, "ElevatedHighway")

	var bridge_neon := StandardMaterial3D.new()
	bridge_neon.emission_enabled = true
	bridge_neon.emission = Color(1.0, 0.45, 0.05)
	bridge_neon.emission_energy_multiplier = 2.0
	var neon_scene: PackedScene = load(BRIDGE_MODULE)
	var neon_tmp := neon_scene.instantiate() as Node3D
	var neon_mesh := find_mesh(neon_tmp, "_neon")
	neon_tmp.free()
	make_multimesh(neon_mesh, bridge_xforms, bridge_neon, "HighwayGlow")
