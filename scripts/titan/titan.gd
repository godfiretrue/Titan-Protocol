class_name Titan
extends CharacterBody3D

signal health_changed(current: float, maximum: float)
signal piloted_changed(piloted: bool)

enum Mode { AI, PILOTED }

@export var max_health: float = 300.0
@export var move_speed: float = 5.5
@export var dash_speed: float = 22.0
@export var dash_duration: float = 0.25
@export var dash_cooldown: float = 2.5
@export var gravity: float = 22.0
@export var weapon_damage: float = 28.0
@export var fire_rate: float = 0.3
@export var ejection_threshold: float = 0.25
@export var interact_range: float = 5.0
@export var look_sensitivity: float = 0.002

@onready var camera: Camera3D = $Camera3D
@onready var muzzle: Node3D = $Muzzle

var mode: Mode = Mode.AI
var health: float = 0.0
var pilot: Node3D
var _dash_time: float = 0.0
var _dash_cooldown: float = 0.0
var _dash_dir: Vector3 = Vector3.FORWARD
var _fire_timer: float = 0.0

func _ready() -> void:
    add_to_group("titan")
    health = max_health
    camera.current = false

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and mode == Mode.PILOTED and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * look_sensitivity)
        camera.rotate_x(-event.relative.y * look_sensitivity)
        camera.rotation.x = clampf(camera.rotation.x, -1.48, 1.48)

func enter(p: Node3D) -> void:
    if mode == Mode.PILOTED:
        return
    pilot = p
    mode = Mode.PILOTED
    camera.current = true
    if pilot.has_method("set_piloting"):
        pilot.set_piloting(true, self)
    piloted_changed.emit(true)

func eject() -> void:
    if mode != Mode.PILOTED:
        return
    mode = Mode.AI
    camera.current = false
    if pilot != null and is_instance_valid(pilot):
        if pilot.has_method("set_piloting"):
            pilot.set_piloting(false, self)
        pilot.global_position = global_position + global_transform.basis.z * 3.0 + Vector3.UP * 2.0
    pilot = null
    piloted_changed.emit(false)

func take_damage(amount: float) -> void:
    if health <= 0.0:
        return
    health = maxf(0.0, health - amount)
    health_changed.emit(health, max_health)
    if mode == Mode.PILOTED and health <= max_health * ejection_threshold:
        eject()

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    _handle_interaction()
    _dash_cooldown = maxf(0.0, _dash_cooldown - delta)
    if mode == Mode.PILOTED:
        _piloted_move(delta)
    else:
        _ai_move(delta)
    move_and_slide()

func _piloted_move(delta: float) -> void:
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var wish := (global_transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
    if Input.is_action_just_pressed("sprint") and _dash_cooldown <= 0.0:
        _dash_dir = wish if wish.length_squared() > 0.01 else -global_transform.basis.z
        _dash_time = dash_duration
        _dash_cooldown = dash_cooldown
    if _dash_time > 0.0:
        _dash_time -= delta
        velocity.x = _dash_dir.x * dash_speed
        velocity.z = _dash_dir.z * dash_speed
    else:
        velocity.x = move_toward(velocity.x, wish.x * move_speed, 18.0 * delta)
        velocity.z = move_toward(velocity.z, wish.z * move_speed, 18.0 * delta)
    _fire_timer -= delta
    if Input.is_action_pressed("fire") and _fire_timer <= 0.0:
        _fire()

func _handle_interaction() -> void:
    if Input.is_action_just_pressed("interact"):
        if mode == Mode.AI:
            var players := get_tree().get_nodes_in_group("player")
            if not players.is_empty():
                var p := players[0] as Node3D
                if p.global_position.distance_to(global_position) <= interact_range:
                    enter(p)
        elif mode == Mode.PILOTED:
            eject()
    if Input.is_action_just_pressed("eject") and mode == Mode.PILOTED:
        eject()

func _ai_move(delta: float) -> void:
    var target := _find_player()
    var enemy := _nearest_enemy()
    if target != null and is_instance_valid(target):
        var to := target.global_position - global_position
        var flat := Vector3(to.x, 0.0, to.z)
        if flat.length() > 4.0:
            var dir := flat.normalized()
            velocity.x = move_toward(velocity.x, dir.x * move_speed, 10.0 * delta)
            velocity.z = move_toward(velocity.z, dir.z * move_speed, 10.0 * delta)
            var yaw := atan2(-dir.x, -dir.z)
            rotation.y = lerp_angle(rotation.y, yaw, 4.0 * delta)
        else:
            velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
            velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
    _fire_timer -= delta
    # Support fire: as a companion the Titan assists only while the player fights.
    if enemy != null and is_instance_valid(enemy) and _fire_timer <= 0.0 \
        and Input.is_action_pressed("fire"):
        _fire_at(enemy.global_position + Vector3.UP)

func _fire() -> void:
    _fire_timer = fire_rate
    var from := muzzle.global_position
    var to := from - camera.global_transform.basis.z * 100.0
    _resolve_shot(from, to)

func _fire_at(point: Vector3) -> void:
    _fire_timer = fire_rate
    var from := muzzle.global_position
    _resolve_shot(from, point)

func _resolve_shot(from: Vector3, to: Vector3) -> void:
    var space := get_world_3d().direct_space_state
    var params := PhysicsRayQueryParameters3D.create(from, to, 1, [self])
    var hit := space.intersect_ray(params)
    if hit.is_empty():
        return
    var collider: Object = hit.collider
    if collider != null and collider.has_method("take_damage") and collider.is_in_group("enemy"):
        collider.take_damage(weapon_damage)

func _find_player() -> Node3D:
    var players := get_tree().get_nodes_in_group("player")
    if players.is_empty():
        return null
    return players[0] as Node3D

func _nearest_enemy() -> Node3D:
    var enemies := get_tree().get_nodes_in_group("enemy")
    var best: Node3D = null
    var best_dist := 60.0
    for e in enemies:
        if e is Node3D:
            var d := global_position.distance_to(e.global_position)
            if d < best_dist:
                best_dist = d
                best = e
    return best
