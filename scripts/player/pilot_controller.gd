class_name PilotController
extends CharacterBody3D

## First-person pilot movement for the greybox slice: ground run, slide, double
## jump, air strafe, and wall running. Movement stays momentum-based so it feels fast.

signal debug_updated(speed: float, state_name: String)
signal health_changed(current: float, maximum: float)
signal piloting_changed(piloting: bool)
signal died
signal respawned

enum State { GROUNDED, SLIDING, AIRBORNE, WALL_RUNNING }

@export var max_health: float = 100.0

@export_group("Movement")
@export var walk_speed: float = 7.0
@export var sprint_speed: float = 10.0
@export var ground_acceleration: float = 40.0
@export var ground_friction: float = 12.0
@export var gravity: float = 22.0
@export var jump_velocity: float = 8.0
@export var air_acceleration: float = 8.0
@export var air_strafe_acceleration: float = 14.0
@export var max_air_speed: float = 12.0

@export_group("Slide")
@export var slide_speed: float = 13.0
@export var slide_duration: float = 0.85
@export var slide_cooldown: float = 0.35
@export var slide_acceleration: float = 8.0
@export var slide_friction: float = 2.5
@export var slide_camera_height: float = 1.0
@export var standing_camera_height: float = 1.6

@export_group("Wall Run")
@export var wall_run_speed: float = 9.0
@export var wall_run_gravity_scale: float = 0.25
@export var wall_run_max_time: float = 1.5
@export var wall_check_distance: float = 0.6

@export_group("Camera")
@export var mouse_sensitivity: float = 0.002
@export var pitch_limit: float = deg_to_rad(85.0)

@onready var camera: Camera3D = $Camera3D
@onready var wall_left: RayCast3D = $WallCheckLeft
@onready var wall_right: RayCast3D = $WallCheckRight

var state: State = State.AIRBORNE
var _jumps_used: int = 0
var _wall_run_time: float = 0.0
var _wall_normal: Vector3 = Vector3.ZERO
var _slide_time: float = 0.0
var _slide_cooldown_left: float = 0.0
var health: float = 100.0
var piloting: bool = false
var active_titan: Node3D = null
var is_down: bool = false
var _checkpoint: Vector3 = Vector3(0.0, 1.0, 0.0)

func _ready() -> void:
	add_to_group("player")
	health = max_health
	_checkpoint = global_position
	health_changed.emit(health, max_health)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	wall_left.target_position = Vector3.LEFT * wall_check_distance
	wall_right.target_position = Vector3.RIGHT * wall_check_distance
	camera.position.y = standing_camera_height

func set_checkpoint(point: Vector3) -> void:
	_checkpoint = point

