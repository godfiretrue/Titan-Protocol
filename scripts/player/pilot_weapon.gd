class_name PilotWeapon
extends Node3D

signal ammo_changed(current: int, reserve: int)

@export var damage: float = 12.0
@export var fire_rate: float = 0.12
@export var weapon_range: float = 120.0
@export var magazine_size: int = 24
@export var reserve_ammo: int = 168
@export var tracer_lifetime: float = 0.06
@export var loadout: LoadoutData

var current_ammo: int = 24
var _cooldown: float = 0.0

@onready var camera: Camera3D = get_node("../Camera3D")

func _ready() -> void:
    current_ammo = magazine_size
    ammo_changed.emit(current_ammo, reserve_ammo)

func _process(delta: float) -> void:
    _cooldown = maxf(0.0, _cooldown - delta)
    if Input.is_action_just_pressed("reload"):
        reload()
    if Input.is_action_pressed("fire") and _cooldown <= 0.0:
        fire()

func fire() -> void:
    if current_ammo <= 0:
        reload()
        return
    current_ammo -= 1
    _cooldown = fire_rate
    var from := camera.global_position
    var to := from - camera.global_transform.basis.z * weapon_range
    var space := get_world_3d().direct_space_state
    var params := PhysicsRayQueryParameters3D.create(from, to, 1, [get_parent()])
    var hit := space.intersect_ray(params)
    var end := to
    if not hit.is_empty():
        end = hit.position
        var collider: Object = hit.collider
        if collider != null and collider.has_method("take_damage"):
            var multiplier := 1.0
            if loadout != null:
                multiplier = loadout.damage_multiplier
            collider.take_damage(damage * multiplier)
    _spawn_tracer(from, end)
    ammo_changed.emit(current_ammo, reserve_ammo)

func reload() -> void:
    if current_ammo >= magazine_size or reserve_ammo <= 0:
        return
    var need := magazine_size - current_ammo
    var take: int = min(need, reserve_ammo)
    current_ammo += take
    reserve_ammo -= take
    ammo_changed.emit(current_ammo, reserve_ammo)

func _spawn_tracer(from: Vector3, to: Vector3) -> void:
    var tracer := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.02, 0.02, 1.0)
    tracer.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.3, 1.0, 0.9, 1.0)
    mat.emission_enabled = true
    mat.emission = Color(0.2, 0.9, 0.8)
    mat.emission_energy_multiplier = 2.0
    tracer.material_override = mat
    add_child(tracer)
    tracer.global_position = (from + to) * 0.5
    tracer.scale.z = maxf(from.distance_to(to), 0.01)
    tracer.look_at(to, Vector3.UP)
    get_tree().create_timer(tracer_lifetime).timeout.connect(_free_tracer.bind(tracer))

func _free_tracer(node: Node) -> void:
    if is_instance_valid(node):
        node.queue_free()
