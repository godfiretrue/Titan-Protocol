@tool
class_name LoadoutData
extends Resource

@export_group("Modular Parts")
@export var chassis_name: String = "Standard Chassis"
@export var weapon_name: String = "Pulse Rifle"
@export var ability_name: String = "Dash"
@export var cosmetic_name: String = "Default"

@export_group("Stat Effects")
@export var speed_multiplier: float = 1.0
@export var armor_multiplier: float = 1.0
@export var damage_multiplier: float = 1.0

func describe() -> String:
    return "%s / %s / %s" % [chassis_name, weapon_name, ability_name]
