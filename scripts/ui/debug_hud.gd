class_name DebugHud
extends CanvasLayer

@onready var speed_label: Label = $Panel/SpeedLabel
@onready var state_label: Label = $Panel/StateLabel
@onready var fps_label: Label = $Panel/FpsLabel
@onready var health_label: Label = $Panel/HealthLabel
@onready var ammo_label: Label = $Panel/AmmoLabel
@onready var titan_label: Label = $Panel/TitanLabel
@onready var loadout_label: Label = $Panel/LoadoutLabel
@onready var objective_label: Label = $Panel/ObjectiveLabel
@onready var standing_label: Label = $Panel/StandingLabel

func show_stats(speed: float, state_name: String) -> void:
	speed_label.text = "Speed: %.1f m/s" % speed
	state_label.text = "State: %s" % state_name
	fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

func show_combat(health: float, max_health: float, ammo: int, reserve: int, titan_health: float, titan_max: float, loadout_text: String) -> void:
	health_label.text = "Pilot HP: %d / %d" % [int(health), int(max_health)]
	ammo_label.text = "Ammo: %d / %d" % [ammo, reserve]
	titan_label.text = "Titan: %d / %d" % [int(titan_health), int(titan_max)]
	loadout_label.text = "Loadout: %s" % loadout_text

func show_mission(objective: String, standing: int) -> void:
	objective_label.text = "Mission: %s" % objective
	standing_label.text = "Standing: %+d" % standing
