class_name ChoicePanel
extends CanvasLayer

## Pauses the game and asks the spare-or-eliminate question.
## Always processes so it still receives keys while the tree is paused.

signal resolved(spare: bool)

@onready var _panel: PanelContainer = $PanelContainer
@onready var _prompt: Label = $PanelContainer/Margin/VBox/Prompt
@onready var _spare_button: Button = $PanelContainer/Margin/VBox/SpareButton
@onready var _eliminate_button: Button = $PanelContainer/Margin/VBox/EliminateButton

var current_bot: EnemyBot
var current_choice: ChoiceData

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_spare_button.pressed.connect(_on_spare_pressed)
	_eliminate_button.pressed.connect(_on_eliminate_pressed)
	hide()

func show_choice(bot: EnemyBot, choice: ChoiceData) -> void:
	current_bot = bot
	current_choice = choice
	var faction_name := "Hostile"
	if bot != null and is_instance_valid(bot) and bot.faction != null:
		faction_name = bot.faction.display_name
	var prompt_text := "This operative can be spared or eliminated."
	if choice != null:
		prompt_text = choice.prompt
	_prompt.text = "%s operative is down.\n%s" % [faction_name, prompt_text]
	_spare_button.text = "1 — %s" % (choice.spare_text if choice != null else "Spare")
	_eliminate_button.text = "2 — %s" % (choice.eliminate_text if choice != null else "Eliminate")
	show()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_1:
			_resolve(true)
		elif event.keycode == KEY_2:
			_resolve(false)

func _on_spare_pressed() -> void:
	_resolve(true)

func _on_eliminate_pressed() -> void:
	_resolve(false)

func _resolve(spare: bool) -> void:
	if not visible:
		return
	hide()
	resolved.emit(spare)
