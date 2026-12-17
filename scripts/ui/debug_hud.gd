class_name DebugHud
extends CanvasLayer

## Player-facing HUD plus a hidden debug block toggled with F3.

@onready var health_label: Label = $Panel/HealthLabel
@onready var ammo_label: Label = $Panel/AmmoLabel
@onready var titan_label: Label = $Panel/TitanLabel
@onready var objective_label: Label = $Panel/ObjectiveLabel
@onready var standing_label: Label = $Panel/StandingLabel
@onready var consequence_label: Label = $Panel/ConsequenceLabel
@onready var waypoint_label: Label = $Panel/WaypointLabel
@onready var speed_label: Label = $DebugPanel/SpeedLabel
@onready var state_label: Label = $DebugPanel/StateLabel
@onready var fps_label: Label = $DebugPanel/FpsLabel
@onready var hit_marker: Label = $HitMarker

var _hit_timer: float = 0.0

func _ready() -> void:
	$DebugPanel.hide()
	if hit_marker != null:
		hit_marker.hide()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F3:
		$DebugPanel.visible = not $DebugPanel.visible

func _process(delta: float) -> void:
	if _hit_timer > 0.0:
		_hit_timer -= delta
		if _hit_timer <= 0.0 and hit_marker != null:
			hit_marker.hide()

func show_stats(speed: float, state_name: String) -> void:
	speed_label.text = "Speed: %.1f m/s" % speed
	state_label.text = "State: %s" % state_name
	fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

func show_combat(health: float, max_health: float, ammo: int, reserve: int, titan_health: float, titan_max: float, _loadout_text: String) -> void:
	health_label.text = "PILOT  %d / %d" % [int(health), int(max_health)]
	ammo_label.text = "AMMO   %d / %d" % [ammo, reserve]
	titan_label.text = "TITAN  %d / %d" % [int(titan_health), int(titan_max)]

func show_mission(objective: String, standing: int) -> void:
	objective_label.text = objective
	standing_label.text = "STANDING %+d" % standing

func show_consequence(text: String) -> void:
	consequence_label.text = text

func show_waypoint(text: String) -> void:
	if waypoint_label != null:
		waypoint_label.text = text

func show_hit_marker() -> void:
	if hit_marker == null:
		return
	hit_marker.show()
	_hit_timer = 0.12
