class_name QualitySettings
extends Resource

## Scalable quality budget. The laptop uses low values; the January desktop can
## raise them without any code changes.

@export_range(0.5, 1.0, 0.05) var render_scale: float = 0.75
@export var shadows_enabled: bool = true
@export var shadow_atlas_size: int = 2048
@export var max_dynamic_lights: int = 4
@export var particles_enabled: bool = true

func apply_to(viewport: Viewport) -> void:
	viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
	viewport.scaling_3d_scale = clampf(render_scale, 0.5, 1.0)
