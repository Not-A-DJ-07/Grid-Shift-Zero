extends RichTextLabel

const TIME_TO_DISPLAY_SECONDS: float = 0.5




func _set_tween(start_value: float, end_value, display_seconds: float) -> void:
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
	
