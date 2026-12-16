@tool
class_name FactionData
extends Resource

## Shared faction identity used by enemy bots and mission text.
## Kept as a Resource so new groups can be added without editing scripts.

@export var id: StringName = &"helix"
@export var display_name: String = "Helix Consolidated"
@export var color: Color = Color(0.25, 0.75, 1.0)
@export var behavior_tag: String = "aggressive"

@export_group("Combat")
@export var max_health: float = 40.0
@export var move_speed: float = 3.2
@export var fire_rate: float = 1.1
@export var shot_damage: float = 6.0

func describe() -> String:
	return "%s (%s)" % [display_name, behavior_tag]
