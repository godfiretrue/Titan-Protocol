extends "res://scripts/levels/city_district_base.gd"

const SHELL_MAT := "res://assets/materials/m_rusted_metal.tres"
const FACADE_MAT := "res://assets/materials/m_city_facade.tres"
const ASPHALT_MAT := "res://assets/materials/m_wet_asphalt.tres"

const CYAN := Color(0.0, 0.85, 1.0)
const MAGENTA := Color(1.0, 0.1, 0.75)
const YELLOW := Color(1.0, 0.75, 0.1)

func _ready() -> void:
	seed(20261218)
	setup_world(Color(0.05, 0.015, 0.08), Color(0.9, 0.5, 0.75), 2.4, Vector3(-45, 30, 0), 1.2)

	var asphalt: Material = load(ASPHALT_MAT)
	asphalt.albedo_color = Color(0.12, 0.14, 0.2)
	add_ground(Vector2(120, 110), asphalt)

	var shell_mat: StandardMaterial3D = (load(SHELL_MAT) as StandardMaterial3D).duplicate()
	shell_mat.albedo_color = Color(0.16, 0.1, 0.22)
	shell_mat.roughness = 0.75
	shell_mat.uv1_scale = Vector3(2, 3, 2)

	var facade_mat: StandardMaterial3D = (load(FACADE_MAT) as StandardMaterial3D).duplicate()
	facade_mat.albedo_color = Color(0.35, 0.32, 0.45)
	facade_mat.uv1_scale = Vector3(1, 1, 1)

	var cyan_mat := _emissive(CYAN, 6.0)
	var magenta_mat := _emissive(MAGENTA, 6.0)
	var yellow_mat := _emissive(YELLOW, 5.0)

	var shell_root := (load(SHELL_MODULE) as PackedScene).instantiate() as Node3D
	var facade_root := (load(FACADE_MODULE) as PackedScene).instantiate() as Node3D
	var shell_mesh := find_mesh(shell_root, "_shell")
	var roof_mesh := find_mesh(shell_root, "_roof")
	var facade_mesh := find_mesh(facade_root, "_facade")
	var window_mesh := find_mesh(facade_root, "_windows")
	shell_root.free()
	facade_root.free()

	var shell_t: Array[Transform3D] = []
	var roof_t: Array[Transform3D] = []
	var facade_t: Array[Transform3D] = []
	var windows_cyan: Array[Transform3D] = []
	var windows_magenta: Array[Transform3D] = []

	for side: int in [-1, 1]:
		for i: int in range(14):
			var z: float = -42.0 + float(i) * 6.5
			var x: float = float(side) * 13.0
			var h: float = 11.0 + float(randi_range(0, 6)) * 2.2
			var depth: float = 8.0
			var rot_y: float = -90.0 if side < 0 else 90.0
			var face_x: float = x + float(side) * -(depth * 0.5 + 0.12)

			shell_t.append(transform(Vector3(x, h * 0.5, z), Vector3(0, float(randi_range(-3, 3)), 0), Vector3(1.0, h / 12.5, 1.0)))
			roof_t.append(transform(Vector3(x, h + 0.2, z), Vector3(0, 0, 0)))

			var cols: int = 2
			var rows: int = max(1, int(h / 3.0) - 1)
			for c: int in range(cols):
				var panel_z: float = z + (float(c) - 0.5) * 4.1
				for r: int in range(rows):
					var y: float = 1.5 + float(r) * 3.0
					var panel_rot := Vector3(0, rot_y, 0)
					facade_t.append(transform(Vector3(face_x, y, panel_z), panel_rot))
					if r % 2 == 0:
						windows_cyan.append(transform(Vector3(face_x, y + 0.14, panel_z), panel_rot))
					else:
						windows_magenta.append(transform(Vector3(face_x, y + 0.14, panel_z), panel_rot))

			if i % 2 == 0:
				var awning_mat: Material = magenta_mat if side < 0 else cyan_mat
				add_prop(AWNING_MODULE, Vector3(face_x + float(side) * -0.9, 3.4, z), Vector3(0, rot_y, 0), Vector3(1.2, 1.0, 1.2), "canopy", awning_mat)
			if i % 3 == 0:
				add_prop(KIOSK_MODULE, Vector3(x + float(side) * -4.6, 0.0, z + 2.0), Vector3(0, rot_y, 0), Vector3(1.1, 1.1, 1.1), "window", yellow_mat)
			if i % 4 == 0:
				add_prop(RAIL_MODULE, Vector3(x, h + 0.5, z), Vector3(0, 0, 0), Vector3(1.0, 1.0, 1.0), "glow", cyan_mat)

	make_multimesh(shell_mesh, shell_t, shell_mat, "BuildingShells")
	make_multimesh(roof_mesh, roof_t, shell_mat, "RoofCaps")
	make_multimesh(facade_mesh, facade_t, facade_mat, "FacadePanels")
	make_multimesh(window_mesh, windows_cyan, cyan_mat, "WindowsCyan")
	make_multimesh(window_mesh, windows_magenta, magenta_mat, "WindowsMagenta")

	for i: int in range(5):
		var z: float = -36.0 + float(i) * 18.0
		add_prop(SIGN_MODULE, Vector3(0, 6.2, z), Vector3(0, 0, 0), Vector3(1.8, 1.8, 1.0), "panel", yellow_mat if i % 2 == 0 else magenta_mat)
		add_prop(CRATE_MODULE, Vector3(-8.0, 0.0, z + 4.0), Vector3(0, float(randi_range(0, 180)), 0), Vector3(1.0, 1.0, 1.0), "band", cyan_mat)

	for i: int in range(8):
		var z: float = -40.0 + float(i) * 11.0
		var x: float = float(randi_range(-6, 6))
		add_prop(CAR_MODULE, Vector3(x, 9.0 + float(randi_range(0, 5)), z), Vector3(0, float(randi_range(0, 180)), 0), Vector3(1.2, 1.2, 1.2), "light", cyan_mat if i % 2 == 0 else magenta_mat)

	for i: int in range(4):
		add_prop(BRIDGE_MODULE, Vector3(0, 15.0, -30.0 + float(i) * 20.0), Vector3(0, 90, 0), Vector3(1.4, 1.0, 1.0), "neon", magenta_mat)

	var crowd_mesh := CapsuleMesh.new()
	crowd_mesh.radius = 0.28
	crowd_mesh.height = 1.7
	var crowd_t: Array[Transform3D] = []
	for i: int in range(90):
		var side: int = 1 if i % 2 == 0 else -1
		var x: float = float(side) * (7.0 + float(randf_range(0.0, 2.0)))
		var z: float = randf_range(-48.0, 48.0)
		crowd_t.append(transform(Vector3(x, 0.85, z), Vector3(0, randf_range(0.0, 360.0), 0), Vector3(1, 1, 1)))
	make_multimesh(crowd_mesh, crowd_t, cyan_mat, "Crowd")

	var strip_mesh := BoxMesh.new()
	strip_mesh.size = Vector3(0.12, 0.04, 6.0)
	var strip_t: Array[Transform3D] = []
	for side: int in [-1, 1]:
		for i: int in range(18):
			strip_t.append(transform(Vector3(float(side) * 5.4, 0.03, -48.0 + float(i) * 5.6), Vector3(0, 0, 0)))
	make_multimesh(strip_mesh, strip_t, magenta_mat, "GroundNeon")

func _emissive(color: Color, energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission = color
	mat.emission_energy_multiplier = energy
	mat.metallic = 0.15
	mat.roughness = 0.35
	return mat
