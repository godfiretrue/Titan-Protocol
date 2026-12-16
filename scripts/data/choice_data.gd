@tool
class_name ChoiceData
extends Resource

## Data-driven moral choice. MissionDirector reads this instead of hardcoding text.

@export var id: StringName = &"spare_or_eliminate"
@export var prompt: String = "This operative can be spared or eliminated."
@export var spare_text: String = "Spare"
@export var eliminate_text: String = "Eliminate"
@export var standing_spare: int = 10
@export var standing_eliminate: int = -10
