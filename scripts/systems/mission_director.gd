class_name MissionDirector
extends Node

## First single-player mission controller.
## It listens for downed mission targets and asks the player for a decision.

signal objective_changed(text: String)
signal standing_changed(value: int)
signal choice_requested(bot: EnemyBot, choice: ChoiceData)
signal mission_completed(summary: String)

@export var choice: ChoiceData
@export var objective_title: String = "NEON RECKONING"
@export var completion_title: String = "MISSION COMPLETE"

var standing: int = 0
var targets_total: int = 0
var targets_resolved: int = 0
var spared: int = 0
var eliminated: int = 0
var _resolving: bool = false

func _ready() -> void:
	for bot in get_tree().get_nodes_in_group("mission_target"):
		if bot is EnemyBot:
			targets_total += 1
			bot.downed.connect(_on_target_downed)
	_emit_objective()

func current_objective() -> String:
	var progress := "%d / %d" % [targets_resolved, targets_total]
	if targets_resolved >= targets_total and targets_total > 0:
		return "%s — %s" % [completion_title, _summary()]
	return "%s — targets %s" % [objective_title, progress]

func _summary() -> String:
	return "Spared %d, eliminated %d, standing %+d" % [spared, eliminated, standing]

func _emit_objective() -> void:
	objective_changed.emit(current_objective())

func _on_target_downed(bot: EnemyBot) -> void:
	if _resolving or not is_instance_valid(bot):
		return
	_resolving = true
	targets_resolved += 1
	_emit_objective()
	get_tree().paused = true
	choice_requested.emit(bot, choice)

func resolve(bot: EnemyBot, spare: bool) -> void:
	if not _resolving:
		return
	if is_instance_valid(bot):
		bot.queue_free()
	if spare:
		spared += 1
		standing += choice.standing_spare if choice != null else 10
	else:
		eliminated += 1
		standing += choice.standing_eliminate if choice != null else -10
	standing_changed.emit(standing)
	_resolving = false
	get_tree().paused = false
	_emit_objective()
	if targets_resolved >= targets_total and targets_total > 0:
		mission_completed.emit("%s — %s" % [completion_title, _summary()])
