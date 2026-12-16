class_name MissionDirector
extends Node

## First single-player mission controller.
## A downed target is left in the world: fire to finish it, or get close and
## press interact to spare it. The world reacts instead of showing a choice panel.

signal objective_changed(text: String)
signal standing_changed(value: int)
signal consequence_changed(text: String)
signal mission_completed(summary: String)

@export var choice: ChoiceData
@export var bot_scene: PackedScene
@export var reinforcement_faction: FactionData
@export var reinforcement_spawn: Vector3 = Vector3(0.0, 1.0, -32.0)
@export var spare_range: float = 2.6
@export var objective_title: String = "NEON RECKONING"
@export var completion_title: String = "MISSION COMPLETE"

var standing: int = 0
var targets_total: int = 0
var targets_resolved: int = 0
var spared: int = 0
var eliminated: int = 0

var _pending: Array[EnemyBot] = []
var _current_bot: EnemyBot = null
var _completed: bool = false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_INHERIT
    for bot in get_tree().get_nodes_in_group("mission_target"):
        if bot is EnemyBot:
            targets_total += 1
            bot.downed.connect(_on_target_downed)
    _emit_objective()

func _physics_process(_delta: float) -> void:
    if _current_bot == null or not is_instance_valid(_current_bot):
        return
    if _current_bot.state != EnemyBot.State.DOWNED:
        return
    var players := get_tree().get_nodes_in_group("player")
    if players.is_empty():
        return
    var player := players[0] as Node3D
    if player != null and player.global_position.distance_to(_current_bot.global_position) <= spare_range:
        if Input.is_action_just_pressed("interact"):
            _resolve_current(true)

func current_objective() -> String:
    var progress := "%d / %d" % [targets_resolved, targets_total]
    if _completed:
        return "%s — %s" % [completion_title, _summary()]
    return "%s — targets %s" % [objective_title, progress]

func _summary() -> String:
    return "Spared %d, eliminated %d, standing %+d" % [spared, eliminated, standing]

func _emit_objective() -> void:
    objective_changed.emit(current_objective())

func _on_target_downed(bot: EnemyBot) -> void:
    if bot == null or not is_instance_valid(bot):
        return
    if bot in _pending:
        return
    targets_resolved += 1
    _pending.append(bot)
    bot.resolved.connect(_on_bot_resolved)
    _process_queue()
    _emit_objective()

func _process_queue() -> void:
    if _current_bot != null:
        return
    while not _pending.is_empty():
        var next_bot: EnemyBot = _pending.pop_front() as EnemyBot
        if next_bot != null and is_instance_valid(next_bot):
            _current_bot = next_bot
            return
    _current_bot = null
    _check_completion()

func _resolve_current(spare: bool) -> void:
    if _current_bot == null or not is_instance_valid(_current_bot):
        return
    if spare:
        _current_bot.spare()
    else:
        _current_bot.eliminate()

func _on_bot_resolved(bot: EnemyBot, spare: bool) -> void:
    if bot != _current_bot:
        return
    var faction_name := "Hostile"
    if bot.faction != null:
        faction_name = bot.faction.display_name
    if spare:
        spared += 1
        standing += choice.standing_spare if choice != null else 10
        consequence_changed.emit("%s joined you" % faction_name)
    else:
        eliminated += 1
        standing += choice.standing_eliminate if choice != null else -10
        consequence_changed.emit("%s called reinforcements" % faction_name)
        _spawn_reinforcement()
    standing_changed.emit(standing)
    _current_bot = null
    _pending.erase(bot)
    _process_queue()
    _emit_objective()

func _spawn_reinforcement() -> void:
    if bot_scene == null:
        return
    var bot := bot_scene.instantiate() as EnemyBot
    if bot == null:
        return
    add_child(bot)
    bot.global_position = reinforcement_spawn
    bot.is_mission_target = false
    if reinforcement_faction != null:
        bot.faction = reinforcement_faction

func _check_completion() -> void:
    if _completed or targets_total <= 0 or targets_resolved < targets_total:
        return
    if not _pending.is_empty() or _current_bot != null:
        return
    _completed = true
    mission_completed.emit("%s — %s" % [completion_title, _summary()])
