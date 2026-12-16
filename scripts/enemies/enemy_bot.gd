class_name EnemyBot
extends CharacterBody3D

signal health_changed(current: float, maximum: float)
signal died
signal downed(bot: EnemyBot)
signal resolved(bot: EnemyBot, spare: bool)

enum State { ACTIVE, DOWNED, ALLY }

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

var state: State = State.ACTIVE
var faction_band: MeshInstance3D
var health: float = 0.0
var target: Node3D
var _fire_timer: float = 0.0
var _tracer_material: StandardMaterial3D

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
    _tracer_material = _make_tracer_material()
    target = _find_target()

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
    _set_band_color(faction.color)

func _set_band_color(color: Color) -> void:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.emission_enabled = true
    mat.emission = color
    mat.emission_energy_multiplier = 0.7
    faction_band.material_override = mat

func _physics_process(delta: float) -> void:
    if state == State.DOWNED:
        return
    if not is_on_floor():
        velocity.y -= gravity * delta
    if target == null or not is_instance_valid(target) or not _is_valid_target(target):
        target = _find_target()

    if target != null and is_instance_valid(target):
        var to := target.global_position - global_position
        var dist := to.length()
        if dist < aggro_range:
            var flat := Vector3(to.x, 0.0, to.z)
            var desired := _movement_direction(flat, dist)
            desired += _separation() * 0.8
            if desired.length_squared() > 0.01:
                desired = desired.normalized()
                velocity.x = move_toward(velocity.x, desired.x * move_speed, 12.0 * delta)
                velocity.z = move_toward(velocity.z, desired.z * move_speed, 12.0 * delta)
                var yaw := atan2(-desired.x, -desired.z)
                rotation.y = lerp_angle(rotation.y, yaw, 6.0 * delta)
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

func _movement_direction(to: Vector3, dist: float) -> Vector3:
    if to.length_squared() < 0.01:
        return Vector3.ZERO
    var dir := to.normalized()
    var tag := faction.behavior_tag if faction != null else "guard"
    match tag:
        "flanker":
            var side := Vector3(-dir.z, 0.0, dir.x)
            return (dir * 0.5 + side * 0.9).normalized()
        "rusher":
            return dir
        "sniper":
            if dist < 14.0:
                return -dir
            var side := Vector3(-dir.z, 0.0, dir.x)
            return side * 0.6
        _:
            if dist < 9.0:
                return -dir * 0.4 + Vector3(-dir.z, 0.0, dir.x) * 0.8
            return dir

func _separation() -> Vector3:
    var away := Vector3.ZERO
    var group_name := "ally" if state == State.ALLY else "enemy"
    for other in get_tree().get_nodes_in_group(group_name):
        if other == self or not (other is Node3D):
            continue
        var delta_pos := global_position - (other as Node3D).global_position
        delta_pos.y = 0.0
        if delta_pos.length() < 1.6 and delta_pos.length_squared() > 0.001:
            away += delta_pos.normalized()
    return away

func _is_valid_target(node: Node3D) -> bool:
    if state == State.ALLY:
        return node.is_in_group("enemy")
    return node.is_in_group("player") or node.is_in_group("titan")

func _find_target() -> Node3D:
    var candidates: Array[Node] = []
    if state == State.ALLY:
        candidates = get_tree().get_nodes_in_group("enemy")
    else:
        candidates = get_tree().get_nodes_in_group("player")
        candidates.append_array(get_tree().get_nodes_in_group("titan"))
    var best: Node3D = null
    var best_dist := aggro_range
    for node in candidates:
        if node is Node3D and node != self:
            var dist := global_position.distance_to((node as Node3D).global_position)
            if dist < best_dist:
                best_dist = dist
                best = node as Node3D
    return best

func _shoot() -> void:
    _fire_timer = fire_rate
    if target == null or not is_instance_valid(target):
        return
    var from := muzzle.global_position
    var to := _aim_point(target)
    var space := get_world_3d().direct_space_state
    var params := PhysicsRayQueryParameters3D.create(from, to, 1, [self])
    var hit := space.intersect_ray(params)
    if hit.is_empty():
        return
    var end: Vector3 = hit.position
    var collider: Object = hit.collider
    if collider != null and collider.has_method("take_damage"):
        collider.take_damage(shot_damage)
    _spawn_tracer(from, end)

func _aim_point(node: Node3D) -> Vector3:
    if node.is_in_group("titan"):
        return node.global_position + Vector3.UP * 1.8
    return node.global_position + Vector3.UP * 0.8

func _make_tracer_material() -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    var tint := faction.color if faction != null else Color(1.0, 0.35, 0.25)
    mat.albedo_color = tint
    mat.emission_enabled = true
    mat.emission = tint
    mat.emission_energy_multiplier = 1.5
    return mat

func _spawn_tracer(from: Vector3, to: Vector3) -> void:
    var tracer := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.03, 0.03, 1.0)
    tracer.mesh = box
    tracer.material_override = _tracer_material
    add_child(tracer)
    tracer.global_position = (from + to) * 0.5
    tracer.scale.z = maxf(from.distance_to(to), 0.01)
    tracer.look_at(to, Vector3.UP)
    get_tree().create_timer(0.08).timeout.connect(_free_tracer.bind(tracer))

func _free_tracer(node: Node) -> void:
    if is_instance_valid(node):
        node.queue_free()

func take_damage(amount: float) -> void:
    if health <= 0.0 or state == State.DOWNED:
        if state == State.DOWNED:
            eliminate()
        return
    health -= amount
    health_changed.emit(health, max_health)
    if health <= 0.0:
        health = 0.0
        died.emit()
        if is_mission_target and state == State.ACTIVE:
            _down()
        else:
            queue_free()

func _down() -> void:
    state = State.DOWNED
    set_physics_process(false)
    collision_mask = 0
    target = null
    var visual := get_node_or_null("BotModel") as Node3D
    if visual != null:
        visual.rotation.x = deg_to_rad(65.0)
        visual.position.y = 0.1
    _set_band_color(Color(1.0, 0.85, 0.2))
    downed.emit(self)

func spare() -> void:
    if state != State.DOWNED:
        return
    state = State.ALLY
    remove_from_group("enemy")
    remove_from_group("mission_target")
    add_to_group("ally")
    collision_mask = 1
    health = maxf(max_health * 0.5, 10.0)
    var visual := get_node_or_null("BotModel") as Node3D
    if visual != null:
        visual.rotation.x = 0.0
        visual.position.y = 0.0
    _set_band_color(Color(0.25, 1.0, 0.45))
    set_physics_process(true)
    target = _find_target()
    resolved.emit(self, true)

func eliminate() -> void:
    if state != State.DOWNED:
        return
    state = State.ACTIVE
    resolved.emit(self, false)
    queue_free()
