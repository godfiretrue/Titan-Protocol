extends "res://scripts/levels/greybox_arena.gd"

## Neon District level wrapper.
## Keeps the verified mission/HUD logic from greybox_arena.gd and adds a
## consistent dark corporate-night environment without extra dynamic lights.

func _ready() -> void:
	super._ready()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.02, 0.045, 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.22, 0.26, 0.38, 1.0)
	env.ambient_light_energy = 0.9
	get_viewport().world_3d.environment = env
