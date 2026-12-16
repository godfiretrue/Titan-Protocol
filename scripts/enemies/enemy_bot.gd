class_name EnemyBot
extends CharacterBody3D

signal health_changed(current: float, maximum: float)
signal died
signal downed(bot: EnemyBot)

@export var faction: FactionData
@export var is_mission_target: bool = false

@export var max_health: float = 40.0
@export var move_speed: float = 3.2
@export var gravity: float = 22.0
@export var aggro_range: float = 45.0
@export var attack_range: float = 30.0
@export var fire_rate: float = 1.1
@export var shot_damage: float = 6.0

@onready var muzzle: Node3D = $Muzzle

var faction_band: MeshInstance3D
var health: float = 0.0
var target: Node3D
var _fire_timer: float = 0.0

func _ready() -> void:
	add_to_group("enemy")
	if is_mission_target:
		add_to_group("mission_target")
	if faction != null:
		max_health = faction.max_health
		move_speed = faction.move_speed
		fire_rate = faction.fire_rate
		shot_damage = faction.shot_damage
		_apply_faction_look()
	health = max_health
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		target = players[0] as Node3D

func _apply_faction_look() -> void:
	if faction == null:
		return
	faction_band = get_node_or_null("FactionBand") as MeshInstance3D
	if faction_band == null:
		faction_band = MeshInstance3D.new()
		faction_band.name = "FactionBand"
		faction_band.position = Vector3(0.0, 1.75, 0.0)
		var box := BoxMesh.new()
		box.size = Vector3(0.9, 0.12, 0.9)
		faction_band.mesh = box
		add_child(faction_band)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = faction.color
	mat.emission_enabled = true
	mat.emission = faction.color
	mat.emission_energy_multiplier = 0.7
	faction_band.material_override = mat

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	if target != null and is_instance_valid(target):
		var to := target.global_position - global_position
		var dist := to.length()
		if dist < aggro_range:
			var flat := Vector3(to.x, 0.0, to.z)
			if flat.length_squared() > 0.01:
				var dir := flat.normalized()
				velocity.x = dir.x * move_speed
				velocity.z = dir.z * move_speed
				var desired_yaw := atan2(-dir.x, -dir.z)
				rotation.y = lerp_angle(rotation.y, desired_yaw, 6.0 * delta)
			_fire_timer -= delta
			if dist < attack_range and _fire_timer <= 0.0:
				_shoot()
		else:
			velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
	move_and_slide()

func _shoot() -> void:
	_fire_timer = fire_rate
	if target == null or not is_instance_valid(target):
		return
	var from := muzzle.global_position
	var to := target.global_position + Vector3.UP * 0.8
	var space := get_world_3d().direct_space_state
	var params := PhysicsRayQueryParameters3D.create(from, to, 1, [self])
	var hit := space.intersect_ray(params)
	if not hit.is_empty():
		var collider: Object = hit.collider
		if collider != null and collider.has_method("take_damage"):
			collider.take_damage(shot_damage)

func take_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health -= amount
	health_changed.emit(health, max_health)
	if health <= 0.0:
		health = 0.0
		died.emit()
		if is_mission_target:
			_down()
		else:
			queue_free()

func _down() -> void:
	set_physics_process(false)
	collision_layer = 0
	visible = false
	downed.emit(self)