func _unhandled_input(event: InputEvent) -> void:
	if piloting or is_down:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, -pitch_limit, pitch_limit)
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _physics_process(delta: float) -> void:
	if is_down:
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var wish_dir := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var sprinting := Input.is_action_pressed("sprint")
	var target_speed := sprint_speed if sprinting else walk_speed
	_slide_cooldown_left = maxf(0.0, _slide_cooldown_left - delta)

	if is_on_floor():
		var horizontal := Vector3(velocity.x, 0.0, velocity.z)
		if state == State.SLIDING:
			_slide_time -= delta
			if _slide_time <= 0.0 or horizontal.length() < 1.0:
				state = State.GROUNDED
		elif Input.is_action_just_pressed("slide") and _slide_cooldown_left <= 0.0 \
			and horizontal.length() > 2.0:
			state = State.SLIDING
			_slide_time = slide_duration
			_slide_cooldown_left = slide_duration + slide_cooldown
			velocity = horizontal.normalized() * slide_speed
			# Refresh horizontal so the slide burst is not overwritten at line 121.
			horizontal = Vector3(velocity.x, 0.0, velocity.z)
		elif Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
			_jumps_used = 1
			state = State.AIRBORNE

		if state == State.SLIDING:
			velocity.y = 0.0
			if wish_dir.length_squared() > 0.01:
				horizontal = horizontal.move_toward(wish_dir * slide_speed, slide_acceleration * delta)
			else:
				horizontal = horizontal.move_toward(Vector3.ZERO, slide_friction * delta)
			if Input.is_action_just_pressed("jump"):
				velocity.y = jump_velocity
				_jumps_used = 1
				state = State.AIRBORNE
				_slide_time = 0.0
		else:
			state = State.GROUNDED
			_jumps_used = 0
			_wall_run_time = 0.0
			if wish_dir.length_squared() > 0.01:
				horizontal = horizontal.move_toward(wish_dir * target_speed, ground_acceleration * delta)
			else:
				horizontal = horizontal.move_toward(Vector3.ZERO, ground_friction * delta)
		velocity.x = horizontal.x
		velocity.z = horizontal.z
	else:
		if state == State.SLIDING:
			state = State.AIRBORNE
			_slide_time = 0.0
		var wall_side := _find_wall()
		var wall_running := wall_side != Vector3.ZERO \
			and _wall_run_time < wall_run_max_time \
			and velocity.y < 2.0
		if wall_running:
			state = State.WALL_RUNNING
			_wall_run_time += delta
			_wall_normal = wall_side
			velocity.y = maxf(velocity.y, -gravity * wall_run_gravity_scale * delta)
			var along := wish_dir - wall_side * wish_dir.dot(wall_side)
			if along.length_squared() > 0.01:
				along = along.normalized()
				velocity.x = move_toward(velocity.x, along.x * wall_run_speed, air_strafe_acceleration * delta)
				velocity.z = move_toward(velocity.z, along.z * wall_run_speed, air_strafe_acceleration * delta)
			if Input.is_action_just_pressed("jump"):
				var launch := along.normalized() if along.length_squared() > 0.01 else wish_dir
				velocity = launch * wall_run_speed + wall_side * 4.0 + Vector3.UP * jump_velocity
				_jumps_used = 1
				_wall_run_time = wall_run_max_time
		else:
			state = State.AIRBORNE
			velocity.y -= gravity * delta
			if Input.is_action_just_pressed("jump") and _jumps_used == 1:
				velocity.y = jump_velocity * 0.9
				_jumps_used = 2
			if wish_dir.length_squared() > 0.01:
				velocity.x += wish_dir.x * air_acceleration * delta
				velocity.z += wish_dir.z * air_acceleration * delta
				var horizontal := Vector3(velocity.x, 0.0, velocity.z)
				if horizontal.length() > max_air_speed:
					horizontal = horizontal.normalized() * max_air_speed
					velocity.x = horizontal.x
					velocity.z = horizontal.z

	move_and_slide()
	var target_camera_height := slide_camera_height if state == State.SLIDING else standing_camera_height
	camera.position.y = lerpf(camera.position.y, target_camera_height, 12.0 * delta)
	debug_updated.emit(Vector3(velocity.x, 0.0, velocity.z).length(), State.keys()[state])

func _find_wall() -> Vector3:
	if wall_left.is_colliding():
		return wall_left.get_collision_normal()
	if wall_right.is_colliding():
		return wall_right.get_collision_normal()
	return Vector3.ZERO

func take_damage(amount: float) -> void:
	if health <= 0.0 or is_down:
		return
	if piloting and active_titan != null and is_instance_valid(active_titan):
		active_titan.take_damage(amount)
		return
	health = maxf(0.0, health - amount)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		_down()

func _down() -> void:
	is_down = true
	velocity = Vector3.ZERO
	set_physics_process(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	died.emit()
	get_tree().create_timer(2.0).timeout.connect(_respawn)

func _respawn() -> void:
	if not is_instance_valid(self):
		return
	global_position = _checkpoint
	velocity = Vector3.ZERO
	health = max_health
	is_down = false
	camera.rotation = Vector3.ZERO
	rotation.y = 0.0
	set_physics_process(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	health_changed.emit(health, max_health)
	respawned.emit()

func set_piloting(value: bool, titan: Node3D) -> void:
	piloting = value
	active_titan = titan if value else null
	set_physics_process(not value and not is_down)
	visible = not value
	camera.current = not value
	piloting_changed.emit(value)
