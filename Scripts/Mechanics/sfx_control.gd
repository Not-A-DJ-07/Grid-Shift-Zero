class_name SFXControl
extends AudioStreamPlayer


@export_custom(PROPERTY_HINT_RANGE, "0.01,4")
var pitch_range_min: float = 1
@export_custom(PROPERTY_HINT_RANGE, "0.01,4")
var pitch_range_max: float = 1

func _ready() -> void:
	bus = &"SFX"

func random_pitch(): 
	pitch_scale = randf_range(pitch_range_min, pitch_range_max)
