extends Label

@onready var level_tile: LevelTile = $".."

func _ready() -> void:
	text = "Level " + level_tile.label_suffix


func set_tween(start_value: float, end_value, display_seconds: float) -> void:
	visible_ratio = start_value
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	tween.tween_property(
		self,
		"visible_ratio",
		end_value,
		display_seconds
	)
	await tween.finished
	
