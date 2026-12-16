extends Node3D

@export var quality: QualitySettings = QualitySettings.new()

@onready var player: PilotController = $Player
@onready var hud: DebugHud = $DebugHud
@onready var weapon: PilotWeapon = $Player/Weapon
@onready var titan: Titan = $Titan
@onready var mission: MissionDirector = $MissionDirector
@onready var choice_panel: ChoicePanel = $ChoicePanel

func _ready() -> void:
	quality.apply_to(get_viewport())
	if weapon.loadout != null:
		player.walk_speed *= weapon.loadout.speed_multiplier
		player.sprint_speed *= weapon.loadout.speed_multiplier
		player.max_health *= weapon.loadout.armor_multiplier
		player.health = player.max_health
	player.debug_updated.connect(hud.show_stats)
	player.health_changed.connect(_on_player_health)
	weapon.ammo_changed.connect(_on_ammo)
	titan.health_changed.connect(_on_titan_health)
	titan.piloted_changed.connect(_on_piloted)
	mission.objective_changed.connect(_on_mission_changed)
	mission.standing_changed.connect(_on_mission_changed)
	mission.choice_requested.connect(_on_choice_requested)
	mission.mission_completed.connect(_on_mission_completed)
	choice_panel.resolved.connect(_on_choice_resolved)
	_refresh_combat()
	_refresh_mission()

func _on_player_health(_current: float, _maximum: float) -> void:
	_refresh_combat()

func _on_ammo(_current: int, _reserve: int) -> void:
	_refresh_combat()

func _on_titan_health(_current: float, _maximum: float) -> void:
	_refresh_combat()

func _on_piloted(_piloted: bool) -> void:
	_refresh_combat()

func _refresh_combat() -> void:
	var loadout_text := "none"
	if weapon.loadout != null:
		loadout_text = weapon.loadout.describe()
	hud.show_combat(player.health, player.max_health, weapon.current_ammo, weapon.reserve_ammo, titan.health, titan.max_health, loadout_text)

func _on_mission_changed(_value) -> void:
	_refresh_mission()

func _refresh_mission() -> void:
	hud.show_mission(mission.current_objective(), mission.standing)

func _on_choice_requested(bot: EnemyBot, choice: ChoiceData) -> void:
	choice_panel.show_choice(bot, choice)

func _on_choice_resolved(spare: bool) -> void:
	mission.resolve(choice_panel.current_bot, spare)

func _on_mission_completed(_summary: String) -> void:
	_refresh_mission()
